export PATH := /Library/TeX/texbin:$(PATH)
SHELL := /bin/bash

# =============================================================================
# config
# =============================================================================

PREFIX := BA_Meier
EXPORT := export
BUILD  := build
DATE ?= $(shell date +%F)

# WSM
WSM_DIR  := src/wasserstand
WSM_LAST := $(basename $(notdir $(lastword $(sort $(wildcard $(WSM_DIR)/*.tex)))))
N        ?= $(WSM_LAST)
WSM_NEXT := KW$(shell date +%V)

# mermaid
DIAGRAMS := $(patsubst %.mmd,%.pdf,$(wildcard assets/mermaid/*.mmd))

export TEXINPUTS := ./library//:
PDFLATEX := pdflatex -interaction=nonstopmode -halt-on-error -file-line-error \
            -output-directory=$(BUILD)

define tex
	@$(PDFLATEX) -jobname=$(1) '$(2)' > /dev/null \
		|| { grep -A3 -E '^(.*:[0-9]+:|!)' "$(BUILD)/$(1).log" | head -20; exit 1; }
endef

# 3 läufe: Inhaltsverzeichnis, Literatur und "Seite x von y".
define render
	@mkdir -p $(BUILD) $(EXPORT)
	@echo "render $(1) ($(DATE)) ..."
	$(call tex,$(2),\def\EWPDate{$(DATE)}$(3)\input{$(1)})
	@for aux in "$(BUILD)/$(2)".aux "$(BUILD)/$(2)"[0-9]*.aux; do \
		[ -f "$$aux" ] && grep -q '\\bibdata' "$$aux" || continue; \
		bibtex "$${aux%.aux}" > /dev/null || echo "WARNUNG: bibtex fehler, siehe $${aux%.aux}.blg"; \
	done
	$(call tex,$(2),\def\EWPDate{$(DATE)}$(3)\input{$(1)})
	$(call tex,$(2),\def\EWPDate{$(DATE)}$(3)\input{$(1)})
	@cp "$(BUILD)/$(2).pdf" "$(EXPORT)/$(PREFIX)_$(2)_$(DATE).pdf"
	@echo "output: $(EXPORT)/$(PREFIX)_$(2)_$(DATE).pdf"
endef

.PHONY: help expose wsm wsm-new thesis diagrams all file clean

help:
	@echo "Verwendung:"
	@echo "  make expose          Exposé"
	@echo "  make wsm             neueste wsm"
	@echo "  make wsm N=KW45      bestimmte wsm (für darunter benötigt)"
	@echo "  make wsm-new         neue wsm für die aktuelle KW anlegen"
	@echo "  make thesis          thesis"
	@echo "  make diagrams        mermaid"
	@echo "  make all             alles bauen"
	@echo "  make file FILE=...   vscode task"
	@echo "  make clean           build/ löschen (export/ bleibt)"
	@echo ""


# high level commands:

expose:
	$(call render,src/expose.tex,Expose)

wsm:
	@test -f "$(WSM_DIR)/$(N).tex" || { echo "FEHLER: $(WSM_DIR)/$(N).tex existiert nicht (make wsm-new?)"; exit 1; }
	$(call render,$(WSM_DIR)/$(N).tex,Wasserstandsmeldung-$(N),\def\EWPPart{$(N)})

wsm-new:
	@test ! -e "$(WSM_DIR)/$(WSM_NEXT).tex" || { echo "FEHLER: $(WSM_DIR)/$(WSM_NEXT).tex existiert bereits"; exit 1; }
	@cp library/vorlagen/wasserstand.tex "$(WSM_DIR)/$(WSM_NEXT).tex"
	@echo "erstellt: $(WSM_DIR)/$(WSM_NEXT).tex"

thesis: diagrams
	$(call render,src/thesis.tex,Bachelorarbeit)

diagrams: $(DIAGRAMS)

assets/mermaid/%.pdf: assets/mermaid/%.mmd
	@echo "render $< ..."
	@mmdc -q -i $< -o $@

all: expose wsm thesis

file:
	@case "$(FILE)" in \
		src/expose.tex)                $(MAKE) --no-print-directory expose ;; \
		src/thesis.tex|src/thesis/*)   $(MAKE) --no-print-directory thesis ;; \
		$(WSM_DIR)/*.tex)                $(MAKE) --no-print-directory wsm N=$$(basename "$(FILE)" .tex) ;; \
		*) echo "FEHLER: '$(FILE)' gehört zu keiner Art"; exit 1 ;; \
	esac

clean:
	rm -rf $(BUILD)
