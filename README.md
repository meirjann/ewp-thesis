# EWP: Bachelorarbeit

latex-Projekt für Exposé, Wasserstandsmeldungen und Bachelorarbeit. braucht pdflatex und bibtex

## Struktur

```
src/
  metadata.tex          
  expose.tex            Exposé
  wasserstand/NN.tex    Wasserstandsmeldungen
  thesis.tex            Struktur der thesis
  thesis/               Inhalt der thesis
assets/                 Bilder (root von \includegraphics{name})
library/
  ewp.cls               gemeinsame Klasse (Titelseite, Toc,...)
  literatur.bib         Literatur (Paper, Bücher, Standards, Vorschriften, Gesetze, Rechtsquellen)
  internetquellen.bib   Internetquellen (websites, Blogs, Online-Artikel)
  vorlagen/             Wasserstandsmeldungen
build/                  
export/
```

## Installation

```sh
brew install --cask basictex
```

Optional für deutsche Zitatur (oder zitate idk) per `\enquote{}`: `sudo tlmgr install csquotes`.

Zitieren: 

`\cite{key}` (für: [Autor Jahr])

- stil `myapalike` von bht vorlage
- `library/vorlagen/bhtThesis`. `\parencite`, `\textcite`, `\citep` sind Aliase für `\cite`
