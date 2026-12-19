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
| test_literales.txt | 10 | 0 |
| test_identificadores.txt | 7 | 2 |
| test_errores.txt | 3 | 8 |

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
