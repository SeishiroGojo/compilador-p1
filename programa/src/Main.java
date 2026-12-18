import java.io.*;
import java.lang.reflect.Field;
import java_cup.runtime.Symbol;

/**
 * Main - Programa principal del scanner.
 * Entrada: ruta del archivo fuente (args[0]).
 * Salida: tokens.txt (tipo, lexema, línea, columna) y errores.txt, en UTF-8.
 * Restricción: el archivo fuente debe estar guardado en UTF-8.
 * Objetivo: ejecutar el analizador léxico sobre un archivo y reportar el resultado.
 */
public class Main {

    /** Entrada: número de token. Salida: su nombre en la clase sym (por reflexión). */
    private static String nombreToken(int id) throws IllegalAccessException {
        for (Field f : sym.class.getFields()) {
            if (f.getType() == int.class && f.getInt(null) == id) {
                return f.getName();
            }
        }
        return "DESCONOCIDO(" + id + ")";
    }

    public static void main(String[] args) throws Exception {
        if (args.length < 1) {
            System.out.println("Uso: java Main <archivo_fuente>");
            return;
        }

        Reader lector = new InputStreamReader(new FileInputStream(args[0]), "UTF-8");
        Lexer lexer = new Lexer(lector);

        try (PrintWriter tokens = new PrintWriter(
                new OutputStreamWriter(new FileOutputStream("tokens.txt"), "UTF-8"))) {
            tokens.println("TIPO\tLEXEMA\tLINEA\tCOLUMNA");
            Symbol s;
            while ((s = lexer.next_token()).sym != sym.EOF) {
                tokens.println(nombreToken(s.sym) + "\t" + s.value + "\t" + s.left + "\t" + s.right);
            }
        }

        try (PrintWriter errores = new PrintWriter(
                new OutputStreamWriter(new FileOutputStream("errores.txt"), "UTF-8"))) {
            for (String e : lexer.errores) {
                errores.println(e);
            }
        }

        System.out.println("Listo. Tokens en tokens.txt, errores en errores.txt ("
                + lexer.errores.size() + " errores).");
    }
}
