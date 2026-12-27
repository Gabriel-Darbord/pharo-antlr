# What is left out

The library reads every `.g4` file that the ANTLR 4.13.2 tool reads, and parses like the Java runtime. These parts of
ANTLR are not there.

## In a grammar

- **The code inside is not run.** A block of Pharo code stands for each piece. See [Code in a grammar](embedded-code.md).
- **The code inside is not checked.** ANTLR reports an unknown `$name` in an action, or a rule that is called with the
  wrong arguments. The library does not read the code, so it does not.
- **Options about the generated file do nothing**: `language`, `package`, `accessLevel`, `exportMacro`.
- **A command with a capital letter**, such as `Channel(HIDDEN)`, is read as `channel(HIDDEN)`. The tool generates code
  that calls a method of that name.
- **ANTLR 3 grammars** are not read. Some of their syntax gives a clear error.

The sentences about errors in a grammar are not those of ANTLR, but the number of the problem is.

## In a parser

- **There are no generated classes.** A rule is found by its name: `parser parse: 'expr'`, `tree childNamed: 'expr'`.
- **There is no XPath, no tree pattern, no rewriting of the token stream, and no profiler of decisions.**
  `reportDecisions` tells which decisions are ambiguous.
- **The text is one string in memory.** A parser does not read from a stream that has no end.
- **Only a line feed ends a line**, as in ANTLR. It decides the line of a token and of an error. Pharo can keep the line
  ends of a text in your code as carriage returns: send `withUnixLineEndings` to the text first. In a grammar both work.
- **A node that begins has no label for a listener that works with the parser.** In ANTLR it is the same. A walk over the
  finished tree has them.

## Unicode

The properties of characters, such as `\p{Lu}`, are those of Unicode 15.0, the version that ANTLR 4.13.2 has.
