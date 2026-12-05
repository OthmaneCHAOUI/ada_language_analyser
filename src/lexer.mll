{
open Parser

exception Lexical_error of string

(* Mots-cles et identifiants *)
let mot_cle s =
  match String.lowercase_ascii s with
  | "procedure" -> Procedure
  | "function" -> Function
  | "is" -> Is
  | "begin" -> Begin
  | "end" -> End
  | "return" -> Return
  | "constant" -> Constant
  | "type" -> Type
  | "subtype" -> Subtype
  | "range" -> Range
  | "renames" -> Renames
  | "in" -> In
  | "out" -> Out
  | "loop" -> Loop
  | "while" -> While
  | "for" -> For
  | "reverse" -> Reverse
  | "exit" -> Exit
  | "if" -> If
  | "then" -> Then
  | "elsif" -> Elsif
  | "else" -> Else
  | "case" -> Case
  | "when" -> When
  | "others" -> Others
  | "null" -> Null
  | "goto" -> Goto
  | "abs" -> Abs
  | "not" -> Not
  | "mod" -> Mod
  | "rem" -> Rem
  | "and" -> And
  | "or" -> Or
  | "xor" -> Xor
  | s -> Id(s)

(* Suppression des underscores *)
let sans_underscore s =
  String.concat "" (String.split_on_char '_' s)

(* Conversion des constantes decimales *)
let decimal s =
  let s = sans_underscore s in
  if String.contains s '.' ||
     String.contains s 'e' ||
     String.contains s 'E'
  then FloatCte(float_of_string s)
  else Cte(int_of_string s)

(* Valeur d'un chiffre *)
let valeur c =
  match Char.lowercase_ascii c with
  | '0' .. '9' as c ->
      Char.code c - Char.code '0'
  | 'a' .. 'f' as c ->
      Char.code c - Char.code 'a' + 10
  | _ -> raise (Lexical_error "Chiffre invalide")

(* Conversion des constantes avec base *)
let constante_base s =
  let s = sans_underscore s in
  match String.split_on_char '#' s with
  | [b; n; e] ->
      let b = int_of_string b in

      if b < 2 || b > 16 then
        raise (Lexical_error "Base invalide");

      let e =
        if e = "" then 0
        else
          int_of_string
            (String.sub e 1 (String.length e - 1))
      in

      let chiffre c =
        let v = valeur c in
        if v >= b then
          raise (Lexical_error "Chiffre hors base");
        v
      in

      if String.contains n '.' || e < 0 then
        (
          let res = ref 0.0 in
          let p = ref 1.0 in
          let virgule = ref false in
          let bf = float_of_int b in

          String.iter
            (fun c ->
              if c = '.' then virgule := true
              else
                let v = float_of_int (chiffre c) in
                if !virgule then
                  (
                    p := !p /. bf;
                    res := !res +. v *. !p
                  )
                else
                  res := !res *. bf +. v)
            n;

          FloatCte(!res *. bf ** float_of_int e)
        )
      else
        (
          let res = ref 0 in

          String.iter
            (fun c ->
              let v = chiffre c in
              if !res > (max_int - v) / b then
                raise (Lexical_error "Entier trop grand");
              res := !res * b + v)
            n;

          let rec puissance x e =
            if e = 0 || x = 0 then x
            else
              if x > max_int / b then
                raise (Lexical_error "Entier trop grand")
              else puissance (x * b) (e - 1)
          in

          Cte(puissance !res e)
        )

  | _ -> raise (Lexical_error "Constante invalide")

(* Suppression des guillemets exterieurs
   et traitement des guillemets doubles *)
let chaine s =
  let n = String.length s in
  let rec aux i =
    if i >= n - 1 then ""
    else if s.[i] = '"' &&
            i + 1 < n - 1 &&
            s.[i + 1] = '"'
    then "\"" ^ aux (i + 2)
    else String.make 1 s.[i] ^ aux (i + 1)
  in
  aux 1
}

let alpha = ['a'-'z' 'A'-'Z']
let digit = ['0'-'9']
let alphanum = alpha | digit

let ident = alpha ('_'? alphanum)*

let digits = digit ('_'? digit)*
let exposant = ['e' 'E'] ['+' '-']? digits

let nombre = digits ('.' digits)? exposant?

let hexa = ['0'-'9' 'a'-'f' 'A'-'F']
let hexas = hexa ('_'? hexa)*

let nombre_base =
  digits '#' hexas ('.' hexas)? '#' exposant?

let str = '"' ([^ '"' '\n' '\r'] | "\"\"")* '"'

rule decoupe = parse

  (* Espaces, retours a la ligne et commentaires *)
  | [' ' '\t' '\r']+ { decoupe lexbuf }
  | '\n' { Lexing.new_line lexbuf; decoupe lexbuf }
  | "--" [^ '\n']* { decoupe lexbuf }

  (* Operateurs *)
  | '+' { Plus }
  | '-' { Minus }
  | '*' { Star }
  | '/' { Div }
  | "**" { Power }
  | '=' { Equal }
  | "/=" { NotEqual }
  | '<' { Less }
  | '>' { Greater }
  | "<=" { LessEqual }
  | ">=" { GreaterEqual }
  | ":=" { Assign }

  (* Separateurs *)
  | '(' { LPar }
  | ')' { RPar }
  | ';' { Semi }
  | ':' { Colon }
  | ',' { Comma }
  | '.' { Dot }
  | ".." { DotDot }
  | "<<" { LLabel }
  | ">>" { RLabel }
  | "=>" { Arrow }
  | '|' { Bar }

  (* Constantes *)
  | nombre_base as s { constante_base s }
  | nombre as s { decimal s }
  | str as s { StringCte(chaine s) }

  (* Identifiants et mots-cles *)
  | ident as s { mot_cle s }

  (* Identifiants incorrects *)
  | (alpha | '_') (alphanum | '_')* as s
      { raise (Lexical_error
          ("Identifiant invalide : " ^ s)) }

  | eof { EOF }

  | _ as c
      { raise (Lexical_error
          ("Caractere inattendu : " ^ String.make 1 c)) }