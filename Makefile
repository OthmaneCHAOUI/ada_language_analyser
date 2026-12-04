all:

%.cmi: %.mli
	ocamlc -c $<

%.cmo: %.ml
	ocamlc -c $<

lexer.ml: lexer.mll
	ocamllex $<

test_decoupe: lexer.cmo
	ocamlc -o $@ $^

parser.ml: parser.mly
	ocamlyacc $<

parser.cmo: ast.cmi parser.cmi
	ocamlc -c $<

parser.cmi: parser.mli ast.cmo
	ocamlc -c $<

test_parser: ast.cmo parser.cmo lexer.cmo
	ocamlc -o $@ $^

clean:
	-rm lexer.ml parser.ml parser.mli *.cmo *.cmi

ast.cmo: ast.cmi
