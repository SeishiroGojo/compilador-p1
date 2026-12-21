# Manual de usuario y resultados de Andrés

## Compilar y ejecutar

Descomprima el ZIP. Necesita un JDK con java y javac en PATH. Las bibliotecas vienen en programa/lib.
Desde la carpeta que contiene info.txt, abra PowerShell y ejecute

    cd programa
    .\compilar.cmd
    java -cp "out;lib/*" Main pruebas/navidad.txt
    Get-Content -Encoding UTF8 tokens.txt
    java -cp "out;lib/*" Main pruebas/errores_andres.txt
    Get-Content -Encoding UTF8 errores.txt
    .\probar.cmd

Si Windows no reconoce java o javac, agregue la carpeta bin del JDK al PATH de la sesión.
Para analizar otro archivo, sustituya el último argumento por su ruta entre comillas. Guárdelo en UTF-8.
Cada ejecución reemplaza tokens.txt y errores.txt en la carpeta actual. Guarde copias si necesita comparar resultados.
El primer archivo separa tipo, lexema, línea y columna con tabulaciones. Una tabulación interna se representa como \t.
Las posiciones empiezan en 1. Un reporte de errores vacío indica que el scanner reconoció la entrada completa.
El proyecto solo analiza léxico. El programa navidad ilustra una posible sintaxis, pendiente de confirmar.

## Resultados con JDK 21

| Archivo | Tokens | Errores |
|---|---:|---:|
| navidad.txt | 36 | 0 |
| operadores.txt | 27 | 0 |
| errores_andres.txt | 7 | 3 |
| test1.txt | 6 | 0 |
| test_reservadas.txt | 26 | 0 |
| test_literales.txt | 9 | 1 |
| test_identificadores.txt | 8 | 1 |
| test_errores.txt | 3 | 8 |
| clase.txt | 29 | 5 |

En navidad se ignoran ambos comentarios. Los signos ¡ y ! dentro de la cadena permanecen en el literal.
En errores_andres se conserva show antes de @ (1, 6). PANICO descarta ignorar 99 y vuelve al estado inicial en la línea 2.
El # (3, 16) aparece después de un comentario cerrado. La línea 4 confirma que el análisis se recupera otra vez.
Al llegar al fin del archivo dentro de COMENTARIO se informa la apertura (5, 3) una sola vez. La línea 6 pertenece al comentario.
En test_errores, los ocho errores no impiden reconocer x, 3.14 e y al final.

## Guion de demostración y defensa

1. Ejecute compilar.cmd. CUP genera sym y Parser. La gramática mínima deja terminales sin usar porque solo necesitamos sus códigos. Symbol lo aporta el runtime. JFlex genera Lexer desde scanner.flex y javac compila las clases.
2. Muestre operadores.txt. JFlex toma la coincidencia más larga, por eso >= produce un solo token. En empate gana la primera regla, por eso show es reservada y show2 es ID.
3. Ejecute errores_andres y abra ambos reportes. Señale la recuperación en loc y la posición guardada al abrir ¡. El comentario termina en el primer ! y no admite anidamiento.
4. Cierre con navidad y compruebe el reporte vacío. Para cambiar reglas edite scanner.flex y minimo.cup y vuelva a compilar.

## Borrador para el profesor

Profesor, ¿podría compartir en texto el símbolo de cierre de ∫ y confirmar los tipos, booleanos y operadores admitidos?
Usamos provisionalmente ʅ (U+0285), int, float, bool, char, string, true y false.
Para aritmética usamos + - * / pot mod, y para comparación < > <= >= == != = ≤ ≥ ≠.
¿Podría confirmar la sintaxis de navidad y los campos obligatorios de info.txt y del ZIP?

## Revisión de expresiones regulares

Se usaron los apuntes de clase (variantes finales para JFlex) y el [manual oficial de JFlex](https://jflex.de/manual.html), en particular las secciones sobre macros, expresiones regulares, estados léxicos y selección de coincidencias.

| Macro | Expresión en scanner.flex | Consecuencia |
|---|---|---|
| ID | `[a-zA-Z_] [a-zA-Z0-9_]*` | Se aceptan _ y _a. Se rechaza 9_abc. |
| ENTERO | `0 \| [1-9][0-9]*` | El único entero que comienza con cero es 0. |
| FLOTANTE | `0\.0 \| {ENTERO} \. [0-9]* [1-9]` | Se acepta 0.0 como excepción. Los demás decimales terminan en 1 a 9. |

El punto se escapa en ambas alternativas para exigir un punto literal. En x=var-4566 el signo es RESTA.
La regla de diagnóstico NUM_MAL cubre también entradas válidas. Si empata en longitud, gana la regla válida anterior.
En 007 la regla de diagnóstico consume los tres dígitos y evita emitir tres enteros.
Por eso test_literales contiene un error previsto y test_identificadores solo falla en 9abc.

Los operadores se escriben entre comillas. Se conserva MENOR para < y MAYOR para > ante la aparente inversión en un ejemplo.
Los estados exclusivos aíslan el comentario y la recuperación. Ambos usan los mismos límites de línea que el comentario de línea.
Las acciones Java conservan token(sym.ID) para adjuntar el lexema y la posición a cada símbolo de CUP.

La prueba clase.txt compara las dos salidas completas con clase.tokens y clase.errores. Los cinco errores previstos son 12.45454560000, 007, 00.1, 2.0 y 9_abc. El signo de la línea 5 ocupa la primera columna.
El ejemplo de clase con +=, /*hola*/, -- y ; se interpreta como ilustración de coincidencia más larga. Esos elementos no se añadieron al vocabulario del proyecto.
Los apuntes no especifican la lista completa de signos Unicode ni las reglas de cadenas y caracteres. Se conservan las existentes.
