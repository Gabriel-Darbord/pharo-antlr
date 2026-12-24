import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.TreeMap;
import java.util.stream.Stream;

import org.antlr.v4.Tool;
import org.antlr.v4.tool.ANTLRMessage;
import org.antlr.v4.tool.ANTLRToolListener;

/**
 * Runs the ANTLR tool on every grammar below a folder. For each grammar the output folder gets the .interp
 * file, which has the network, and a .problems file with one line for each error and warning.
 *
 * java -Xss16m -cp antlr-4.13.2-complete.jar WriteNetworks.java grammars output
 */
public class WriteNetworks {
	public static void main(String[] arguments) throws Exception {
		Path root = Path.of(arguments[0]).toAbsolutePath();
		Path output = Path.of(arguments[1]).toAbsolutePath();
		var folders = new TreeMap<Path, List<Path>>();
		try (Stream<Path> files = Files.walk(root)) {
			files.filter(each -> each.toString().endsWith(".g4")).sorted()
				.forEach(each -> folders.computeIfAbsent(each.getParent(), key -> new ArrayList<>()).add(each));
		}
		int count = 0;
		for (var folder : folders.entrySet()) {
			Path target = output.resolve(root.relativize(folder.getKey()));
			Files.createDirectories(target);
			// A grammar that takes the tokens of another one comes after it.
			List<Path> grammars = new ArrayList<>(folder.getValue());
			grammars.sort(Comparator.comparingInt(WriteNetworks::rank));
			for (Path grammar : grammars) {
				Files.write(target.resolve(nameOf(grammar) + ".problems"), run(grammar, target));
				count++;
			}
			try (Stream<Path> files = Files.list(target)) {
				for (Path file : files.filter(each -> !each.toString().matches(".*\\.(interp|tokens|problems)")).toList())
					if (Files.isRegularFile(file)) Files.delete(file);
			}
		}
		System.out.println(count + " grammars");
	}

	static int rank(Path grammar) {
		try {
			return Files.readString(grammar, StandardCharsets.ISO_8859_1).contains("tokenVocab") ? 1 : 0;
		} catch (java.io.IOException exception) {
			throw new java.io.UncheckedIOException(exception);
		}
	}

	static String nameOf(Path grammar) {
		return grammar.getFileName().toString().replace(".g4", "");
	}

	static List<String> run(Path grammar, Path target) {
		List<String> problems = new ArrayList<>();
		Tool tool = new Tool(new String[] { "-o", target.toString(), "-lib", grammar.getParent().toString(),
			"-encoding", "UTF-8", "-no-listener", grammar.toString() });
		tool.removeListeners();
		tool.addListener(new ANTLRToolListener() {
			private void add(String kind, ANTLRMessage message) {
				problems.add(kind + " " + message.getErrorType().code + " " + message.line + " " + message.charPosition);
			}

			@Override public void info(String message) { }

			@Override public void error(ANTLRMessage message) { add("error", message); }

			@Override public void warning(ANTLRMessage message) { add("warning", message); }
		});
		try {
			tool.processGrammarsOnCommandLine();
		} catch (Throwable problem) {
			problems.add("crash " + problem);
		}
		return problems;
	}
}
