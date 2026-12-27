MetaPost + TeX rendition of [Oliver Byrne's "The first six books of the
Elements of Euclid"](https://en.wikipedia.org/wiki/Oliver_Byrne_(mathematician)#Byrne.27s_Euclid)

<p align="center"><img src="https://github.com/user-attachments/assets/3165f752-71ed-4806-9695-17f1f4bac477" width="75%"></p>

This project is not intended to create the exact copy of the original, but
rather is an attempt to implement all its most important features in a way that
would allow easy modification and creation of similarly styled geometric proofs.

<img src="https://github.com/user-attachments/assets/ef568a1e-7402-4d56-9c8b-9a29bad59b44" width="100%">

Beyond reproducing Byrne's original design elements, this version
contains some improvments over the original. E.g., it has a mechanism to
add small letters to Byrne's colorful diagrams, as suggested by Edward
Tufte in [Envisioning Information](https://www.edwardtufte.com/tufte/books_ei).
This feature is turned on by default in the Russian version and can be
turned on with one line in the English version (though, since small
letters take space, overall layout may need some adjustment).

First iterations of the project are described in a [blog post](https://habr.com/en/post/452520/).
Though the project progressed significantly since its publication.

All the code for this now exists as a standalone LaTeX
[package](https://github.com/jemmybutton/byrne-latex), it is also
[on CTAN](https://www.ctan.org/pkg/byrne),and can be used by employing 
`\usepackage{byrne}`.

<img src="https://github.com/user-attachments/assets/ea34ad97-b511-4301-9f46-cbcadc37541e" width="100%">

This edition also features initials and vignettes with procedurally-generated
ornaments, produced using [fiziko](https://github.com/jemmybutton/fiziko) 
MetaPost library. 

<img src="https://github.com/user-attachments/assets/ed3ec710-2440-4aab-ba4c-4a41d5cd91e3" width="100%">

The book itself (byrne-en-latex.tex) and its Russian translation
(byrne-ru-latex.tex) are licensed under CC-BY-SA 4.0.

To build the book run `lualatex byrne-en-latex.tex` or
`lualatex byrne-ru-latex.tex` within the book directory. To generate the
initials run `mpost lettrines.mp` within `\lettrines` directory.

NB you need the latest version of `byrne` LaTeX package to build the 
book. For this, clone [`byrne-latex` repo](https://github.com/jemmybutton/byrne-latex)
and copy `byrne.*` to the book directory.

See Actions for fresher pdfs (unless they are expired).
