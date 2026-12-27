# ANTLR for Pharo

[![CI](https://github.com/Gabriel-Darbord/pharo-antlr/actions/workflows/ci.yml/badge.svg)](https://github.com/Gabriel-Darbord/pharo-antlr/actions/workflows/ci.yml)
[![Pharo 13-15](https://img.shields.io/badge/Pharo-13--15-blue.svg)](https://pharo.org)

This library takes an [ANTLR 4](https://www.antlr.org) grammar as it is published, and parses with it in Pharo. It
reads the `.g4` file itself. It needs no Java, and there is no code to generate.

People have published grammars for hundreds of languages in [grammars-v4](https://github.com/antlr/grammars-v4): SQL
dialects, COBOL, PL/I, Terraform, Solidity and many more. The trees and the error messages are the same as those of
the official tool.

```smalltalk
| grammar tree |
grammar := AntlrGrammar fromString: 'grammar Calc;
start : e EOF ;
e     : e ''*'' e
      | e ''+'' e
      | INT
      ;
INT   : [0-9]+ ;
WS    : [ \t\r\n]+ -> skip ;'.

tree := grammar parse: '1 + 2 * 3'.
tree asTreeString
"'(start (e (e 1) + (e (e 2) * (e 3))) <EOF>)'"
```

Inspect `grammar` to read its rules and to try a text. Inspect `tree` to see the text of each node in the source.

## Load it

```smalltalk
Metacello new
	baseline: 'ANTLR';
	repository: 'github://Gabriel-Darbord/pharo-antlr:main/src';
	load
```

## What it does

- It reads all of a `.g4` file: imports, modes, channels, commands, options, labels, left recursion. An error in a
  grammar comes with its line, its column and a sentence.
- It parses with adaptive LL(*), the algorithm of ANTLR 4. It keeps what it learns from one text for the next one.
- It goes on after a syntax error, and reports it in the words of ANTLR.
- Its trees have the names of the rules, labels, tokens and positions. Visitors and listeners read them.
- Blocks of Pharo code stand for the code that some grammars have inside.

## What it does not do

- It does not run the Java, or other code, of a grammar. You write a block for each piece. A grammar that needs one
  and does not have it fails when it is loaded, with a list of what is missing.
- It does not generate a parser class.
- It has no XPath, no tree patterns and no rewriting of the token stream.

[What is left out](docs/limits.md) has the full list.

## Documentation

- [Your first grammar](docs/first-grammar.md): five minutes, from a text to a result.
- [A grammar of grammars-v4](docs/published-grammar.md): from its file to a visitor.
- [Trees and errors](docs/trees-and-errors.md): what a parser answers, and what it does with a wrong text.
- [Code in a grammar](docs/embedded-code.md): blocks for predicates and actions.
- [The inspector](docs/inspector.md): look at a grammar and at a tree.
- [Speed and memory](docs/performance.md): measured beside the Python runtime of ANTLR.
- [How it is compared with ANTLR](docs/conformance.md): the test suite of ANTLR and the grammars of grammars-v4.
- [How it works](docs/design.md): the packages, and where the design differs from ANTLR.
- [What is left out](docs/limits.md)
- [Changelog](CHANGELOG.md)

## Other parsers for Pharo

- [SmaCC](https://github.com/j-brant/SmaCC) generates LR and GLR parsers from a grammar language of its own. It is
  the closest project: its package `SmaCC_Antlr_Parser` reads ANTLR 4 grammar files. It makes a syntax tree of the
  grammar file, but it does not parse texts with that grammar. This library does.
- [PetitParser2](https://github.com/kursjan/petitparser2) lets you write a parser in Pharo, from small parsers that
  you combine. Take it when you write the grammar yourself.
- [Pharo-Tree-Sitter](https://github.com/Evref-BL/Pharo-Tree-Sitter) calls [tree-sitter](https://tree-sitter.github.io),
  a parser in C, for the languages that have a tree-sitter grammar. It needs a native library for each language.

## License

[MIT](LICENSE). The tests of ANTLR and the grammars of grammars-v4 are not in this repository. The checks fetch them at
a pinned commit, and they keep their own licenses. The Unicode tables come from
[the Unicode Character Database](https://www.unicode.org/license.txt).
