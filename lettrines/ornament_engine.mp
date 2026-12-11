%    ornament_engine 0.2.1a
%    MetaPost ornaments generator
%    Copyright 2026 Sergey Slyusarev
%
%    This program is free software: you can redistribute it and/or modify
%    it under the terms of the GNU General Public License as published by
%    the Free Software Foundation, either version 3 of the License, or
%    (at your option) any later version.
%
%    This program is distributed in the hope that it will be useful,
%    but WITHOUT ANY WARRANTY; without even the implied warranty of
%    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
%    GNU General Public License for more details.
%
%    You should have received a copy of the GNU General Public License
%    along with this program.  If not, see <http://www.gnu.org/licenses/>.

%
% This thing now relies on fiziko
%

input fiziko;

%
% Some global variables
%

numeric outlineThickness, meristemResolution, branchSizeResolution;

outlineThickness := 1/3mm;
meristemResolution := 2outlineThickness;
branchSizeResolution := 1/2outlineThickness;

numeric tileWidth, tileHeight;
tileWidth := 25mm;
tileHeight := 25mm;


%
% Functions of general use
%

vardef log(expr x, b) =
    (mlog(x)/256)/(mlog(2)/256)
enddef;

primarydef p firstIntersectionTimes q =
begingroup
    save t;
    pair t[];
    t1 := p intersectiontimes q;
    t2 := p intersectiontimes reverse(q);
    if xpart(t1) < xpart(t2):
        t3 := t1;
    else:
        t3 := (xpart(t2), length(q) - ypart(t2));
    fi;
    if xpart(t1) < 0: t3 := t2; fi;
    t3
endgroup
enddef;

vardef pathOutline (expr p, d) =
    interim linecap := rounded;
    save outlinepen, uncycledpath;
    path uncycledpath, rv;
    uncycledpath := subpath (0, length(p)) of p;
    pen outlinepen;
    outlinepen = makepen(for i := 0 step 10 until 350: dir(i) scaled d -- endfor cycle);
    envelope outlinepen of uncycledpath
enddef;

vardef formNumbersString (expr n) =
save i;
    "0" for i := 1 step 1 until n: & ", " & decimal(i) endfor
enddef;

vardef shuffleNumbers (expr n) =
save residualNumbers, updatedResidualNumbers, shuffledNumbers, randomPick, i, j, k;
    string residualNumbers, updatedResidualNumbers, shuffledNumbers;
    numeric randomPick, i, j, k;
    residualNumbers := formNumbersString(n);
    shuffledNumbers := "";
    for j := n step -1 until 1:
        randomPick := round(uniformdeviate(j));
        k := 0;
        updatedResidualNumbers := "";
        for i = scantokens(residualNumbers):
            k := k + 1;
            if (k <> randomPick):
                if (length(updatedResidualNumbers) > 0):
                    updatedResidualNumbers := updatedResidualNumbers & ", ";
                fi;
                updatedResidualNumbers := updatedResidualNumbers & decimal(i);
            else:
                if (length(shuffledNumbers) > 0):
                    shuffledNumbers := shuffledNumbers & ", ";
                fi;
                shuffledNumbers := shuffledNumbers & decimal(i);
            fi;
        endfor;
        residualNumbers := updatedResidualNumbers;
    endfor;
    residualNumbers & ", " & shuffledNumbers
enddef;

%
% Functions used for ornament generation
%

picture branchElements[];
path branchPath[], branchOutline[], meristemPath[];
pair branchOrigin[];
string branchType[], meristemType[], meristemOrder[];
numeric branchNumber, branchAngle[], branchScale[], meristemOrientation[], meristemParentBranch[];
boolean branchActive[], branchFlipped[];

