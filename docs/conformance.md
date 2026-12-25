# How the library is compared with ANTLR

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
120 seconds.
