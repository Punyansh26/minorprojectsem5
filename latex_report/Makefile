.PHONY: all clean

all: main.pdf

main.pdf: main.tex references.bib
	xelatex -interaction=nonstopmode main.tex
	bibtex main
	xelatex -interaction=nonstopmode main.tex
	xelatex -interaction=nonstopmode main.tex

clean:
	rm -f main.aux main.bbl main.blg main.log main.out main.toc main.lof main.lot
