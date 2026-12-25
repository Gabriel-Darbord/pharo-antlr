# Trees and errors

The examples use this grammar:

```smalltalk
grammar := AntlrGrammar fromString: 'grammar Calls;
start : call+ EOF ;
call  : name=ID ''('' (args+=arg ('','' args+=arg)*)? '')'' '';'' ;
arg   : ID # Variable
      | INT # Number
      ;
ID    : [a-z]+ ;
INT   : [0-9]+ ;
WS    : [ \t\r\n]+ -> skip ;'
```

## Nodes

A tree has two kinds of nodes. An `AntlrRuleTree` is there for each rule that was read, and has children. An
`AntlrTokenTree` is a leaf, and has a token.

```smalltalk
tree := grammar parse: 'f(x, 12);'.
call := tree childNamed: 'call'
```

| Message | Answer |
| --- | --- |
| `children`, `parent`, `root` | the nodes around |
| `ruleName`, `label` | the rule, and the label after `#` or `nil` |
| `childNamed: 'arg'`, `childrenNamed: 'arg'` | the first child of a rule or `nil`, and all of them |
| `tokenNamed: 'ID'`, `tokensNamed: '','''` | the tokens; a literal has its quotes |
| `at: 'name'` | what a label with `=` or `+=` stands for: a token, a node, or an array |
| `allNamed: 'arg'`, `select:`, `do:` | nodes at any depth |
| `start`, `stop` | the first and the last token |
| `text` | the text of the tokens, without what was skipped |
| `sourceText` | the text as it is in the source, spaces included |
| `sourceInterval` | the places of the first and the last character in the source |
| `asTreeString` | the tree as ANTLR prints it |

```smalltalk
(call at: 'args') collect: [ :each | each label -> each text ]
"{'Variable'->'x'. 'Number'->'12'}"
```

## Tokens

A token knows its `type`, `text`, `channel`, `line`, `column`, `start`, `stop` and `index`. Lines, places and indexes
begin at 1, as in Pharo. Columns begin at 0, as in ANTLR. When a token or an error is printed, all numbers are the ones
that ANTLR prints.

`grammar tokensOf: aString` answers the tokens without parsing. A lexer grammar can do this too.

## Visitors and listeners

A **visitor** decides where it goes, and its methods answer something. Subclass `AntlrTreeVisitor`.
[Your first grammar](first-grammar.md) has an example.

- The method for a node is `visit` and the label, its first letter in upper case. Without a label, or without such a
  method, it is `visit` and the name of the rule. The rest of the name does not change: `select_statement` gives
  `visitSelect_statement:`.
- A node without a method goes to `onRule:`. It visits the children, and answers the result of the last one that is a
  rule.
- Leaves go to `onToken:` and `onError:`, which answer `nil`.

A **listener** hears of every node, in the order of the source. Subclass `AntlrTreeListener`.

- The methods are `enter…:` and `exit…:`, with the same names.
- `onEnter:`, `onExit:`, `onToken:` and `onError:` hear of all nodes and leaves. When you override the first two, call
  `super`, because they find the other methods.
- Send `walk: aTree`. Or give the listener to the parser with `addListener:` to hear of the nodes while they are made.
  Then a node has no children and no label yet when it begins, but it has them when it ends.

## Errors

`parse:` signals an `AntlrParseError` when the text has an error. It has all the `errors`, and the `tree`. Resume it to
go on with the tree.

```smalltalk
[ grammar parse: 'f(x; g(1);' ]
	on: AntlrParseError
	do: [ :error | error errors collect: [ :each | each printString ] ]
```

An error has its `line`, its `column` and its `messageText`. The sentences are those of ANTLR. The `messageText` of the
`AntlrParseError` has one line for each error.

Ask for a parser when a text with errors is normal, as in an editor. A parser signals nothing.

```smalltalk
parser := grammar parserOn: 'f(x; g(1);'.
tree := parser parse.
parser errors
```

After an error the parser finds a place to go on, as ANTLR does: it takes a token away, it makes up a missing one, or it
skips to a token that can follow. The tokens it takes away or makes up are in the tree as `AntlrErrorTree`. A rule that
ended with an error has it in `error`.

`parser recovery: AntlrNoRecovery new` stops at the first error. You can also subclass `AntlrErrorRecovery`.

## Settings of a parser

| Message | Effect |
| --- | --- |
| `parse: 'call'` | begins with another rule |
| `isBuildingTree: false` | makes no tree, for a listener or for actions |
| `predictionMode: #sll` | is faster at first, but can find an error where there is none |
| `predictionMode: #exactLL` | reads on until an ambiguity is certain, for reports |
| `reportDecisions` | adds a line to the errors when a text is ambiguous, and when a decision needs the full context |
