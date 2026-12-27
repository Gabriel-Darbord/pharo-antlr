# A grammar of grammars-v4

[grammars-v4](https://github.com/antlr/grammars-v4) has the grammars of hundreds of languages. This page takes two of
them as they are, and reads their trees.

```sh
git clone --depth 1 https://github.com/antlr/grammars-v4
```

## JSON, from the file to Pharo objects

`json/JSON.g4` is a combined grammar: one file has the parser and the lexer.

```smalltalk
folder := 'grammars-v4' asFileReference.
grammar := AntlrGrammar fromFile: folder / 'json' / 'JSON.g4'.
tree := grammar parse: (folder / 'json' / 'examples' / 'example1.json') contents
```

Inspect `grammar` to read its rules. These are the ones that matter here:

```antlr
obj   : '{' pair (',' pair)* '}' | '{' '}' ;
pair  : STRING ':' value ;
arr   : '[' value (',' value)* ']' | '[' ']' ;
value : STRING | NUMBER | obj | arr | 'true' | 'false' | 'null' ;
```

The alternatives have no labels, so the methods of the visitor have the names of the rules.

```smalltalk
AntlrTreeVisitor << #JsonVisitor
	package: 'Json'
```

```smalltalk
JsonVisitor >> visitObj: aNode

	^ ((aNode childrenNamed: 'pair') collect: [ :pair |
		   (self unquote: (pair tokenNamed: 'STRING') text) -> (self visit: (pair childNamed: 'value')) ]) asDictionary
```

```smalltalk
JsonVisitor >> visitArr: aNode

	^ (aNode childrenNamed: 'value') collect: [ :value | self visit: value ]
```

```smalltalk
JsonVisitor >> visitValue: aNode

	(aNode tokenNamed: 'STRING') ifNotNil: [ :leaf | ^ self unquote: leaf text ].
	(aNode tokenNamed: 'NUMBER') ifNotNil: [ :leaf | ^ leaf text asNumber ].
	^ aNode text caseOf: {
		  ([ 'true' ] -> [ true ]).
		  ([ 'false' ] -> [ false ]).
		  ([ 'null' ] -> [ nil ]) }
		otherwise: [ self onRule: aNode ]
```

```smalltalk
JsonVisitor >> unquote: aString
	"A real visitor would replace the escapes too."

	^ aString allButFirst allButLast
```

`onRule:` visits the children. Here the child is the node of `obj` or of `arr`.

```smalltalk
((JsonVisitor new visit: tree) at: 'glossary') at: 'title'
"'example glossary'"
```

## MySQL, from two files

A large grammar has a file for the parser and one for the lexer. Load the parser. It names its lexer in the option
`tokenVocab`, and the library takes it from the same folder.

```smalltalk
folder := 'grammars-v4/sql/mysql/Positive-Technologies' asFileReference.
grammar := AntlrGrammar fromFile: folder / 'MySqlParser.g4'.
tree := grammar parse: 'SELECT c.name FROM customers c JOIN orders o ON o.customer = c.id WHERE o.total > 10;'
```

When you want one thing out of a tree, you do not need a visitor. `allNamed:` finds the nodes of a rule at any depth.

```smalltalk
(tree allNamed: 'tableName') collect: [ :each | each text ]
"#('customers' 'orders')"
```

A listener does the same while the parser works:

```smalltalk
AntlrTreeListener << #TableListener
	slots: { #tables };
	package: 'Tables'
```

```smalltalk
TableListener >> exitTableName: aNode

	(tables ifNil: [ tables := Set new ]) add: aNode text
```

```smalltalk
TableListener >> tables

	^ tables
```

```smalltalk
listener := TableListener new.
parser := grammar parserOn: 'SELECT * FROM customers JOIN orders USING (id);'.
parser addListener: listener.
parser parse.
listener tables asSortedCollection asArray
"#('customers' 'orders')"
```

## Keep the grammar

The first text of a large grammar takes the longest, because the grammar learns from it. Keep the `AntlrGrammar` and
use it for the next texts. [Speed and memory](performance.md) says how much this changes.

## When a grammar does not load

- **`the predicate 1 of the rule … has no block in Pharo`**: the grammar has code in it. [Code in a grammar](embedded-code.md) says what to do.
- **A folder has grammars for several targets**, such as `Java/` and `Python3/`. Take the one whose code is the easiest
  to write again. Often the folder above has a grammar without code.
