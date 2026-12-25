import java.io.BufferedWriter;
import java.io.File;
import java.io.IOException;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.nio.file.FileSystems;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.PathMatcher;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.TreeSet;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import javax.tools.ToolProvider;
import javax.xml.parsers.DocumentBuilderFactory;

import org.antlr.v4.Tool;
import org.antlr.v4.runtime.BaseErrorListener;
import org.antlr.v4.runtime.CharStream;
import org.antlr.v4.runtime.CharStreams;
import org.antlr.v4.runtime.CommonTokenStream;
import org.antlr.v4.runtime.Lexer;
import org.antlr.v4.runtime.Parser;
import org.antlr.v4.runtime.RecognitionException;
import org.antlr.v4.runtime.Recognizer;
import org.antlr.v4.runtime.Token;
import org.antlr.v4.runtime.tree.ParseTree;
import org.antlr.v4.runtime.tree.Trees;
import org.antlr.v4.tool.Grammar;
import org.antlr.v4.tool.Rule;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;

/**
 * Parses the example files of grammars-v4 with the parsers that the ANTLR tool generates for Java. The rule that
 * chooses the folders is in docs/conformance.md.
 *
 * java -Xss8m -cp antlr-4.13.2-complete.jar ParseExamples.java grammars-v4 output seconds [part parts]
 *
 * For each folder the output has a file "folder.txt": why the folder is left out, or its grammars, its start rule and
 * its example files. For each example file it has a file with the time, the errors, the tokens and the tree.
 */
public class ParseExamples {
	static Path root, output;
	static long limit;

	public static void main(String[] arguments) throws Exception {
		root = Path.of(arguments[0]).toAbsolutePath().normalize();
		output = Path.of(arguments[1]).toAbsolutePath().normalize();
		limit = Long.parseLong(arguments[2]) * 1000;
		int part = arguments.length > 3 ? Integer.parseInt(arguments[3]) : 0;
		int parts = arguments.length > 3 ? Integer.parseInt(arguments[4]) : 1;
		List<Path> folders;
		try (Stream<Path> files = Files.walk(root)) {
			folders = files.filter(each -> each.endsWith("desc.xml")).map(Path::getParent).sorted().collect(Collectors.toList());
		}
		for (int index = part; index < folders.size(); index += parts) {
			Path folder = folders.get(index);
			Path target = output.resolve(root.relativize(folder));
			Files.createDirectories(target);
			String outcome;
			try {
				outcome = new Folder(folder, target).run();
			} catch (Skip skip) {
				outcome = "left out: " + skip.getMessage() + "\n";
			}
			Files.writeString(target.resolve("folder.txt"), outcome);
			System.out.println(root.relativize(folder) + ": " + outcome.lines().findFirst().orElse(""));
		}
		System.exit(0);
	}

	/** Says why a folder is left out. */
	static class Skip extends Exception {
		Skip(String reason) { super(reason); }
	}

	static class Folder {
		final Path folder, target;
		final List<Grammar> grammars = new ArrayList<>();
		Document description;

		Folder(Path folder, Path target) {
			this.folder = folder;
			this.target = target;
		}

		String run() throws Exception {
			description = DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(folder.resolve("desc.xml").toFile());
			if (!Arrays.asList(text("targets").split(";")).contains("Java")) throw new Skip("Java is not among its targets");
			List<Path> sources = sources();
			List<Path> examples = examples();
			if (examples.isEmpty()) throw new Skip("it has no example files");
			Path generated = Files.createTempDirectory("examples");
			try {
				for (Path source : sources) generate(source, generated);
				for (Grammar grammar : grammars) checkCode(grammar);
				Grammar parser = grammars.stream().filter(each -> !each.isLexer()).findFirst().orElseThrow(() -> new Skip("it has no parser"));
				Grammar lexer = grammars.stream().filter(Grammar::isLexer).findFirst().orElseThrow(() -> new Skip("it has no lexer"));
				String start = startRule(parser);
				compile(generated);
				try (URLClassLoader loader = new URLClassLoader(new URL[] { generated.toUri().toURL() })) {
					Class<?> lexerClass = loader.loadClass(lexer.getRecognizerName());
					Class<?> parserClass = loader.loadClass(parser.getRecognizerName());
					for (Path example : examples) parse(example, lexerClass, parserClass, start);
				}
				StringBuilder result = new StringBuilder("start: " + start + "\n");
				for (Path source : sources) result.append("grammar: ").append(folder.relativize(source)).append('\n');
				for (Path example : examples) result.append("example: ").append(folder.relativize(example)).append('\n');
				return result.toString();
			} finally {
				try (Stream<Path> files = Files.walk(generated)) {
					files.sorted((one, other) -> other.compareTo(one)).map(Path::toFile).forEach(File::delete);
				}
			}
		}

