\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{ewp}[2026/11/08 EWP Thesis]

\newif\ifewp@thesis
\newif\ifewp@wsm
\def\ewp@bhtmodus{entwurf}
\DeclareOption{expose}{}
\DeclareOption{wsm}{\ewp@wsmtrue}
\DeclareOption{thesis}{\ewp@thesistrue}
% thesis: an bht vorlage orientiert
\DeclareOption{entwurf}{\def\ewp@bhtmodus{entwurf}}
\DeclareOption{abgabe}{\def\ewp@bhtmodus{abgabe}}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{scrartcl}%
  \PassOptionsToClass{\CurrentOption}{book}}
\ProcessOptions\relax

% --- bht vorlagen -----------------------------------------------------
\ifewp@thesis
  \LoadClass[11pt,a4paper,oneside]{book}
  \RequirePackage{float}
  \RequirePackage[\ewp@bhtmodus]{bhtThesis}
  \RequirePackage{xspace}
  \AtBeginDocument{\pagestyle{fancy}}
\else
  \LoadClass[11pt,a4paper,parskip=half,headsepline,toc=bibliography]{scrartcl}
% --- font -----------------------------------------------------
\RequirePackage[T1]{fontenc}
\RequirePackage{lmodern} % Basis für serifenlose Schrift, Code und Formeln
\IfFileExists{bchr8t.tfm}{\RequirePackage{charter}}{%
  \ClassWarningNoLine{ewp}{Charter fehlt, nutze Latin Modern}}
\RequirePackage[ngerman]{babel}

