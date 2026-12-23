ASCIIDOCTOR     ?= asciidoctor
ASCIIDOCTOR_PDF ?= asciidoctor-pdf

BUILD_DIR       := build
HTML_DIR        := $(BUILD_DIR)/html
PDF_DIR         := $(BUILD_DIR)/pdf
SITE_DIR        := $(BUILD_DIR)/site

TP_FILES        := $(sort $(wildcard tp/*.adoc))
STUDENT_DOCS    := evaluation/grille-evaluation.adoc $(TP_FILES)
ADOC_FILES      := index.adoc README.adoc $(STUDENT_DOCS)
HTML_FILES      := $(patsubst %.adoc,$(HTML_DIR)/%.html,$(ADOC_FILES))
PDF_FILES       := $(patsubst %.adoc,$(PDF_DIR)/%.pdf,$(ADOC_FILES))
STYLE_DEPS      := styles/iut-blagnac-doc.css styles/docinfo-footer.html styles/iut-blagnac-pdf-theme.yml assets/logo-iut-blagnac.png assets/logo-iut-ut2j-2025.png

COMMON_OPTS     := -a lang=fr -a source-highlighter=rouge -a imagesdir=$(CURDIR)/assets
HTML_OPTS       := $(COMMON_OPTS) -a stylesdir=$(CURDIR)/styles -a stylesheet=iut-blagnac-doc.css -a docinfo=shared-footer -a docinfodir=$(CURDIR)/styles -a data-uri
PDF_OPTS        := $(COMMON_OPTS) -a pdf-theme=$(CURDIR)/styles/iut-blagnac-pdf-theme.yml

.PHONY: all html pdf site clean help

all: html pdf

html: $(HTML_FILES)

pdf: $(PDF_FILES)

site: $(HTML_DIR)/index.html $(patsubst %.adoc,$(HTML_DIR)/%.html,$(STUDENT_DOCS)) $(patsubst %.adoc,$(PDF_DIR)/%.pdf,$(STUDENT_DOCS))
	@rm -rf $(SITE_DIR)
	@mkdir -p $(SITE_DIR)/tp $(SITE_DIR)/evaluation $(SITE_DIR)/pdf
	@cp $(HTML_DIR)/index.html $(SITE_DIR)/index.html
	@cp $(HTML_DIR)/tp/*.html $(SITE_DIR)/tp/
	@cp $(HTML_DIR)/evaluation/grille-evaluation.html $(SITE_DIR)/evaluation/
	@cp $(PDF_DIR)/tp/*.pdf $(SITE_DIR)/pdf/
	@cp $(PDF_DIR)/evaluation/grille-evaluation.pdf $(SITE_DIR)/pdf/
	@touch $(SITE_DIR)/.nojekyll
	@echo "Site GitHub Pages prêt dans $(SITE_DIR)/"

$(HTML_DIR)/%.html: %.adoc $(STYLE_DEPS)
	@mkdir -p $(dir $@)
	$(ASCIIDOCTOR) $(HTML_OPTS) -o $@ $<

$(PDF_DIR)/%.pdf: %.adoc $(STYLE_DEPS)
	@mkdir -p $(dir $@)
	$(ASCIIDOCTOR_PDF) $(PDF_OPTS) -o $@ $<

clean:
	rm -rf $(BUILD_DIR)

help:
	@echo "Cibles disponibles :"
	@echo "  make all    - Compile tous les supports AsciiDoc en HTML et PDF (charte IUT de Blagnac)"
	@echo "  make html   - Compile uniquement les fichiers HTML autonomes (dans build/html/)"
	@echo "  make pdf    - Compile uniquement les fichiers PDF (dans build/pdf/)"
	@echo "  make site   - Prépare le site étudiant GitHub Pages (dans build/site/, sans corrigés)"
	@echo "  make clean  - Supprime le dossier build/"
