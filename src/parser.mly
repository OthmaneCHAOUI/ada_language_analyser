%{
open Ast
%}

%token Begin End Procedure Function Is Return
%token If Then Elsif Else
%token Constant Type Subtype Range Renames
%token In Out
%token Loop While For Reverse Exit
%token Case When Others Null Goto
%token Abs Not Mod Rem And Or Xor

%token Plus Minus Star Div Power
%token Equal NotEqual
%token Less Greater LessEqual GreaterEqual
%token Assign

%token LPar RPar Semi Colon Comma
%token Dot DotDot LLabel RLabel Arrow Bar

%token<int> Cte
%token<float> FloatCte
%token<string> StringCte
%token<string> Id

%token EOF

/* Priorites des operateurs */
%nonassoc And Or Xor
%nonassoc Equal NotEqual Less Greater LessEqual GreaterEqual
%left Plus Minus
%left Star Div Mod Rem
%nonassoc Power Not Abs

%start s
%type<Ast.file> s

%%