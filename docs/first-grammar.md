# Your first grammar

This page makes a small calculator. It takes about five minutes.

## 1. Load the library

```smalltalk
Metacello new
	baseline: 'ANTLR';
	repository: 'github://Gabriel-Darbord/pharo-antlr:main/src';
	load
```

## 2. Write the grammar

A grammar has two kinds of rules. The rules in upper case make the tokens, which are the words of the text. The rules
in lower case say how the tokens go together.

```smalltalk
grammar := AntlrGrammar fromString: 'grammar Calc;
start : e EOF ;
e     : left=e op=(''*'' | ''/'') right=e   # Operation
      | left=e op=(''+'' | ''-'') right=e   # Operation
      | INT                             # Number
      | ''('' e '')''                       # Parentheses
      ;
INT   : [0-9]+ ;
WS    : [ \t\r\n]+ -> skip ;'
```

- The first alternative of `e` binds the strongest. So `*` comes before `+`.
- `# Operation` is a label. It gives a name to an alternative. Two alternatives can share one.
- `left=` and `op=` give names to parts of an alternative.
- `-> skip` throws the spaces away.
- `EOF` asks for the end of the text. Without it, the parser stops where the rule can end and leaves the rest.

If the grammar has an error, `fromString:` signals an `AntlrGrammarError` that says where.

## 3. Parse

```smalltalk
tree := grammar parse: '2 * (3 + 4)'.
tree asTreeString
"'(start (e (e 2) * (e ( (e (e 3) + (e 4)) ))) <EOF>)'"
```

`parse:` begins with the first rule. `parse:from:` takes the name of another one.

Inspect `grammar` and open the page **Try**. There you can change the text and look at the tree.

## 4. Compute the result

A visitor has a method for each label: `visit`, then the label.

```smalltalk
AntlrTreeVisitor << #CalcVisitor
	package: 'Calc'
```

```smalltalk
CalcVisitor >> visitNumber: aNode

	^ (aNode tokenNamed: 'INT') text asInteger
```

```smalltalk
CalcVisitor >> visitOperation: aNode

	| left right |
	left := self visit: (aNode at: 'left').
	right := self visit: (aNode at: 'right').
	^ (aNode at: 'op') text caseOf: {
		  ([ '*' ] -> [ left * right ]).
		  ([ '/' ] -> [ left / right ]).
		  ([ '+' ] -> [ left + right ]).
		  ([ '-' ] -> [ left - right ]) }
```

There is no method for `start` and for `Parentheses`. A node without a method visits its children and answers the result
of the last one that is a rule, and this is what these two need.

```smalltalk
CalcVisitor new visit: (grammar parse: '2 * (3 + 4)')
"14"
```

## 5. See an error

```smalltalk
[ grammar parse: '2 * * 3' ]
	on: AntlrParseError
	do: [ :error | error errors first printString ]
"'line 1:4 extraneous input ''*'' expecting {''('', INT}'"
```

## Then

- [A grammar of grammars-v4](published-grammar.md): do the same with a grammar that somebody else wrote.
- [Trees and errors](trees-and-errors.md): all that a tree can tell.
