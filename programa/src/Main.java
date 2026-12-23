import java.io.*;
import java.nio.file.*;
import java_cup.runtime.Symbol;

public class Main {
    /**
     * Analiza una fuente UTF-8 con BOM opcional y escribe dos reportes UTF-8.
     * Recibe una sola ruta, distinta de las salidas. Reemplaza los reportes
     * del directorio actual. Los errores de lectura o escritura se propagan.
     */
    public static void main(String[] args) throws IOException {
        if (args.length != 1) {
            System.err.println("Uso: java Main <archivo_fuente>");
            System.exit(2);
        }
        Path fuente = Paths.get(args[0]);
        Path tokens = Paths.get("tokens.txt");
        Path errores = Paths.get("errores.txt");
        for (Path salida : new Path[]{tokens, errores}) {
            if (Files.exists(salida) && Files.isSameFile(fuente, salida)) {
                throw new IOException("La fuente coincide con la salida " + salida);
            }
        }
        // Los lectores y escritores de Files usan UTF-8 por defecto.
        try (BufferedReader lector = Files.newBufferedReader(fuente);
             BufferedWriter salida = Files.newBufferedWriter(tokens)) {
            lector.mark(1);
            if (lector.read() != 0xFEFF) lector.reset(); // BOM opcional
            Lexer lexer = new Lexer(lector);
            salida.write("TIPO\tLEXEMA\tLINEA\tCOLUMNA");
            salida.newLine();
            Symbol s;
            while ((s = lexer.next_token()).sym != sym.EOF) {
                String lexema = s.value.toString().replace("\t", "\\t");
                salida.write(sym.terminalNames[s.sym] + "\t" + lexema + "\t" + s.left + "\t" + s.right);
                salida.newLine();
            }
            Files.write(errores, lexer.errores);
            System.out.println("tokens.txt y errores.txt (" + lexer.errores.size() + " errores).");
        }
    }
}
