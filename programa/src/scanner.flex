// Entrada: Reader con la fuente. Salida: Symbol por lexema y lista de errores.
// Las posiciones empiezan en 1. Tras un error se descarta el resto de la linea.

import java_cup.runtime.Symbol;
import java.util.ArrayList;

%%

%class Lexer
%unicode
%cup
%line
%column

// Estados exclusivos para recuperacion y comentario multilinea
%xstate PANICO, COMENTARIO

%{
  private int lineaInicio, columnaInicio;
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

// Formas finales de clase para JFlex. El signo es un operador aparte.
ID         = [a-zA-Z_] [a-zA-Z0-9_]*
ENTERO     = 0 | [1-9][0-9]*
FLOTANTE   = 0\.0 | {ENTERO} \. [0-9]* [1-9]

ESCAPE     = \\ [ntr0\\\'\"]
CHAR       = \' ( [^\'\\\n\r] | {ESCAPE} ) \'
STRING     = \" ( [^\"\\\n\r] | {ESCAPE} )* \"

// macros para los errores
STRING_ABIERTO = \" ( [^\"\\\n\r] | \\ [^\n\r] )*
CHAR_VACIO     = \' \'
CHAR_LARGO     = \' [^\'\\\n\r] [^\'\n\r]+ \'
// Si hay empate, ganan ENTERO y FLOTANTE por aparecer antes en las reglas.
// Un numero incorrecto mas largo se reporta completo, sin dividirlo.
NUM_MAL        = [0-9]+ ( \. [0-9]* )* | \. [0-9]+
ID_MAL         = [0-9]+ {ID}

FIN_LINEA      = \r\n | [\r\n\u000B\u000C\u0085\u2028\u2029]
TEXTO_LINEA    = [^\r\n\u000B\u000C\u0085\u2028\u2029]

%%

// OJO: el orden importa. Gana el match mas largo y si empatan la de mas arriba.

// modo panico (Andres): botar lo que queda de la linea y volver a normal
<PANICO> {
  {TEXTO_LINEA}+    { /* nada */ }
  {FIN_LINEA}   { yybegin(YYINITIAL); }
}

// espacios
[ \t]+ | {FIN_LINEA}    { /* nada */ }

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

// Los comentarios no producen tokens. El primer ! cierra el bloque.
// Si llega EOF antes del cierre, se informa la posicion de apertura.
"|" {TEXTO_LINEA}*  { /* comentario de linea */ }
"¡" {
  lineaInicio = yyline + 1;
  columnaInicio = yycolumn + 1;
  yybegin(COMENTARIO);
}
<COMENTARIO> {
  [^!]+  { /* incluso saltos de linea */ }
  "!="   { /* un != dentro del comentario no lo cierra */ }
  "!"    { yybegin(YYINITIAL); }
  <<EOF>> {
    errores.add("Error lexico (Comentario multilinea sin cerrar) en linea "
        + lineaInicio + ", columna " + columnaInicio + ": ¡");
    yybegin(YYINITIAL);
    return new Symbol(sym.EOF);
  }
}

// Signos literales del anexo. El espaciado separa operadores consecutivos.
","   { return token(sym.COMA); }
"//"  { return token(sym.DIV_ENTERA); }
"++"  { return token(sym.INCREMENTO); }
"--"  { return token(sym.DECREMENTO); }
"Ͱ"   { return token(sym.ASIGNA); }
"є"   { return token(sym.PAR_IZQ); }
"э"   { return token(sym.PAR_DER); }
"ʃ"   { return token(sym.CORCH_IZQ); }
"ʅ"   { return token(sym.CORCH_DER); }
"¿"   { return token(sym.INTERROGA_IZQ); }
"?"   { return token(sym.INTERROGA_DER); }
"»"   { return token(sym.DOBLE_ANGULO); }
"λ"   { return token(sym.LAMBDA); }
"θ"   { return token(sym.THETA); }
"Σ"   { return token(sym.SIGMA); }
"+"   { return token(sym.SUMA); }
"-"   { return token(sym.RESTA); }
"*"   { return token(sym.MULT); }
"/"   { return token(sym.DIV); }
"<"   { return token(sym.MENOR); }
">"   { return token(sym.MAYOR); }
"<="   { return token(sym.MENOR_IGUAL); }
">="   { return token(sym.MAYOR_IGUAL); }
"!="   { return token(sym.DISTINTO); }
"=="   { return token(sym.IGUAL); }

// cualquier otra cosa es error (Andres), esta siempre de ultima
[^]         { error("Caracter ilegal"); }
