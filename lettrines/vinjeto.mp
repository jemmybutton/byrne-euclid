%    vinjeto 0.2.2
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

if not known fizikoLoaded:
	input fiziko;
else:
	if not fizikoLoaded:
		input fiziko;
	fi;
fi;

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
    "0" for i := 1 step 1 until n: & ", " & decimal(i) endfor
enddef;

vardef shuffleNumbers (expr n) =
	save residualNumbers, updatedResidualNumbers, shuffledNumbers, randomPick, k;
    string residualNumbers, updatedResidualNumbers, shuffledNumbers;
    numeric randomPick, k;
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

vardef makeBranchPath@#(expr brOrigin, brAngle, brBudTime, scaleNumber, brFlipped, makeWholePic) =
	save brPath, p;
	path brPath, p[];
	if makeWholePic:
		save brPic;
		picture brPic;
	fi;
	if str @# = "leafA":
		save brScale, t, sideSign;
		numeric brScale, t[], sideSign;
		brScale := brMaxSize@# - scaleNumber*brsResolution;
		if brFlipped:
			sideSign := -1;
			p1 := subpath (brBudTime, length(meristemPath[currentMeristemNumber])) of meristemPath[currentMeristemNumber];			
		else:
			sideSign := 1;
			p1 := subpath (brBudTime, 0) of meristemPath[currentMeristemNumber];		
		fi;
		t0 := length(p1);
		t1 := arctime brScale of p1;
		if (t1 <= t0) and (arclength(p1) >= brScale):
			t2 := arctime brScale*4/5 of p1;
			p2 := offsetPath(subpath (0, t1) of p1)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/2));
			p3 := offsetPath(subpath (0, t2) of p1)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/7));
			brPath := reverse(p2{((direction 0 of reverse (p2)) rotated (180-110*sideSign))}..reverse(p3)--cycle);
			if (countIntersections(brPath, branchOutline[meristemParentBranch[currentMeristemNumber]], 3, false)) = 2:
				if (makeWholePic):
					brPic := image(
						draw brPath;
						draw p2;
						draw p3;
						draw p1;
					);
				fi;
			else:
				brPath := (0, 0);
				if (makeWholePic):
					brPic := image(
						draw brPath;
					);
				fi;
			fi; 
		else:
			brPath := (0,0);
			if (makeWholePic):
				brPic := image(
					draw brPath;
				);
			fi;
		fi;
	elseif str @# = "leafB":
		save brScale, t, sideSign;
		numeric brScale, t[], sideSign;
		brScale := brMaxSize@# - scaleNumber*brsResolution;
		if brFlipped:
			sideSign := -1;
			p1 := subpath (brBudTime, length(meristemPath[currentMeristemNumber])) of meristemPath[currentMeristemNumber];			
		else:
			sideSign := 1;
			p1 := subpath (brBudTime, 0) of meristemPath[currentMeristemNumber];		
		fi;
		t0 := length(p1);
		t1 := arctime brScale of p1;
		if (t1 <= t0) and (arclength(p1) >= brScale):
			t2 := arctime brScale*4/5 of p1;
			p2 := offsetPath(subpath (0, t1) of p1)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/2));
			p3 := offsetPath(subpath (0, t2) of p1)(sideSign*(0pt + (offsetPathLength**2)*brScale*1/7));
			brPath := reverse(p2{((direction 0 of reverse (p2)) rotated (180-110*sideSign))}..reverse(p3)--cycle);
			if (countIntersections(brPath, branchOutline[meristemParentBranch[currentMeristemNumber]], 3, false)) = 2:
				if (makeWholePic):
					brPic := image(
						draw brPath;
						draw p2;
						draw p3;
						draw p1;
					);
				fi;
			else:
				brPath := (0, 0);
				if (makeWholePic):
					brPic := image(
						draw brPath;
					);
				fi;
			fi; 
		else:
			brPath := (0,0);
			if (makeWholePic):
				brPic := image(
					draw brPath;
				);
			fi;
		fi;
	elseif (str @# = "curlA") or (str @# = "curlB"):
		brPath := applyBranchTransform(brTemplateSizes@#[scaleNumber], brTemplateFlippedSizes@#[scaleNumber], brOrigin, brAngle, brFlipped);
		if xpart((subpath (1/10, length(brPath)) of brPath) intersectiontimes branchPath[meristemParentBranch[currentMeristemNumber]]) > 0:
			brPath := (0, 0);
		elseif xpart((subpath ((arctime 7olThickness of brPath), length(brPath)) of brPath) intersectiontimes branchOutline[meristemParentBranch[currentMeristemNumber]]) > 0:
			brPath := (0, 0);
		fi;
		if (makeWholePic):
			brPic := image(
				draw brPath;
			);
		fi;	
	elseif (str @# = "berryA"):
		brPath := applyBranchTransform(brTemplateSizes@#[scaleNumber], brTemplateFlippedSizes@#[scaleNumber], brOrigin, brAngle, brFlipped);
		if xpart((subpath(2, 6) of brPath) intersectiontimes branchOutline[meristemParentBranch[currentMeristemNumber]]) > 0:
			brPath := (0, 0);
		elseif xpart(brPath intersectiontimes branchPath[meristemParentBranch[currentMeristemNumber]]) > 0:
			brPath := (0, 0);
		fi;
		if (makeWholePic):
			brPic := image(
				draw brPath;
			);
		fi;	
	fi;
	if (makeWholePic):
		brPic
	else:
		brPath
	fi
enddef;

vardef applyBranchTransform (expr branchPath, branchPathFlipped, brOrigin, brAngle, brFlipped) =
    ((if brFlipped: branchPathFlipped else: branchPath fi) rotated brAngle) shifted brOrigin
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
    branchOutlineAndBranchItself[branchNumber + 1] := pathOutline(brPathToStore, olThickness) -- brPathToStore;
    branchOutlineLLx[branchNumber + 1] := xpart(llcorner(branchOutline[branchNumber + 1]));
    branchOutlineLLy[branchNumber + 1] := ypart(llcorner(branchOutline[branchNumber + 1]));
    branchOutlineURx[branchNumber + 1] := xpart(urcorner(branchOutline[branchNumber + 1]));
    branchOutlineURy[branchNumber + 1] := ypart(urcorner(branchOutline[branchNumber + 1]));
    branchActive[branchNumber + 1] := brActive;
    branchOrigin[branchNumber + 1] := brOrigin;
    branchAngle[branchNumber + 1] := brAngle;
    branchScale[branchNumber + 1] := brScale;
    branchFlipped[branchNumber + 1] := brFlipped;
    if known currentMeristemNumber:
		branchParent[branchNumber + 1] := meristemParentBranch[currentMeristemNumber];
	else:
		branchParent[branchNumber + 1] := -1;
    fi;
    if known currentMeristemNumber:
		branchParentMeristem[branchNumber + 1] := meristemSegment[currentMeristemNumber];
	else:
		branchParentMeristem[branchNumber + 1] := -1;
    fi;
    if not postpone:
        toNextBranch;
    fi;
enddef;

vardef toNextBranch =
    branchNumber := branchNumber + 1;
enddef;

vardef addMeristem@#(expr mrPath, mrOrientation, mrSegment, mrParentBranch) =
    meristemNumber := meristemNumber + 1;
    meristemPath[meristemNumber] := mrPath;
    meristemOrientation[meristemNumber] := mrOrientation;
    meristemSegment[meristemNumber] := mrSegment;
    meristemParentBranch[meristemNumber] := mrParentBranch;
    meristemOrder[meristemNumber] := shuffleNumbers(floor(arclength(meristemPath[meristemNumber])/mrResolution));
    if (length(str @#) > 0):
        meristemType[meristemNumber] := str @#;
    else:
        meristemType[meristemNumber] := "generic";
    fi;
enddef;

vardef addBranchMeristem@# =
    save mrOrientation, mrSegment, mrPath;
    path mrPath;
    numeric mrOrientation;
    for i := 0 step 1 until branchMeristemCount.scantokens(branchType[branchNumber]) - 1:
        mrOrientation := branchMeristemOrientation.scantokens(branchType[branchNumber])[i];
        mrSegment := branchMeristemSegment.scantokens(branchType[branchNumber])[i];
        mrPath := branchMeristem.scantokens(branchType[branchNumber])[i];
        if branchFlipped[branchNumber]:
            mrOrientation := -mrOrientation;
            mrPath := mrPath yscaled -1;
            mrPath := reverse(mrPath);
        fi;
        mrPath := mrPath;
        addMeristem.scantokens(branchType[branchNumber])(
            ((mrPath
                scaled (brMaxSize@# - branchScale[branchNumber]*brsResolution)) 
                rotated branchAngle[branchNumber])
                shifted branchOrigin[branchNumber],
            mrOrientation,
            mrSegment,
            branchNumber);
    endfor;
enddef;

vardef addSymBranches =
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
        for i := -1 step 1 until 1:
            for j := -1 step 1 until 1:
                if (i <> 0) or (j <> 0):
                    addBranch.scantokens(branchType[branchNumber])(
                        branchElements[branchNumber] shifted (i*tileWidth, j*tileHeight),
                        false,
                        branchOrigin[branchNumber] shifted (i*tileWidth, j*tileHeight),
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
        meristemBuds.@#[currentMeristemNumber] := (1, 0);
        for i := 1 step 1 until floor(arclength(meristemPath[currentMeristemNumber])/(mrResolution)):
            meristemBuds.@#[currentMeristemNumber] := meristemBuds.@#[currentMeristemNumber] -- (1, 0);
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
	if not known meristemBuds.@#[currentMeristemNumber]:
		1
	else:
		xpart(point mrLocTime of meristemBuds.@#[currentMeristemNumber])
	fi
enddef;

vardef checkIfBudsLeft@# =
    if not known meristemBuds.@#[currentMeristemNumber]:
        true
    else:
        xpart(ulcorner(meristemBuds.@#[currentMeristemNumber])) <= branchNSizes@#
    fi
enddef;

vardef sortBuds@#(expr budsList) =
	save pivot, preList, postList, nPre, nPost, isSorted, budValue, lastValue, rv;
    numeric pivot, budValue, lastValue, nPre, nPost;
    string preList, postList, rv;
    boolean isSorted;
    isSorted := true;
    preList := "";
    postList := "";
    nPre := 0;
    nPost := 0;
    lastValue := -infinity;
    for i = scantokens(budsList):
        budValue := checkBud@#(i);
        if (unknown pivot):
            pivot := budValue;
        fi;
        if (budValue > pivot):
            if (length(postList) > 0):
                postList :=  ", " & postList;
            fi;
            postList := decimal(i) & postList;
            nPost := nPost + 1;
        elseif (budValue < pivot):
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
        if (budValue < lastValue):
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
    save budTime, brAngle, brOrigin, brSizeUpperLimit, brMaxOrigin, brMaxBudTime, brMaxAngle, brMaxScale, brMaxScaleLoc, brFlipped, directionVector, currentMeristemNumber, currentBudTime;
    path brCandidatePath;
    numeric budTime, brAngle, brScale, brMaxBudTime, brMaxAngle, brMaxScale, brMaxScaleLoc, currentMeristemNumber, currentBudTime;
    currentMeristemNumber := mrNumber;
    pair brOrigin, directionVector, brMaxOrigin;
    boolean brFlipped;
    if meristemOrientation[currentMeristemNumber] = 1:
        brFlipped := true;
    else:
        brFlipped := false;
    fi;
    brMaxScale := infinity;
    brMaxScaleLoc := 0;
    if checkIfBudsLeft@#:
        for budTime = scantokens(sortBuds@#(meristemOrder[currentMeristemNumber])):
            brSizeUpperLimit := checkBud@#(budTime);
            exitif (brSizeUpperLimit > branchNSizes@#) or (brSizeUpperLimit >= brMaxScale);
			currentBudTime := arctime (mrResolution * budTime) of meristemPath[currentMeristemNumber];
			if (arclength(meristemPath[currentMeristemNumber]) > 0):
				directionVector := 1/2[
					direction (currentBudTime-1/100) of meristemPath[currentMeristemNumber],
					direction (currentBudTime+1/100) of meristemPath[currentMeristemNumber]];
				if (directionVector = (0, 0)):
					directionVector := 1/2[
						direction (currentBudTime-101/100) of meristemPath[currentMeristemNumber],
						direction (currentBudTime+101/100) of meristemPath[currentMeristemNumber]];
				fi;
				brAngle := 90 + angle(directionVector);
			else:
				brAngle := uniformdeviate(360);
			fi;
			brOrigin := point currentBudTime of meristemPath[currentMeristemNumber];
			brScale := findRightSize@#(
				brFlipped,
				brOrigin,
				brAngle,
				currentBudTime,
				brSizeUpperLimit);
			addBud@#(budTime, brScale, 1);
			if (brScale < brMaxScale):
				brMaxScale := brScale;
				brMaxScaleLocTime := budTime;
				if (brScale <= branchNSizes@#):
					brMaxOrigin := brOrigin;
					brMaxAngle := brAngle;
					brMaxBudTime := currentBudTime;
				fi;
			fi;
        endfor;
        meristemOrder[currentMeristemNumber] := sortBuds@#(meristemOrder[currentMeristemNumber]);
        if (brMaxScale <= branchNSizes@#):
			addBranch@#(makeBranchPath@#(brMaxOrigin, brMaxAngle, brMaxBudTime, brMaxScale, brFlipped, true), true, brMaxOrigin, brMaxAngle, brMaxScale, brFlipped, false);
            forsuffixes bt := scantokens(liveBranchTypesList): % suppress meristem for all types of branches
				addBud.bt(brMaxScaleLocTime, branchNSizes.bt + 1, 5);
            endfor;
            addBranchMeristem@#;
            addSymBranches;
        fi;
    fi;
enddef;

vardef findRightSize@#(expr brFlipped, brOrigin, brAngle, brBudTime, maxSize) =
    save rv, intersects, candidateBranchPath;
    boolean intersects;
    path candidateBranchPath;
	rv := branchNSizes@# + 1;
    for i := maxSize step 2 until branchNSizes@# + 2:
		if (i < branchNSizes@#):
			candidateBranchPath := makeBranchPath@#(brOrigin, brAngle, brBudTime, i, brFlipped, false);
			if (length(candidateBranchPath) > 0):
				intersects := checkIfIntersects(candidateBranchPath, brFlipped);
			else:
				intersects := true;
			fi;
			if (not intersects): rv := i; fi;
		else:
			rv := i;
			intersects := true;
		fi;
        exitif (not intersects);
    endfor;
    if (rv > 1) and (rv < branchNSizes@# + 1):
		candidateBranchPath := makeBranchPath@#(brOrigin, brAngle, brBudTime, rv - 1, brFlipped, false);
		if (length(candidateBranchPath) > 0):
			if (not checkIfIntersects(candidateBranchPath, brFlipped)):
				rv := rv - 1;
			fi;
		fi;
	fi;
    rv
enddef;

vardef checkIfIntersects(expr brPath, brFlipped) =
    save intersects, bbCorners;
	pair bbCorners[];
    boolean intersects;
    intersects := false; % self-intersections are checked in makebranchpath
	bbCorners0 := llcorner(brPath);
	bbCorners1 := urcorner(brPath);
	for i := 0 step 1 until branchNumber:
		if not ((branchParent[i] = meristemParentBranch[currentMeristemNumber]) 
			and (branchFlipped[i] <> brFlipped)
			and (branchParentMeristem[i] = meristemSegment[currentMeristemNumber])):
			if (i <> meristemParentBranch[currentMeristemNumber]): % it's faster when nested
				if 	(not ((xpart(bbCorners1) < branchOutlineLLx[i]))):
					if (not ((xpart(bbCorners0) > branchOutlineURx[i]))):
						if (not ((ypart(bbCorners1) < branchOutlineLLy[i]))):
							if (not ((ypart(bbCorners0) > branchOutlineURy[i]))):
								if (xpart(brPath intersectiontimes branchOutlineAndBranchItself[i]) >= 0): % there was also a check for intersection brPath[i] before
									intersects := true;
								fi;
							fi;
						fi;
					fi;
				fi;
			fi;
		fi;
		exitif intersects;
	endfor;
    intersects
enddef;

% Every type of branches is described here

path branchTemplate.curlA, branchMeristem.curlA[];
numeric branchMeristemOrientation.curlA[], branchMeristemSegment.curlA[], branchMeristemCount.curlA, branchMaxSize.curlA;
branchTemplate.curlA := ((1/2,0) for a := 60 step 30 until 360: .. (cosd(a), sind(a)) scaled 1/2(1-a/360) endfor) shifted (-1/2, 0);
branchTemplate.curlA := branchTemplate.curlA rotated 0;
branchMeristem.curlA0 := subpath (1/8, length(branchTemplate.curlA) - 4) of branchTemplate.curlA;
branchMeristemOrientation.curlA0 := 1;
branchMeristemSegment.curlA0 := 1;
branchMeristem.curlA1 := reverse(subpath (1/4, length(branchTemplate.curlA) - 6) of branchTemplate.curlA);
branchMeristemOrientation.curlA1 := -1;
branchMeristemSegment.curlA1 := 1;
branchMeristemCount.curlA := 2;
branchMinSize.curlA := 5/2mm;
branchMaxSize.curlA := 2cm;

path branchTemplate.curlB, branchMeristem.curlB[];
numeric branchMeristemOrientation.curlB[],branchMeristemSegment.curlB[], branchMeristemCount.curlB, branchMaxSize.curlB;
branchTemplate.curlB := ((1/2,0) for a := 60 step 30 until 600: .. (cosd(a), sind(a)) scaled 1/2(1-a/540) endfor) shifted (-1/2, 0);
branchTemplate.curlB := branchTemplate.curlB rotated 0;
branchMeristem.curlB0 := subpath (1/8, length(branchTemplate.curlB)/2) of branchTemplate.curlB;
branchMeristemOrientation.curlB0 := 1;
branchMeristemSegment.curlB0 := 1;
branchMeristem.curlB1 := subpath (length(branchTemplate.curlB)/2, length(branchTemplate.curlB) - 9) of branchTemplate.curlB;
branchMeristemOrientation.curlB1 := 1;
branchMeristemSegment.curlB1 := 2;
branchMeristem.curlB2 := reverse(subpath (1/4, length(branchTemplate.curlB) - 11) of branchTemplate.curlB);
branchMeristemOrientation.curlB2 := -1;
branchMeristemSegment.curlB2 := 1;
branchMeristemCount.curlB := 3;
branchMinSize.curlB := 5/2mm;
branchMaxSize.curlB := 2cm;

path branchTemplate.leafA;
numeric branchMeristemCount.leafA, branchMinSize.leafA, branchMaxSize.leafA;
branchMeristemCount.leafA := 0;
branchMinSize.leafA := 2mm;
branchMaxSize.leafA := 5mm;

path branchTemplate.leafB;
numeric branchMeristemCount.leafB, branchMinSize.leafB, branchMaxSize.leafB;
branchMeristemCount.leafB := 0;
branchMinSize.leafB := 2mm;
branchMaxSize.leafB := 5mm;

path branchTemplate.berryA;
numeric branchMeristemCount.berryA, branchMinSize.berryA, branchMaxSize.berryA;
branchTemplate.berryA := fullcircle shifted(-1/2, 0) shifted (-2/10, 4/10);
branchMeristemCount.berryA := 0;
branchMinSize.berryA := 1mm;
branchMaxSize.berryA := branchMinSize.berryA + 3branchSizeResolution;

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
            draw brush(p2)(minStrokeWidth*(3/2-1/2offsetPathLength)) withcolor ornamentForegroundColor;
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
						pp4 := (direction ypart(pp0) of p1);
						pp5 := direction 0 of reverse(q1);
						if abs(pp4) > 0:
							a4 := angle(pp4);
						else:
							a4 := (angle(point 1 of p1) - (point 0 of p1));
						fi;
						if branchFlipped[brNumber]:
							a4 := a4 + 180;
						fi;
						if abs(pp5) > 0:
							a5 := angle(pp5);
						else:
							a5 := angle((point 1 of reverse(q1))-(point 0 of reverse(q1)));
						fi;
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
			pp1 := point 0 of  p0;
			pp2 := 1/2[pp1, point 4 of p0];
			pp3 := point 1 of  p0;
			pp4 := 1/2[point 5 of p0, pp2];
			w1 := (brMaxSize.berryA - branchScale[brNumber]*brsResolution);
			a1 := branchAngle[brNumber] + 90;
			if branchFlipped[brNumber]:
				a1 := a1 + 180;
			fi;
			draw branchOrigin[brNumber] {dir(a1)} .. pp3 withpen thinpen withcolor ornamentForegroundColor;
			draw sphere.cs(w1) shifted pp2 withcolor ornamentForegroundColor;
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
save pathToMakeBranch, numberOfParts, minSize, t;
    path pathToMakeBranch[];
    numeric numberOfParts, minSize, t;
    minSize := 10mrResolution;
    for particularPath within seedPicture:
        if not filled particularPath:
            pathToMakeBranch0 := pathpart particularPath;
            if greenpart(colorpart particularPath) = 1:
				numberOfParts := ceiling(arclength(pathToMakeBranch0) / minSize);
			else:
				numberOfParts := 1;
			fi;
            if (numberOfParts = 0):
                numberOfParts := 1;
            fi;
            pathToMakeBranch2 := pathToMakeBranch0;
            for i := 1 step 1 until numberOfParts:
				t := (arctime (arclength(pathToMakeBranch0)/numberOfParts) of pathToMakeBranch2); 
                pathToMakeBranch1 := subpath (0, t) of pathToMakeBranch2; % if done in one step, it causes arithmetic overflow with very long paths
                pathToMakeBranch2 := subpath (t, length(pathToMakeBranch2)) of pathToMakeBranch2;
                addBranch.generic(pathToMakeBranch1, redpart(colorpart particularPath) = 1, (0, 0), 0, 1, false, false);
                if (greenpart(colorpart particularPath) = 1):
                    addMeristem (pathToMakeBranch1, 1, 1, branchNumber);
                fi;
            endfor;
        fi;
    endfor;
endgroup
enddef;

string branchTypesList;
branchTypesList := "common, curlA, curlB, leafA, leafB, berryA";

string liveBranchTypesList;
liveBranchTypesList := "curlA, curlB, leafA, leafB, berryA";

string templatedBranchTypesList;
templatedBranchTypesList := "curlA, curlB, berryA";

numeric k;
forsuffixes i := scantokens(liveBranchTypesList):
	if known branchTemplate.i:
		path branchTemplateFlipped.i;
		branchTemplateFlipped.i := branchTemplate.i yscaled -1;
		path branchTemplateSizes.i[], branchTemplateFlippedSizes.i[];
	fi;
	numeric branchNSizes.i;
	k := 0;
	for j := branchMaxSize.i step -branchSizeResolution until branchMinSize.i:
		k := k + 1;
		if known branchTemplate.i:
			branchTemplateSizes.i[k] := branchTemplate.i scaled (j-branchSizeResolution);
			branchTemplateFlippedSizes.i[k] := branchTemplateFlipped.i scaled (j-branchSizeResolution);
		fi;
	endfor;
	branchNSizes.i := k;
endfor;


picture branchElements[];
path branchPath[], branchOutline[], branchOutlineAndBranchItself[], meristemPath[];
pair branchOrigin[];
numeric branchOutlineLLx[], branchOutlineURx[], branchOutlineLLy[], branchOutlineURy[];
string branchType[], meristemType[], meristemOrder[];
numeric branchNumber, branchAngle[], branchScale[], meristemOrientation[], meristemParentBranch[], branchParent[], branchParentMeristem[];
boolean branchActive[], branchFlipped[];

vardef produceOrnamentImage(expr seedPicture, ornScaleFactor, fgColor, symMode, branchIterations, leafIterations, berryIterations) =
save branchNumber, meristemNumber, symmetryMode, ornamentForegroundColor;
save ornamentScaleFactor, ornamentImage;
save mrResolution, olThickness, brsResolution, brMinSize, brMaxSize, meristemBuds;

    ornamentScaleFactor := ornScaleFactor;
    
	mrResolution := meristemResolution * ornamentScaleFactor;
	olThickness := outlineThickness * ornamentScaleFactor;
	brsResolution := branchSizeResolution * ornamentScaleFactor;

    forsuffixes i := scantokens(liveBranchTypesList):
        brMaxSize.i := branchMaxSize.i * ornamentScaleFactor;
        brMinSize.i := branchMinSize.i * ornamentScaleFactor;
    endfor;

	forsuffixes i := scantokens(liveBranchTypesList):
		path meristemBuds.i[];
	endfor;
	
	forsuffixes i := scantokens(templatedBranchTypesList):
		path brTemplate.i, brTemplateFlipped.i, brTemplateSizes.i[], brTemplateFlippedSizes.i[];
		brTemplate.i := branchTemplate.i if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi;
		brTemplateFlipped.i := branchTemplateFlipped.i if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi;
		for j := 1 step 1 until branchNSizes.i:
			brTemplateSizes.i[j] := branchTemplateSizes.i[j] if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi; 
			brTemplateFlippedSizes.i[j] := branchTemplateFlippedSizes.i[j] if (ornamentScaleFactor <> 1): scaled ornamentScaleFactor fi; 
		endfor;
	endfor;

    color ornamentForegroundColor;
    ornamentForegroundColor := fgColor;
    branchNumber := -1;
    meristemNumber := -1;
    symmetryMode := symMode;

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
			if(meristemType[i] <> "generic"):
				positionBranch.berryA(i);
			fi;
        endfor;
    endfor;
    
    save fillsImage;
    picture fillsImage;
    fillsImage := image();
    
    image(
        for particularPath within seedPicture:
            if filled particularPath:
                if (redpart(colorpart particularPath) = 1):
                    addto fillsImage also image (fill pathpart particularPath withcolor ornamentForegroundColor);
                else:
					fillsImage := fillsImage maskedWith reverse(pathpart particularPath);
                fi;
            fi;
        endfor;
        draw fillsImage;
        for i := 0 step 1 until branchNumber:
            if branchActive[i]:
                draw branchPic(i);
            fi;
        endfor;
        )
enddef;