		String text(String name) {
			NodeList nodes = description.getDocumentElement().getChildNodes();
			for (int index = 0; index < nodes.getLength(); index++)
				if (nodes.item(index).getNodeName().equals(name)) return nodes.item(index).getTextContent().trim();
			return "";
		}

		/** The grammars to generate a parser from: those that no other grammar imports, the lexer first. */
		List<Path> sources() throws IOException, Skip {
			List<Path> all;
			try (Stream<Path> files = Files.list(folder)) {
				all = files.filter(each -> each.toString().endsWith(".g4")).sorted().collect(Collectors.toList());
			}
			StringBuilder imports = new StringBuilder(" ");
			for (Path each : all) {
				var matcher = java.util.regex.Pattern.compile("(?m)^\\s*import\\s+([^;]*);").matcher(Files.readString(each, StandardCharsets.ISO_8859_1));
				while (matcher.find()) imports.append(matcher.group(1).replaceAll("[^A-Za-z0-9_]+", " ")).append(' ');
			}
			all.removeIf(each -> imports.indexOf(" " + nameOf(each) + " ") >= 0);
			all.sort((one, other) -> Boolean.compare(!isLexer(one), !isLexer(other)));
			long lexers = all.stream().filter(this::isLexer).count(), parsers = all.size() - lexers;
			if (parsers != 1 || lexers > 1) throw new Skip("it has " + lexers + " lexer grammars and " + parsers + " others, so it is not clear which to take");
			return all;
		}

		boolean isLexer(Path source) {
			try {
				return java.util.regex.Pattern.compile("(?m)^\\s*lexer\\s+grammar\\s").matcher(Files.readString(source, StandardCharsets.ISO_8859_1)).find();
			} catch (IOException exception) {
				throw new java.io.UncheckedIOException(exception);
			}
		}

		/** The files that the tests of the folder name, also those that must fail. Without tests: all below examples. */
		List<Path> examples() throws IOException {
			var patterns = new ArrayList<String>();
			NodeList inputs = description.getElementsByTagName("inputs");
			for (int index = 0; index < inputs.getLength(); index++)
				for (String each : ((Element) inputs.item(index)).getTextContent().trim().split(";"))
					if (!each.isBlank() && !each.startsWith("!")) patterns.add(each.trim());
			if (patterns.isEmpty()) patterns.add("examples/**");
			var result = new TreeSet<Path>();
			for (String pattern : patterns) {
				PathMatcher matcher = FileSystems.getDefault().getPathMatcher("glob:" + pattern);
				PathMatcher flat = FileSystems.getDefault().getPathMatcher("glob:" + pattern.replace("**/", ""));
				try (Stream<Path> files = Files.walk(folder)) {
					files.filter(Files::isRegularFile).filter(each -> !each.toString().matches(".*\\.(tree|errors|tokens)"))
						.filter(each -> matcher.matches(folder.relativize(each)) || flat.matches(folder.relativize(each))).forEach(result::add);
				}
			}
			return new ArrayList<>(result);
		}

		void generate(Path source, Path generated) throws Skip {
			List<String> errors = new ArrayList<>();
			Tool tool = new Tool(new String[] { "-o", generated.toString(), "-encoding", "UTF-8", "-no-listener", "-Xexact-output-dir", source.toString() }) {
				@Override public void processNonCombinedGrammar(Grammar grammar, boolean generates) {
					super.processNonCombinedGrammar(grammar, generates);
					grammars.add(grammar);
				}
			};
			tool.removeListeners();
			tool.addListener(new org.antlr.v4.tool.ANTLRToolListener() {
				@Override public void info(String message) { }

				@Override public void error(org.antlr.v4.tool.ANTLRMessage message) { errors.add(message.getErrorType().code + ""); }

				@Override public void warning(org.antlr.v4.tool.ANTLRMessage message) { }
			});
			tool.processGrammarsOnCommandLine();
			if (!errors.isEmpty()) throw new Skip("the ANTLR tool refuses " + folder.relativize(source) + " with the errors " + String.join(" ", errors));
		}