% --- layout -----------------------------------------------------
\RequirePackage[
  a4paper,
  top=2.5cm,
  bottom=2.5cm,
  right=2.5cm,
  left=2.5cm
]{geometry}
\fi
\IfFileExists{csquotes.sty}{\RequirePackage[autostyle]{csquotes}}{}
\providecommand\enquote[1]{\glqq#1\grqq{}}
\RequirePackage{microtype}
\setlength{\emergencystretch}{3em}

% --- content -----------------------------------------------------
\RequirePackage{amsmath,amssymb}
\RequirePackage{graphicx}
\graphicspath{{assets/}}
\RequirePackage{booktabs,tabularx,longtable}
\RequirePackage{float}
\RequirePackage{caption,subcaption}
\RequirePackage{xcolor}
\RequirePackage{listings}
\lstset{
  basicstyle=\ttfamily\small,
  breaklines=true,
  columns=fullflexible,
  keepspaces=true,
  frame=single,
  rulecolor=\color{black!30}
}
\RequirePackage{etoolbox}

% --- bibtex & literatur -----------------------------------------------------
\let\@cite@ofmt\relax

% --- 2x rendern für literatur und internetquellen -----------------------------------------------------
\newcommand\ewp@bibteil[2]{%
  \begin{btSect}{library/#1}
    \ifewp@thesis\section*{#2}\else\subsection*{#2}\fi
    \btPrintCited
  \end{btSect}}
\IfFileExists{bibtopic.sty}{%
  \RequirePackage{bibtopic}
  \bibliographystyle{library/vorlagen/bhtThesis/tryout/myapalike}
  \newcommand\ewp@bibinhalt{%
    \ewp@bibteil{literatur}{Literatur}%
    \ewp@bibteil{internetquellen}{Internetquellen}}
}{%
  \ClassWarningNoLine{ewp}{bibtopic fehlt}
  \newcommand\ewp@bibinhalt{%
    \bibliographystyle{library/vorlagen/bhtThesis/tryout/myapalike}%
    \bibliography{library/literatur,library/internetquellen}}
  \AtBeginDocument{%
    \ifewp@thesis
    \pretocmd{\thebibliography}{\let\chapter\@gobbletwo}{}{}%
    \else
    \pretocmd{\thebibliography}{\let\section\@gobbletwo}{}{}%
    \fi}
}
\newcommand\printbib{%
  \ifewp@thesis
  \cleardoublepage\phantomsection
  \addcontentsline{toc}{chapter}{\bibname}%
  \chapter*{\bibname}\markboth{\bibname}{\bibname}%
  \else
  \section*{\refname}%
  \addcontentsline{toc}{section}{\refname}%
  \fi
  \ewp@bibinhalt
}
\ifewp@thesis
\addto\captionsngermanb{\renewcommand\bibname{Literaturverzeichnis}}
\else
\addto\captionsngerman{\renewcommand\refname{Literaturverzeichnis}}
\fi

% --- formatiertes export datum einbauen -----------------------------------------------------
\providecommand\EWPDate{\the\year-\two@digits{\the\month}-\two@digits{\the\day}}
\providecommand\EWPPart{\jobname}

\def\ewp@monat#1{\ifcase\numexpr#1\relax\or Januar\or Februar\or März\or
  April\or Mai\or Juni\or Juli\or August\or September\or Oktober\or
  November\or Dezember\fi}
\def\ewp@datum#1-#2-#3\@nil{\number#3.~\ewp@monat{#2}~#1}
\newcommand\ewpdatum{\expandafter\ewp@datum\EWPDate\@nil}
\date{\ewpdatum}

% --- metadaten -----------------------------------------------------
\newcommand\ewp@field[1]{%
  \expandafter\def\csname ewp@#1\endcsname{}%
  \expandafter\newcommand\csname
  #1\endcsname[1]{%
    \expandafter\def\csname ewp@#1\endcsname{##1}}}
\ifewp@thesis
\def\ewp@titel{\thetitel}
\def\ewp@autor{\theautor}
\newcommand\matrikel[1]{\edvnr{#1}}
\newcommand\grad[1]{\renewcommand\theabschluss{#1}}
\datum{\ewpdatum}
\else
\ewp@field{titel}
\ewp@field{untertitel}
\ewp@field{autor}
\ewp@field{matrikel}
\ewp@field{fachbereich}
\ewp@field{studiengang}
\ewp@field{grad}
\fi
\ewp@field{email}
\ewp@field{hochschule}
\ewp@field{modul}
\ewp@field{semester}
\ewp@field{erstpruefer}
\ewp@field{zweitpruefer}
\ewp@field{ort}
\ewp@field{logo}
\ewp@field{zeitraum}

\ifewp@thesis
\def\ewp@doktyp{Bachelorarbeit}
\else\ifewp@wsm
\def\ewp@doktyp{Wasserstandsmeldung~\EWPPart}
\else
\def\ewp@doktyp{Exposé}
\fi\fi

\newcommand\ewp@row[2]{\ifdefempty{#2}{}{#1 & #2 \\}}

\ifewp@thesis
% --- thesis spezifische Sachen -----------------------------------------------------
\AtBeginDocument{%
  \ifdefempty{\ewp@erstpruefer}{\ifdefempty{\ewp@zweitpruefer}{}{\@firstofone}}{\@firstofone}%
  {\betreuerFeld{%
      \begin{tabular}{@{}ll@{}}
      \multicolumn{2}{@{}l}{\textbf{Gutachter}}\\
      \ewp@row{Erstprüfer/in:}{\ewp@erstpruefer}
      \ewp@row{Zweitprüfer/in:}{\ewp@zweitpruefer}
      \end{tabular}}}}

\newcommand\erklaerung{%
  \chapter*{Eidesstattliche Erklärung}
  Hiermit versichere ich, dass ich die vorliegende Arbeit selbstständig
  verfasst und keine anderen als die angegebenen Quellen und Hilfsmittel
  benutzt habe. Alle Stellen, die wörtlich oder sinngemäß aus
  Veröffentlichungen entnommen sind, habe ich als solche kenntlich gemacht.
  Die Arbeit wurde bisher in gleicher oder ähnlicher Form keiner anderen
  Prüfungsbehörde vorgelegt.

  \vspace{2cm}
  \begin{tabular}{@{}p{6cm}p{1cm}p{6cm}@{}}
    \ifdefempty{\ewp@ort}{}{\ewp@ort, }\ewpdatum &  &            \\[-0.3em]
    \hrule                                       &  & \hrule     \\
    Ort, Datum                                   &  & \ewp@autor
  \end{tabular}}
\else
% --- expose spezifische änderungen -----------------------------------------------------
\setkomafont{disposition}{\normalcolor\bfseries}

\RequirePackage[automark]{scrlayer-scrpage}
\RequirePackage{lastpage}
\clearpairofpagestyles
\setkomafont{pageheadfoot}{\normalfont}
\ihead{\small\ewp@autor}
\ohead{\small\ewp@doktyp}
\cfoot*{\small Seite~\thepage~von~\pageref*{LastPage}}

\renewcommand\maketitle{\ifewp@wsm\ewp@kopf\else\ewp@titelseite\fi}

% titelseite
\newcommand\ewp@titelseite{%
  \begin{titlepage}
    \centering
    \ifdefempty{\ewp@logo}{}{\includegraphics[height=2cm]{\ewp@logo}\par\vspace{1cm}}
    {\Large\bfseries\ewp@hochschule\par}\vspace{0.25cm}
    {\large Fachbereich~\ewp@fachbereich\par}
    {\large\ewp@studiengang\par}
    \vspace{2.5cm}
    {\Large\ewp@doktyp\par}\vspace{0.5cm}
    \rule{\linewidth}{0.6pt}\par\vspace{0.5cm}
    {\LARGE\bfseries\ewp@titel\par}
    \ifdefempty{\ewp@untertitel}{}{\vspace{0.3cm}{\large\ewp@untertitel\par}}
    \vspace{0.5cm}\rule{\linewidth}{0.6pt}\par
    \vfill
    \begin{tabular}{@{}ll@{}}
      Vorgelegt von:                                                                                                                                                                                                                        & \ewp@autor \\
      \ewp@row{Matrikelnummer:}{\ewp@matrikel} \ewp@row{E-Mail:}{\ewp@email} \ewp@row{Modul:}{\ewp@modul} \ewp@row{Erstprüfer/in:}{\ewp@erstpruefer} \ewp@row{Zweitprüfer/in:}{\ewp@zweitpruefer} \ewp@row{Semester:}{\ewp@semester} Datum: & \ewpdatum  \\
    \end{tabular}
  \end{titlepage}}

% kopf zeile
\newcommand\ewp@kopf{%
    \begingroup
      \thispagestyle{scrheadings}
      {\large\ewp@doktyp\par}\vspace{0.2cm}
      {\Large\bfseries\ewp@titel\par}\vspace{0.4cm}
      \begin{tabular}{@{}ll@{}}
        Autor: & \ewp@autor\ifdefempty{\ewp@matrikel}{}{ (Matr.-Nr.~\ewp@matrikel)} \\
        \ewp@row{Erstprüfer/in:}{\ewp@erstpruefer}
        \ewp@row{Berichtszeitraum:}{\ewp@zeitraum}
        Datum: & \ewpdatum \\
      \end{tabular}\par
      \vspace{0.2cm}\rule{\linewidth}{0.4pt}\par
    \endgroup}
\fi

% --- verlinkungen -----------------------------------------------------
\RequirePackage{hyperref}
\hypersetup{
  colorlinks=true,
  linkcolor=black,
  citecolor=black,
  urlcolor=blue!60!black
}
\AtBeginDocument{\hypersetup{pdftitle={\ewp@titel},pdfauthor={\ewp@autor}}}

% --- Metadaten laden -----------------------------------------------------

\InputIfFileExists{src/metadata.tex}{}{\ClassWarning{ewp}{src/metadata.tex nicht
    gefunden}}