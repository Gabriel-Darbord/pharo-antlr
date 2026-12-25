# Changelog

## Unreleased

- Read ANTLR 4 grammars, from a string or from a file, with the grammars they import and the lexer they name. Errors
  have a line, a column and a sentence.
- Cut a text into tokens with the lexer of a grammar: modes, channels and all commands.
- Parse a text with adaptive LL(*). The trees, the recovery from errors and the messages are those of ANTLR 4.13.2.
- Read trees with visitors and listeners.
- Give a grammar blocks for its predicates and its actions.
- See a grammar and a tree in the inspector, and try a text there.
- Run on Pharo 13, 14 and 15.
