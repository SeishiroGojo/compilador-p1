// scanner.flex - analizador lexico
// 3 secciones separadas por %%

import java_cup.runtime.Symbol;
import java.util.ArrayList;

%%

%class Lexer
%unicode
%cup
%line
%column

// estado para el modo panico
%xstate PANICO

%{
  // aqui se guardan los errores, el Main los escribe en un archivo
  public ArrayList<String> errores = new ArrayList<>();

  // crea el token (yyline y yycolumn empiezan en 0 por eso el +1)
  private Symbol token(int tipo) {
    return new Symbol(tipo, yyline + 1, yycolumn + 1, yytext());
  }

  // guarda el error y pasa a modo panico (se salta el resto de la linea)
  private void error(String msg) {
    errores.add("Error lexico (" + msg + ") en linea " + (yyline + 1)
                + ", columna " + (yycolumn + 1) + ": " + yytext());
    yybegin(PANICO);
  }
%}

// ---------- macros (Emerson) ----------

DIGITO     = [0-9]
LETRA      = [a-zA-Z]
ID         = {LETRA} ({LETRA} | {DIGITO} | "_")*

ENTERO     = {DIGITO}+
FLOTANTE   = {DIGITO}+ "." {DIGITO}+

ESCAPE     = \\ [ntr0\\\'\"]
CHAR       = \' ( [^\'\\\n\r] | {ESCAPE} ) \'
STRING     = \" ( [^\"\\\n\r] | {ESCAPE} )* \"

// macros para los errores
STRING_ABIERTO = \" ( [^\"\\\n\r] | \\ [^\n\r] )*
CHAR_VACIO     = \' \'
CHAR_LARGO     = \' [^\'\\\n\r] [^\'\n\r]+ \'
NUM_MAL        = {DIGITO}+ "." {DIGITO}+ ( "." {DIGITO}+ )+
               | {DIGITO}+ "."
               | "." {DIGITO}+
ID_MAL         = {DIGITO}+ {LETRA} ( {LETRA} | {DIGITO} | "_" )*

// ---------- macros (Andres) ----------
// TODO Andres: comentarios, simbolos unicode, operadores

%%

// OJO: el orden importa. Gana el match mas largo y si empatan la de mas arriba.

// modo panico (Andres): botar lo que queda de la linea y volver a normal
<PANICO> {
  [^\r\n]+    { /* nada */ }
  [\r\n]      { yybegin(YYINITIAL); }
}

// espacios
[ \t\r\n]+    { /* nada */ }

// palabras reservadas (Emerson), van antes del ID
"glob"      { return token(sym.PR_GLOB); }
"loc"       { return token(sym.PR_LOC); }
"gift"      { return token(sym.PR_GIFT); }
"navidad"   { return token(sym.PR_NAVIDAD); }
"coal"      { return token(sym.PR_COAL); }
"show"      { return token(sym.PR_SHOW); }
"get"       { return token(sym.PR_GET); }
"loop"      { return token(sym.PR_LOOP); }
"exit"      { return token(sym.PR_EXIT); }
"when"      { return token(sym.PR_WHEN); }
"end"       { return token(sym.PR_END); }
"if"        { return token(sym.PR_IF); }
"elif"      { return token(sym.PR_ELIF); }
"else"      { return token(sym.PR_ELSE); }
"switch"    { return token(sym.PR_SWITCH); }
"return"    { return token(sym.PR_RETURN); }
"break"     { return token(sym.PR_BREAK); }
"pot"       { return token(sym.PR_POT); }
"mod"       { return token(sym.PR_MOD); }

// case y default (switch)
"case"      { return token(sym.PR_CASE); }
"default"   { return token(sym.PR_DEFAULT); }

// TODO: preguntarle al profe los nombres de los tipos y booleanos
"int"       { return token(sym.PR_INT); }
"float"     { return token(sym.PR_FLOAT); }
"bool"      { return token(sym.PR_BOOL); }
"char"      { return token(sym.PR_CHAR); }
"string"    { return token(sym.PR_STRING); }
"true"      { return token(sym.LIT_BOOL); }
"false"     { return token(sym.LIT_BOOL); }

// literales (Emerson)
{FLOTANTE}  { return token(sym.LIT_FLOTANTE); }
{ENTERO}    { return token(sym.LIT_ENTERO); }
{CHAR}      { return token(sym.LIT_CHAR); }
{STRING}    { return token(sym.LIT_STRING); }

// identificadores
{ID}        { return token(sym.ID); }

// errores de literales (Emerson)
{STRING_ABIERTO} { error("String sin cerrar"); }
{CHAR_VACIO}     { error("Char vacio"); }
{CHAR_LARGO}     { error("Char con mas de un caracter"); }
{NUM_MAL}        { error("Numero mal formado"); }
{ID_MAL}         { error("Identificador no puede empezar con digito"); }

// TODO Andres: simbolos, operadores y comentarios van aqui, ANTES del punto de abajo

// cualquier otra cosa es error (Andres), esta siempre de ultima
.           { error("Caracter ilegal"); }
