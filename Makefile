BINDIR = bin
SRCDIR = src
EXEC = $(BINDIR)/exec

OCAMLC = ocamlc
OCAMLLEX = ocamllex
OCAMLYACC = ocamlyacc

.PHONY: all clean build run test types

all: build run

clean:
	rm -f $(EXEC) $(SRCDIR)/*.cmo $(SRCDIR)/*.cmi $(SRCDIR)/lexer.ml $(SRCDIR)/parser.ml $(SRCDIR)/parser.mli
	@echo "Clean complete."

types: $(SRCDIR)/parser.ml $(SRCDIR)/lexer.ml
	@echo "Types:"
	$(OCAMLC) -i $(SRCDIR)/ast.ml
	$(OCAMLC) -i $(SRCDIR)/parser.ml
	$(OCAMLC) -i $(SRCDIR)/lexer.ml
	$(OCAMLC) -i $(SRCDIR)/main.ml

build: $(EXEC)
	@echo "Build complete."

run: build
	$(EXEC)
	@echo "Run complete."

test: build
	@set -e; \
	for file in test/OK/*.ada test/OK/*.ADA; do \
		[ -f "$$file" ] || continue; \
		$(EXEC) < "$$file"; \
	done
	@set -e; \
	for file in test/KO/*.ada test/KO/*.ADA; do \
		[ -f "$$file" ] || continue; \
		if $(EXEC) < "$$file"; then \
			echo "Unexpected success: $$file" >&2; \
			exit 1; \
		fi; \
	done
	@echo "Test complete."

$(BINDIR):
	mkdir -p $@

$(SRCDIR)/ast.cmo: $(SRCDIR)/ast.ml
	$(OCAMLC) -c $<

$(SRCDIR)/parser.ml: $(SRCDIR)/parser.mly
	$(OCAMLYACC) -b $(SRCDIR)/parser $<
	rm -f $(SRCDIR)/parser.mli

$(SRCDIR)/parser.cmo: $(SRCDIR)/parser.ml $(SRCDIR)/ast.cmo
	$(OCAMLC) -c $<

$(SRCDIR)/lexer.ml: $(SRCDIR)/lexer.mll
	$(OCAMLLEX) -o $@ $<

$(SRCDIR)/lexer.cmo: $(SRCDIR)/lexer.ml $(SRCDIR)/parser.cmo
	$(OCAMLC) -c $<

$(SRCDIR)/main.cmo: $(SRCDIR)/main.ml $(SRCDIR)/ast.cmo $(SRCDIR)/parser.cmo $(SRCDIR)/lexer.cmo
	$(OCAMLC) -c $<

$(EXEC): $(BINDIR) $(SRCDIR)/ast.cmo $(SRCDIR)/parser.cmo $(SRCDIR)/lexer.cmo $(SRCDIR)/main.cmo
	$(OCAMLC) -o $@ $(SRCDIR)/ast.cmo $(SRCDIR)/parser.cmo $(SRCDIR)/lexer.cmo $(SRCDIR)/main.cmo
