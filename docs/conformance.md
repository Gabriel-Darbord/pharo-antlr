# How the library is compared with ANTLR

The official tool, version 4.13.2, decides what is right. There are three comparisons:

| What | Against | Result |
| --- | --- | --- |
| The runtime test suite of ANTLR | the output that each test expects | all 357 tests pass, none is left out |
| The example files of grammars-v4 | the generated Java parsers | all 3945 files of 391 folders are the same |
| The networks of grammars-v4 | the `.interp` files of the tool | 1861 are the same, 2 are not |

The commits below are pinned. The files are fetched and not copied here, and they keep their own licenses.

## The test suite of ANTLR

[ANTLR](https://github.com/antlr/antlr4) has 357 descriptor files that every one of its runtimes must pass. The
comparison uses commit `f78555a0a2325036d14bb8c36ad4e78c262b1840`.

A descriptor has a grammar, a text and the expected output. Some grammars have code in them, in a small language of
templates such as `<writeln("$text")>`. Each runtime of ANTLR translates these templates to its own language.
`AntlrPharoTemplates` does this for Pharo. The grammars stay as they are.

No descriptor is left out.

## The grammars of grammars-v4

[grammars-v4](https://github.com/antlr/grammars-v4) holds the grammars that people publish for ANTLR 4. The
comparison uses commit `7c0497a7a23f79a996e9636c5634ee5d0318edbb`.

This rule chooses the folders. It was written before the first run. A folder takes part when:

1. it has a `desc.xml`, and `Java` is among its targets;
2. it has one parser or combined grammar, and at most one lexer grammar, without the grammars that another one imports;
3. these grammars have no embedded code: no action, no predicate, no `superClass`, no named action, no arguments;
4. the ANTLR tool accepts them, and `javac` accepts the parser it generates;
5. it has example files.

Every folder that passes takes part, and no other choice is made. The large SQL grammars without code, such as `tsql`,
`snowflake`, `teradata` and `mariadb`, are among them.

The example files are all those that the tests in `desc.xml` name, also the ones that must fail. Without tests they
are all the files below `examples`. The start rule is the one that `desc.xml` names, else the first rule that asks for
`EOF`, else the first rule.

For each file the errors, the tokens and the tree must be the same as those of the Java parser that the ANTLR 4.13.2
tool generates. A file is left out when the Java parser needs more than 30 seconds, or when ours needs more than
120 seconds. No file reached one of these limits.

391 folders take part, with 3945 files. All of them are the same.

## The networks

The tool writes the network of a grammar to an `.interp` file. This comparison takes all 1319 grammar files of
grammars-v4, also those with code. It compares the networks as text, and the errors and warnings by their number and
line.

- 1861 networks are the same. 2 are not: they are two copies of the lexer of Rego, which writes the command
  `Channel(…)` with a capital letter. [What is left out](limits.md) says why.
- For 1297 files the errors and warnings are the same. For 22 they are not. The tool refuses 20 of these, and so does the
  library, but it does not give the same list: it can leave out errors that follow from the first one, give a line
  where the tool has none, or give a warning about the name of the file, which is an error in the tool. The other 2 are
  two copies of the parser of Power Query, with one warning more.

## What a mistake looks like

A comparison is worth something only when it finds mistakes. So three mistakes were put into the library on purpose, one
at a time, and taken out again.

| Mistake | In the test suite | In the example files |
| --- | --- | --- |
| Operators group on the wrong side | 6 tests fail | 2 of 3945 files differ |
| `popMode` stays in the mode of the lexer | no test fails | 19 of 882 files differ or stop with an error |
| An ambiguity takes the last alternative | 17 tests fail | 274 of 882 files differ |

The last two ran on one quarter of the folders. No comparison finds everything alone, so both are needed.

## Run it

You need Java 17 and the tool, [antlr-4.13.2-complete.jar](https://www.antlr.org/download/antlr-4.13.2-complete.jar).
Clone the two repositories at the commits above. Then let the tool make what to compare with:

```sh
java -Xmx6g -Xss8m -cp antlr-4.13.2-complete.jar scripts/ParseExamples.java grammars-v4 expected 30
java -Xss16m -cp antlr-4.13.2-complete.jar scripts/WriteNetworks.java grammars-v4 interp
```

The first one takes long. With two more numbers it does one part: `30 0 4` is the first of four parts.

Load the group `Conformance` of the baseline, and compare:

```smalltalk
(AntlrDescriptorSuite on: 'antlr4/runtime-testsuite' asFileReference) runOn: Transcript.

AntlrExampleComparison new
	grammarsFolder: 'grammars-v4' asFileReference;
	expectedFolder: 'expected' asFileReference;
	runOn: Transcript.

AntlrInterpComparison new
	grammarFolder: 'grammars-v4' asFileReference;
	interpFolder: 'interp' asFileReference;
	runOn: Transcript
```

The first two can also run as tests. `AntlrConformanceTest` skips a test when its variables are not set, and fails when
a variable names a folder that does not exist.

| Variable | Folder |
| --- | --- |
| `ANTLR_TESTSUITE` | `runtime-testsuite` of the clone of ANTLR |
| `ANTLR_GRAMMARS` | the clone of grammars-v4 |
| `ANTLR_EXPECTED` | what `ParseExamples.java` wrote |

## In CI

Every change runs the tests and the test suite of ANTLR on Pharo 13 and 14. It also runs them on Pharo 15, but this
version is still in development, so a failure there does not block a change. The examples of a small set of grammars run
on Pharo 14. [`ci.yml`](../.github/workflows/ci.yml) lists them. The comparison with all of grammars-v4 is run by hand.