vardef makeBranchPath@#(expr brOrigin, brAngle, brScale, brFlipped) =
	save brPath, p, t, sideSign, brPic;
	path brPath, p[];
	picture brPic;
	numeric t[];
	brPic := image(
		if str @# = "leafA":
			p0 := meristemPath[currentMeristemNumber];
			if brFlipped:
				sideSign := -1;
				p1 := subpath (currentBudTime, length(p0)) of p0;			
			else:
				sideSign := 1;
				p1 := subpath (currentBudTime, 0) of p0;		
			fi;
			t0 := length(p1);
			t1 := arctime brScale of p1;
			t2 := arctime brScale*4/5 of p1;
			if (t1 < t0) and (t2 > 0):
				p2 := subpath (0, t1) of p1;
				p3 := offsetPath(p2)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/2));
				p4 := subpath (0, t2) of p1;
				p5 := offsetPath(p4)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/7));
				brPath := reverse(p3{((direction 0 of reverse (p3)) rotated (180-80*sideSign))}..reverse(p5)--cycle);
				draw brPath;
				draw p3;
				draw p5;
				draw p2;
			else:
				brPath := (0,0);
				draw brPath;
			fi;
		elseif str @# = "leafB":
			p0 := meristemPath[currentMeristemNumber];
			if brFlipped:
				sideSign := -1;
				p1 := subpath (currentBudTime, length(p0)) of p0;			
			else:
				sideSign := 1;
				p1 := subpath (currentBudTime, 0) of p0;		
			fi;
			t0 := length(p1);
			t1 := arctime brScale of p1;
			t2 := arctime brScale*4/5 of p1;
			if (t1 < t0) and (t2 > 0):
				p2 := subpath (0, t1) of p1;
				p3 := offsetPath(p2)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/2));
				p4 := subpath (0, t2) of p1;
				p5 := offsetPath(p4)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/7));
				brPath := reverse(p3{((direction 0 of reverse (p3)) rotated (180-110*sideSign))}..reverse(p5)--cycle);
				draw brPath;
				draw p3;
				draw p5;
				draw p2;
			else:
				brPath := (0,0);
				draw brPath;
			fi;
		elseif str @# = "berryA":
			brPath := applyBranchTransform(branchTemplate@#, brOrigin, brAngle, brScale, brFlipped, stVector@#);
			draw brPath;
		else:
			brPath := applyBranchTransform(branchTemplate@#, brOrigin, brAngle, brScale, brFlipped, stVector@#);
			draw brPath;
		fi;
    );
    brPic
enddef;

vardef applyBranchTransform (expr p, brOrigin, brAngle, brScale, brFlipped, brStem) =
    save somePath, someStem;
    path somePath;
    pair someStem;
    if brFlipped:
        somePath := p yscaled -1;
        if cycle p:
            somePath := reverse somePath;
        fi;
        someStem := brStem yscaled -1;
    else:
        somePath := p;
        someStem := brStem;
    fi;
    if brScale > 0:
        somePath := somePath scaled (brScale);
    fi;
    somePath := somePath shifted someStem;
    (somePath rotated brAngle) shifted brOrigin
enddef;

vardef addBranch@#(expr brPath, brActive, brOrigin, brAngle, brScale, brFlipped, postpone) =
    save brPathToStore;
    path brPathToStore;
    if (path brPath):
		brPathToStore := brPath;
	else:
		brPathToStore := pathpart brPath;
    fi;
    if (length(str @#) > 0):
        branchType[branchNumber + 1] := str @#;
    else:
        branchType[branchNumber + 1] := "generic";
    fi;
    branchPath[branchNumber + 1] := brPathToStore;
    if (picture brPath):
		branchElements[branchNumber + 1] := brPath;
    fi;
    branchOutline[branchNumber + 1] := pathOutline(brPathToStore, olThickness);
    branchActive[branchNumber + 1] := brActive;
    branchOrigin[branchNumber + 1] := brOrigin;
    branchAngle[branchNumber + 1] := brAngle;
    branchScale[branchNumber + 1] := brScale;
    branchFlipped[branchNumber + 1] := brFlipped;
    if not postpone:
        toNextBranch;
    fi;
enddef;

vardef toNextBranch =
    branchNumber := branchNumber + 1;
enddef;

vardef addMeristem@#(expr mrPath, mrOrientation, mrParentBranch) =
    meristemNumber := meristemNumber + 1;
    meristemPath[meristemNumber] := mrPath;
    meristemOrientation[meristemNumber] := mrOrientation;
    meristemParentBranch[meristemNumber] := mrParentBranch;
    meristemOrder[meristemNumber] := shuffleNumbers(floor(arclength(meristemPath[meristemNumber])/mrResolution));
    if (length(str @#) > 0):
        meristemType[meristemNumber] := str @#;
    else:
        meristemType[meristemNumber] := "generic";
    fi;
enddef;

vardef addBranchMeristem =
    save mrOrientation, mrPath;
    path mrPath;
    numeric mrOrientation;
    for i := 0 step 1 until branchMeristemCount.scantokens(branchType[branchNumber]) - 1:
        mrOrientation := branchMeristemOrientation.scantokens(branchType[branchNumber])[i];
        mrPath := branchMeristem.scantokens(branchType[branchNumber])[i];
        if branchFlipped[branchNumber]:
            mrOrientation := -mrOrientation;
            mrPath := mrPath yscaled -1;
            mrPath := reverse(mrPath);
        fi;
        mrPath := mrPath;
        addMeristem.scantokens(branchType[branchNumber])(
            ((mrPath
                scaled branchScale[branchNumber])
                rotated branchAngle[branchNumber])
                shifted branchOrigin[branchNumber],
            mrOrientation,
            branchNumber);
    endfor;
enddef;

vardef addSymBranches =
    save i, j, brOrigin;
    pair brOrigin;
    if symmetryMode = 1:
        addBranch.scantokens(branchType[branchNumber])(
            branchElements[branchNumber] rotated 180,
            branchActive[branchNumber],
            branchOrigin[branchNumber] rotated 180,
            branchAngle[branchNumber] + 180,
            branchScale[branchNumber],
            branchFlipped[branchNumber],
            false);
    elseif symmetryMode = 2:
        brOrigin := branchOrigin[branchNumber];
        for i := -1 step 1 until 1:
            for j := -1 step 1 until 1:
                if (i <> 0) or (j <> 0):
                    addBranch.scantokens(branchType[branchNumber])(
                        branchElements[branchNumber] shifted (i*tileWidth, j*tileHeight),
                        false,
                        brOrigin shifted (i*tileWidth, j*tileHeight),
                        branchAngle[branchNumber],
                        branchScale[branchNumber],
                        branchFlipped[branchNumber],
                        false);
                fi;
            endfor;
        endfor;
    elseif symmetryMode = 3:
        addBranch.scantokens(branchType[branchNumber])(
            branchElements[branchNumber] xscaled -1,
            branchActive[branchNumber],
            branchOrigin[branchNumber] xscaled -1,
            180 - branchAngle[branchNumber],
            branchScale[branchNumber],
            not branchFlipped[branchNumber],
            false);
        addBranch.scantokens(branchType[branchNumber-1])(
            branchElements[branchNumber] rotated 180,
            branchActive[branchNumber-1],
            branchOrigin[branchNumber-1] rotated 180,
            branchAngle[branchNumber-1] + 180,
            branchScale[branchNumber-1],
            branchFlipped[branchNumber-1],
            false);
        addBranch.scantokens(branchType[branchNumber-2])(
            branchElements[branchNumber] yscaled -1,
            branchActive[branchNumber-2],
            branchOrigin[branchNumber-2] yscaled -1,
            -branchAngle[branchNumber-2],
            branchScale[branchNumber-2],
            not branchFlipped[branchNumber-2],
            false);
        fi;
enddef;

vardef addBud@#(expr mrLocTime, s, w) =
    save l;
    if not known meristemBuds.@#[currentMeristemNumber]:
        meristemBuds.@#[currentMeristemNumber] := (brMaxSize@#, 0);
        for i := 1 step 1 until floor(arclength(meristemPath[currentMeristemNumber])/(mrResolution)):
            meristemBuds.@#[currentMeristemNumber] := meristemBuds.@#[currentMeristemNumber] -- (brMaxSize@#, 0);
        endfor;
    fi;
    l := length(meristemBuds.@#[currentMeristemNumber]);
    if l > w + 2:
        if mrLocTime < w:
            meristemBuds.@#[currentMeristemNumber] :=
                for i := 1 step 1 until w: (s, 0) -- endfor
                (subpath (w, l) of meristemBuds.@#[currentMeristemNumber]);
        elseif mrLocTime > l - w:
            meristemBuds.@#[currentMeristemNumber] :=
                (subpath (0, l - w) of meristemBuds.@#[currentMeristemNumber])
                for i := 1 step 1 until w: -- (s, 0) endfor;
        else:
            meristemBuds.@#[currentMeristemNumber] :=
                (subpath (0, mrLocTime - ((w + 1)/2)) of meristemBuds.@#[currentMeristemNumber])
                for i := 1 step 1 until w: -- (s, 0) endfor
                -- (subpath (mrLocTime + ((w + 1)/2), l) of meristemBuds.@#[currentMeristemNumber]);
        fi;
    else:
        meristemBuds.@#[currentMeristemNumber] := (s, 0) for i := 1 step 1 until l: -- (s, 0) endfor;
    fi;
enddef;

vardef checkBud@#(expr mrLocTime) =
    save branchExists, rv;
    boolean branchExists;
    branchExists := false;
    if str @# <> "common":
        if checkBud.common(mrLocTime) = 0:
            branchExists := true;
        fi;
    fi;
    if not branchExists:
        if not known meristemBuds.@#[currentMeristemNumber]:
            rv := brMaxSize@#;
        else:
            rv := xpart(point mrLocTime of meristemBuds.@#[currentMeristemNumber]);
        fi;
    else:
        rv := 0;
    fi;
    rv
enddef;

vardef checkIfBudsLeft@# =
    if not known meristemBuds.@#[currentMeristemNumber]:
        true
    else:
        xpart(urcorner(meristemBuds.@#[currentMeristemNumber])) >= brMinSize@#
    fi
enddef;

vardef sortBuds@#(expr budsList) =
save pivot, i, preList, postList, nPre, nPost, isSorted, budValue, lastValue, rv;
    numeric pivot, budValue, lastValue, nPre, nPost;
    string preList, postList, rv;
    boolean isSorted;
    isSorted := true;
    preList := "";
    postList := "";
    nPre := 0;
    nPost := 0;
    lastValue := infinity;
    for i = scantokens(budsList):
        budValue := checkBud@#(i);
        if (unknown pivot):
            pivot := budValue;
        fi;
        if (budValue < pivot):
            if (length(postList) > 0):
                postList :=  ", " & postList;
            fi;
            postList := decimal(i) & postList;
            nPost := nPost + 1;
        elseif (budValue > pivot):
            if (length(preList) > 0):
                preList := ", " & preList;
            fi;
            preList := decimal(i) & preList;
            nPre := nPre + 1;
        else:
            if (length(preList) > 0):
                preList := preList & ", ";
            fi;
            preList := preList & decimal(i);
            nPre := nPre + 1;
        fi;
        if (budValue > lastValue):
            isSorted := false;
        fi;
        lastValue := budValue;
    endfor;
    if isSorted:
        rv := budsList;
    else:
        if ((nPre > 0) and (nPost > 0)):
            rv := sortBuds@#(preList) & ", " & sortBuds@#(postList);
        else:
            rv := sortBuds@#(preList & postList);
        fi;
    fi;
    rv
enddef;

vardef positionBranch@#(expr mrNumber) =
    save brTemplate, mrTime, budTime, brAngle, brOrigin, brSizeUpperLimit, brMaxScale, brMaxScaleLoc, brFlipped, directionVector, currentMeristemNumber, currentBudTime;
    path brTemplate, brCandidatePath;
    numeric mrTime, budTime, brAngle, brScale, brMaxScale, brMaxScaleLoc, currentMeristemNumber, currentBudTime;
    currentMeristemNumber := mrNumber;
    pair brOrigin, directionVector;
    boolean brFlipped;
    if meristemOrientation[currentMeristemNumber] = 1:
        brFlipped := true;
    else:
        brFlipped := false;
    fi;
    brMaxScale := 0;
    brMaxScaleLoc := 0;
    if checkIfBudsLeft@#:
        for budTime = scantokens(sortBuds@#(meristemOrder[currentMeristemNumber])):
            brSizeUpperLimit := checkBud@#(budTime);
            if (brSizeUpperLimit >= brMinSize@#) and (brSizeUpperLimit > brMaxScale):
                mrTime := arctime (mrResolution * budTime) of meristemPath[currentMeristemNumber];
                currentBudTime := mrTime;
                if (arclength(meristemPath[currentMeristemNumber]) > 0):
                    directionVector := 1/2[
                        direction (mrTime-1/100) of meristemPath[currentMeristemNumber],
                        direction (mrTime+1/100) of meristemPath[currentMeristemNumber]];
                    if (directionVector = (0, 0)):
                        directionVector := 1/2[
                            direction (mrTime-101/100) of meristemPath[currentMeristemNumber],
                            direction (mrTime+101/100) of meristemPath[currentMeristemNumber]];
                    fi;
                    brAngle := 90 + angle(directionVector);
                else:
                    brAngle := uniformdeviate(360);
                fi;
                brOrigin := point mrTime of meristemPath[currentMeristemNumber];
                brScale := findRightSize@#(
                    brFlipped,
                    brOrigin,
                    brAngle,
                    meristemParentBranch[currentMeristemNumber],
                    brMinSize@#, brSizeUpperLimit);
                addBud@#(budTime, brScale, 1);
                if brScale > brMaxScale:
                    addBranch@#(makeBranchPath@#(brOrigin, brAngle, brScale, brFlipped), true, brOrigin, brAngle, brScale, brFlipped, true);
                    brMaxScale := brScale;
                    brMaxScaleLocTime := budTime;
                fi;
            fi;
        endfor;
        meristemOrder[currentMeristemNumber] := sortBuds@#(meristemOrder[currentMeristemNumber]);
        if (brMaxScale >= brMinSize@#):
            toNextBranch;
            addBud.common(brMaxScaleLocTime, 0, 5);
            addBranchMeristem;
            addSymBranches;
        fi;
    fi;
enddef;

vardef findRightSize@#(expr brFlipped, brOrigin, brAngle, brParent, minSize, maxSize) =
    save s, rv, intersects, candidateBranchPath;
    boolean intersects;
    path candidateBranchPath;
    rv := maxSize + 2(brsResolution);
    forever:
        rv := rv - 2(brsResolution);
        candidateBranchPath := pathpart makeBranchPath@#(brOrigin, brAngle, rv, brFlipped);
        intersects := checkIfIntersects(
            candidateBranchPath,
            brParent);
        exitif ((rv < minSize) or ((not intersects) and (length(candidateBranchPath) > 0)));
    endfor;
    if (not checkIfIntersects(
        pathpart makeBranchPath@#(brOrigin, brAngle, rv + (brsResolution), brFlipped),
        brParent)):
        rv := rv + (brsResolution);
    fi;
    rv
enddef;

vardef checkIfIntersects(expr brPath, brParent) =
    save intersects, s, i, bbCorners, isInsideOutline;
    boolean intersects, isInsideOutline;
    numeric s[], i;
    pair bbCorners[];
    intersects := false;
    i := brParent;
    s0 := xpart(brPath firstIntersectionTimes branchOutline[i]) + 1/10;
    s1 := 0;
    if s0 < 0:
        intersects := true;
    else:
        if cycle brPath:
            s1 := xpart(reverse(brPath) firstIntersectionTimes branchOutline[i]) + 1/10;
        fi;
        if (arclength(subpath (0, s0) of brPath) > 1/3arclength(brPath))
            or (arclength(subpath (length(brPath) - s1, length(brPath)) of brPath) > 1/3arclength(brPath)):
            intersects := true;
        elseif xpart((subpath (s0, length(brPath) - s1) of brPath)
                intersectiontimes branchOutline[i]) >= 0:
            intersects := true;
        elseif xpart((subpath (1/10, length(brPath) - 1/10) of brPath) intersectiontimes branchPath[i]) > 0:
            intersects := true;
        fi;
    fi;
    if not intersects:
        bbCorners0 := llcorner(brPath);
        bbCorners1 := urcorner(brPath);
        i := -1;
        forever:
            i := i + 1;
            exitif (i > branchNumber) or intersects;
            if (i <> brParent):
                bbCorners2 := llcorner(branchOutline[i]);
                bbCorners3 := urcorner(branchOutline[i]);
                isInsideOutline :=
                    (not ((xpart(bbCorners0) < xpart(bbCorners2)) and (xpart(bbCorners1) < xpart(bbCorners2))))
                    and (not ((xpart(bbCorners0) > xpart(bbCorners3)) and (xpart(bbCorners1) > xpart(bbCorners3))))
                    and (not ((ypart(bbCorners0) < ypart(bbCorners2)) and (ypart(bbCorners1) < ypart(bbCorners2))))
                    and (not ((ypart(bbCorners0) > ypart(bbCorners3)) and (ypart(bbCorners1) > ypart(bbCorners3))));
                if isInsideOutline:
                    if (xpart(brPath intersectiontimes branchOutline[i]) >= 0):
                        intersects := true;
                    elseif (xpart(brPath intersectiontimes branchPath[i]) >= 0):
                        intersects := true;
                    fi;
                fi;
            fi;
        endfor;
    fi;
    intersects
enddef;

% Every type of branches is described here

path branchTemplate.curlA, branchMeristem.curlA[];
numeric branchMeristemOrientation.curlA[],branchMeristemCount.curlA, branchMazSize.curlA;
pair stemVector.curlA;
branchTemplate.curlA := ((1/2,0) for a := 60 step 30 until 360: .. (cosd(a), sind(a)) scaled 1/2(1-a/360) endfor) shifted (-1/2, 0);
branchTemplate.curlA := branchTemplate.curlA rotated 0;
branchMeristem.curlA0 := subpath (1/4, length(branchTemplate.curlA) - 2) of branchTemplate.curlA;
branchMeristemOrientation.curlA0 := 1;
branchMeristem.curlA1 := reverse(subpath (1/4, length(branchTemplate.curlA) - 6) of branchTemplate.curlA);
branchMeristemOrientation.curlA1 := -1;
branchMeristemCount.curlA := 2;
branchMinSize.curlA := 3mm;
branchMaxSize.curlA := 2cm;
stemVector.curlA := (0, 0);

path branchTemplate.curlB, branchMeristem.curlB[];
numeric branchMeristemOrientation.curlB[], branchMeristemCount.curlB, branchMazSize.curlB;
pair stemVector.curlB;
branchTemplate.curlB := ((1/2,0) for a := 60 step 30 until 600: .. (cosd(a), sind(a)) scaled 1/2(1-a/540) endfor) shifted (-1/2, 0);
branchTemplate.curlB := branchTemplate.curlB rotated 0;
branchMeristem.curlB0 := subpath (1/4, length(branchTemplate.curlB) - 4) of branchTemplate.curlB;
branchMeristemOrientation.curlB0 := 1;
branchMeristem.curlB1 := reverse(subpath (1/4, length(branchTemplate.curlB) - 8) of branchTemplate.curlB);
branchMeristemOrientation.curlB1 := -1;
branchMeristemCount.curlB := 2;
branchMinSize.curlB := 3mm;
branchMaxSize.curlB := 2cm;
stemVector.curlB := (0, 0);

path branchTemplate.leafA;
numeric branchMeristemCount.leafA, branchMinSize.leafA, branchMazSize.leafA;
pair stemVector.leafA;
%branchTemplate.leafA := (0, 0){dir(90)} .. (subpath (2, 7) of (fullcircle scaled 2/3) shifted (-3/4, 2/3)) .. {dir(-90)} cycle;
%branchTemplate.leafA := branchTemplate.leafA rotated 15;
branchMeristemCount.leafA := 0;
branchMinSize.leafA := 1/6mm;
branchMaxSize.leafA := 2/5cm;
stemVector.leafA := (0, 0);

path branchTemplate.leafB;
numeric branchMeristemCount.leafB, branchMinSize.leafB, branchMazSize.leafB;
pair stemVector.leafB;
%branchTemplate.leafB := (0, 0){dir(90)} .. (subpath (2, 5) of (fullcircle scaled 3/4) shifted (-4/5, 3/4)){dir(60)} .. {dir(-90)} cycle;
%branchTemplate.leafB := branchTemplate.leafB rotated 15;
branchMeristemCount.leafB := 0;
branchMinSize.leafB := 1/6mm;
branchMaxSize.leafB := 2/5cm;
stemVector.leafB := (0, 0);

path branchTemplate.berryA;
numeric branchMeristemCount.berryA, branchMinSize.berryA, branchMazSize.berryA;
pair stemVector.berryA;
branchTemplate.berryA := fullcircle shifted(-1/2, 0);
branchMeristemCount.berryA := 0;
branchMinSize.berryA := 1mm;
branchMaxSize.berryA := 7/6mm;
stemVector.berryA := (-3/4, 1);

branchMaxSize.common := 20cm; % to make meaningful in the future

string branchTypesList;
branchTypesList := "common, curlA, curlB, leafA, leafB, berryA";

vardef branchPic(expr brNumber) =
    save brType, p, q, t, a, w;
    pair pp[];
    path p[], q[];
    numeric t, a[], w[];
    string brType;
	brType := branchType[brNumber];
    image(
        if (brType = "curlA") or (brType = "curlB"):
            p0 := branchPath[brNumber];
            p1 := ((fullcircle shifted (1/2, 0)) scaled 2/3pt) scaled ornamentScaleFactor;
            if branchFlipped[brNumber]:
                p1 := p1 rotated 180;
            fi;
            p1 := (p1 rotated (angle(direction 0 of reverse(p0)) - 90)) shifted (point 0 of reverse(p0)) ;
            fill p1 withcolor ornamentForegroundColor;
            draw p1 withpen normalpen withcolor ornamentForegroundColor;
            draw p0 withpen normalpen withcolor ornamentForegroundColor;
        elseif (brType = "leafA") or (brType = "leafB"):
            p0 := branchPath[brNumber];
            draw p0 withcolor ornamentForegroundColor withpen thinpen;
			j := 0;
			for i within (branchElements[brNumber]):
				j := j + 1;
				p[j] := pathpart i;
			endfor;
            draw brush(p2)(minStrokeWidth*(2-offsetPathLength)) withcolor ornamentForegroundColor;
			a1 := angle(direction 0 of p2);
			j := 0;
			a1 := 0;
			save leafInitialAngle, shadingPic;
			leafInitialAngle := 30;
			picture shadingPic;
			shadingPic := image( % it's a mess, clean up later
				for i := 0 step (shadingDensity/2)/sind(leafInitialAngle) until arclength(p2):
					j := j + 1;
					t1 := arctime i of p2;
					a0 := angle(direction t1 of p2);
					a1 := a0;% a1 * ((j-1)/j) + a0*(1/j);
					if (branchFlipped[brNumber]):
						a2 := a1 + 70;
						a3 := a1 + leafInitialAngle;
					else:
						a2 := a1 - 70;
						a3 := a1 - leafInitialAngle;
					fi;
					pp1 := point t1 of p2;
					pp2 := pp1 shifted (dir(a2)*1/100pt);
					pp3 := pp1 shifted (dir(a2)*(arclength(p2)/3));
					q1 := pp2 {dir(a3)} .. pp3;
					pp0 := q1 intersectiontimes p1;
					q1 := subpath (0, xpart(pp0)) of q1;
					q1 := pathSubdivide (q1, 8);
					if (length(q1) > shadingDensity/2):
						if known pp5:
							pp4 := pp5;
						else:
							pp4 := point 0 of reverse(q1) shifted (shadingDensity, 0);
						fi;
						pp5 := point 0 of reverse(q1);
						w1 := (shadingDensity/2);
						w1 := w1 * abs(sind(a3 - a0));
						a4 := angle(direction ypart(pp0) of p1);
						if branchFlipped[brNumber]:
							a4 := a4 + 180;
						fi;
						a5 := angle(direction 0 of reverse(q1));
						a6 := a5-a4;
						w2 := abs(pp4-pp5);
						w2 := w2 * sind(a6);
						draw brush(q1)(maxShadingStrokeWidth*(3/2-offsetPathLength)* orderFade(offsetPathLength[w1,w2],j)) withcolor ornamentForegroundColor;
					fi;
				endfor;
			);
			clip shadingPic to p0;
			draw shadingPic;
		elseif brType = "berryA":
			p0 := branchPath[brNumber];
			if branchFlipped[brNumber]:
			p0 := reverse(p0);
			fi;
			pp1 := point 0 of  p0;
			pp2 := 1/2[pp1, point 4 of p0];
			pp3 := point 1 of  p0;
			pp4 := 1/2[point 5 of p0, pp2];
			w1 := branchScale[brNumber];
			a1 := branchAngle[brNumber] + 90;
			if branchFlipped[brNumber]:
				a1 := a1 + 180;
			fi;
			draw branchOrigin[brNumber] {dir(a1)} .. pp3 withpen normalpen withcolor ornamentForegroundColor;
			fill p0 withcolor ornamentBackgroundColor;
			draw sphere.c(w1) shifted pp2 withcolor ornamentForegroundColor;
			fill (fullcircle scaled (1pt*ornamentScaleFactor)) shifted pp4 withcolor ornamentForegroundColor;
        else:
            if(length(branchPath[brNumber]) > 0):
                draw branchPath[brNumber] withcolor ornamentForegroundColor withpen normalpen;
            fi;
        fi;
    )
enddef;

%
% Fills stand for fills, paths stand for branches.
% Colors determine properties.
% red = 1, means "branch is visible"
% green = 1, means "branch has meristem"
%

def pictureToBranches (expr seedPicture) =
begingroup
save pathToMakeBranch, numberOfParts, i, minSize;
    path pathToMakeBranch[];
    numeric numberOfParts, minSize;
    minSize := 20mrResolution;
    for particularPath within seedPicture:
        if not filled particularPath:
            pathToMakeBranch0 := pathpart particularPath;
            numberOfParts := ceiling(arclength(pathToMakeBranch0) / minSize);
            if (numberOfParts = 0):
                numberOfParts := 1;
            fi;
            for i := 1 step 1 until numberOfParts:
                pathToMakeBranch1 := subpath (
                    (arctime ((i - 1) * arclength(pathToMakeBranch0)/numberOfParts) of pathToMakeBranch0),
                    (arctime (i * arclength(pathToMakeBranch0)/numberOfParts) of pathToMakeBranch0)
                    ) of pathToMakeBranch0;
                addBranch.generic(pathToMakeBranch1, redpart(colorpart particularPath) = 1, (0, 0), 0, 1, false, false);
                if (greenpart(colorpart particularPath) = 1):
                    addMeristem (pathToMakeBranch1, 1, branchNumber);
                fi;
            endfor;
        fi;
    endfor;
endgroup
enddef;

vardef produceOrnamentImage(expr seedPicture, ornScaleFactor, bgColor, fgColor, symMode, branchIterations, leafIterations, berryIterations) =
save branchNumber, meristemNumber, symmetryMode, ornamentBackgroundColor, ornamentForegroundColor;
save ornamentScaleFactor, ornamentImage;
save mrResolution, olThickness, brsResolution, brMinSize, brMaxSize, stVector;

    ornamentScaleFactor := ornScaleFactor;
	mrResolution := meristemResolution * ornamentScaleFactor;
	olThickness := outlineThickness * ornamentScaleFactor;
	brsResolution := branchSizeResolution * ornamentScaleFactor;

    forsuffixes i := scantokens(branchTypesList):
        brMaxSize.i := branchMaxSize.i * ornamentScaleFactor;
        brMinSize.i := branchMinSize.i * ornamentScaleFactor;
        if (pair stemVector.i):
			pair stVector.i;
			stVector.i := stemVector.i * ornamentScaleFactor;
		fi;
    endfor;
	
    color ornamentBackgroundColor, ornamentForegroundColor;
    ornamentForegroundColor := fgColor;
    ornamentBackgroundColor := bgColor;
    branchNumber := -1;
    meristemNumber := -1;
    symmetryMode := symMode;

    forsuffixes i := scantokens(branchTypesList):
        path meristemBuds.i[];
    endfor;

    picture ornamentImage;
    pictureToBranches(seedPicture);

    for j := 0 step 1 until branchIterations - 1:
        for i = scantokens shuffleNumbers(meristemNumber):
            if(uniformdeviate(2) > 1):
                positionBranch.curlA(i);
            else:
                positionBranch.curlB(i);
            fi;
        endfor;
    endfor;

    for j := 0 step 1 until leafIterations - 1:
        for i = scantokens shuffleNumbers(meristemNumber):
			if(meristemType[i] <> "generic"):
				if(uniformdeviate(2) > 1):
					positionBranch.leafA(i);
				else:
					positionBranch.leafB(i);
				fi;
			fi;
        endfor;
    endfor;

    for j := 0 step 1 until berryIterations - 1:
        for i = scantokens shuffleNumbers(meristemNumber):
			positionBranch.berryA(i);
        endfor;
    endfor;
    
    image(
        for particularPath within seedPicture:
            if filled particularPath:
                if (redpart(colorpart particularPath) = 1):
                    fill pathpart particularPath withcolor ornamentForegroundColor;
                else:
                    fill pathpart particularPath withcolor ornamentBackgroundColor;
                fi;
            fi;
        endfor;
        for i := 0 step 1 until branchNumber:
            if branchActive[i]:
                draw branchPic(i);
            fi;
        endfor;
        )
enddef;