		void checkCode(Grammar grammar) throws Skip {
			if (grammar.getOptionString("superClass") != null) throw new Skip("it has code: the option superClass");
			if (!grammar.namedActions.isEmpty()) throw new Skip("it has code: @" + grammar.namedActions.keySet().iterator().next());
			for (Rule rule : grammar.rules.values()) {
				// The tool itself adds actions and the argument _p to a left-recursive rule.
				boolean hasActions = rule.actions.stream().anyMatch(each -> !each.getText().matches("\\{\\}|\\{precpred\\(.*"));
				boolean hasArguments = rule.args != null && rule.args.attributes.keySet().stream().anyMatch(each -> !each.equals("_p"));
				if (hasActions || hasArguments || !rule.namedActions.isEmpty() || rule.retvals != null || rule.locals != null)
					throw new Skip("it has code: the rule " + rule.name);
			}
		}

		/** The rule that the description names, else the first one that asks for the end of the file, else the first one. */
		String startRule(Grammar parser) {
			String named = text("entry-point");
			if (!named.isEmpty()) return named;
			for (Rule rule : parser.rules.values())
				if (rule.ast.toStringTree().matches("(?s).*[ (]EOF[ )].*")) return rule.name;
			return parser.rules.getElement(0).name;
		}

		void compile(Path generated) throws Exception {
			List<String> arguments = new ArrayList<>(List.of("-nowarn", "-proc:none", "-encoding", "UTF-8", "-cp", System.getProperty("java.class.path"), "-d", generated.toString()));
			try (Stream<Path> files = Files.list(generated)) {
				files.map(Path::toString).filter(each -> each.endsWith(".java")).forEach(arguments::add);
			}
			var messages = new java.io.ByteArrayOutputStream();
			if (ToolProvider.getSystemJavaCompiler().run(null, messages, messages, arguments.toArray(new String[0])) != 0)
				throw new Skip("javac refuses what the tool generates: " + messages.toString().lines().findFirst().orElse(""));
		}

		void parse(Path example, Class<?> lexerClass, Class<?> parserClass, String start) throws Exception {
			Path file = target.resolve(folder.relativize(example) + ".txt");
			Files.createDirectories(file.getParent());
			String[] result = new String[1];
			Thread thread = new Thread(null, () -> result[0] = parse(example, lexerClass, parserClass, start, file), "parse", 1L << 30);
			thread.setDaemon(true);
			thread.start();
			thread.join(limit);
			if (result[0] == null) {
				thread.stop();
				thread.join(5000);
				result[0] = "stopped after " + limit / 1000 + " s";
			}
			if (!result[0].isEmpty()) Files.writeString(file, result[0] + "\n");
		}

		/** Answers nothing when the result is written, else what went wrong. */
		String parse(Path example, Class<?> lexerClass, Class<?> parserClass, String start, Path file) {
			try {
				CharStream input = CharStreams.fromPath(example);
				long begin = System.nanoTime();
				List<String> errors = new ArrayList<>();
				BaseErrorListener listener = new BaseErrorListener() {
					@Override public void syntaxError(Recognizer<?, ?> recognizer, Object offender, int line, int column, String message, RecognitionException exception) {
						errors.add("line " + line + ":" + column + " " + message);
					}
				};
				Lexer lexer = (Lexer) lexerClass.getConstructor(CharStream.class).newInstance(input);
				lexer.removeErrorListeners();
				lexer.addErrorListener(listener);
				CommonTokenStream tokens = new CommonTokenStream(lexer);
				Parser parser = (Parser) parserClass.getConstructor(org.antlr.v4.runtime.TokenStream.class).newInstance(tokens);
				parser.removeErrorListeners();
				parser.addErrorListener(listener);
				ParseTree tree = (ParseTree) parserClass.getMethod(start).invoke(parser);
				long time = (System.nanoTime() - begin) / 1000000;
				try (BufferedWriter writer = Files.newBufferedWriter(file)) {
					writer.write("time: " + time + "\nerrors: " + errors.size() + "\n");
					for (String each : errors) writer.write(each.replace("\n", "\\n").replace("\r", "\\r") + "\n");
					writer.write("tokens: " + tokens.getTokens().size() + "\n");
					for (Token each : tokens.getTokens())
						writer.write(each.getType() + " " + each.getChannel() + " " + each.getStartIndex() + " " + each.getStopIndex() + " " + each.getLine() + " " + each.getCharPositionInLine() + "\n");
					writer.write("tree:\n");
					writer.write(Trees.toStringTree(tree, parser));
				}
				return "";
			} catch (ThreadDeath death) {
				return null;
			} catch (Throwable problem) {
				Throwable cause = problem.getCause() == null ? problem : problem.getCause();
				return "failed: " + cause.getClass().getSimpleName();
			}
		}
	}

	static String nameOf(Path file) {
		return file.getFileName().toString().replaceFirst("\\.g4$", "");
	}
}
