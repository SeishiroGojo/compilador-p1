@echo off
setlocal
cd /d "%~dp0src" || exit /b 1
java -cp "../lib/*" java_cup.Main -nowarn -symbols sym -parser Parser minimo.cup || exit /b 1
java -jar ../lib/jflex-full-1.9.1.jar --encoding UTF-8 --nobak scanner.flex || exit /b 1
javac -encoding UTF-8 -cp "../lib/*" -d ../out Main.java Lexer.java Parser.java sym.java || exit /b 1
