# Code in a grammar

Some grammars have code inside, between braces. It is written in the language of a target of ANTLR, often Java:

```antlr
grammar Versions;
start : ( oldPrint | newPrint )* EOF ;
oldPrint : {version == 2}? 'print' TEXT ;
newPrint : {version == 3}? 'print' '(' TEXT ')' {count++;} ;
```

Pharo cannot run this. The library does not guess what the code means. You give a block for each piece.

## Load a grammar that has code

A piece of code is found by the name of its rule and by its number. The first predicate of a rule has the number 1. The
first action has the number 1 too.

```smalltalk
version := 3.
count := 0.
grammar := AntlrGrammar
	fromString: 'grammar Versions;
start : ( oldPrint | newPrint )* EOF ;
oldPrint : {version == 2}? ''print'' TEXT ;
newPrint : {version == 3}? ''print'' ''('' TEXT '')'' {count++;} ;
TEXT : ''"'' .*? ''"'' ;
WS : [ \n]+ -> skip ;'
	code: [ :code |
		code predicate: 1 of: 'oldPrint' do: [ version = 2 ].
		code predicate: 1 of: 'newPrint' do: [ version = 3 ].
		code action: 1 of: 'newPrint' do: [ count := count + 1 ] ].
grammar parse: 'print("a") print("b")'.
count
"2"
```

`fromFile:code:` does the same for a file.

When a piece has no block, the grammar does not load. The `AntlrGrammarError` lists each missing piece, with its line,
its column and its text. A block for a piece that does not exist is an error too.

## What a block gets

| Where | Arguments |
| --- | --- |
| in a rule of the lexer | the lexer |
| in a rule of the parser | the parser, then the node of the rule |
| `error:do:` | the parser, the node, then the error |

A block can take fewer arguments. Use `node at:` to read a label or a value, and `node at: put:` to keep a value for
later.

A predicate can run while the parser looks ahead. Then it gets a node only if its text has a `$`, which in ANTLR means
that it uses the values of the rule. Without a `$` the node is `nil`.

## All kinds of code

| In the grammar | Message to the code |
| --- | --- |
| `{…}?` | `predicate: 1 of: 'rule' do:` |
| `{…}? <fail={…}>` | `message: 1 of: 'rule' do:`, which answers the text of the error |
| `{…}` | `action: 1 of: 'rule' do:` |
| `other[…]` | `arguments: 1 of: 'rule' do:`, which answers a collection with the values, in the order of the rule `other` |
| `@init {…}` | `beginning: 'rule' do:` |
| `@after {…}` | `end: 'rule' do:` |
| `catch […] {…}` | `error: 'rule' do:`, one block for all the `catch` of a rule |
| `finally {…}` | `finally: 'rule' do:` |
| `@members {…}`, `superClass` | `lexerClass:` or `parserClass:` |
| `contextSuperClass` | `nodeClass:`, which is not required |
| `@header {…}` and the other actions with a name | nothing: they matter only to the generated file |

Members and a super class can change how the lexer or the parser works. So a grammar that has them needs a class.
Give `AntlrLexer` or `AntlrParser` when your blocks do everything, or a subclass of one of them that does what the
members do.

## Shortcuts

- `code ignoreActions`: the actions without a block do nothing. Many grammars have actions only to build a result, and
  the tree does not depend on them. A predicate still needs its block.
- `code translator: [ :text :kind :ruleName | … ]`: the block gets each piece that has no block, and answers one, or
  `nil`. Use it when the same few lines of code come back many times in a grammar.
