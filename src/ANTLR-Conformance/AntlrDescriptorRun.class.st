"
I run a test of the runtime test suite of ANTLR. I am also the receiver of the code of its grammar.

	(AntlrDescriptorRun on: aDescriptor) run; failure

Internal representation
	descriptor: the test
	templates: fill in the grammar
	output: what was printed
	errors: the messages, one in each line
	members: the variables that the grammar declares, by name
	parser: the parser, or nil for a lexer grammar
	listener: hears of the tree, or nil
"
Class {
	#name : 'AntlrDescriptorRun',
	#superclass : 'Object',
	#instVars : [
		'descriptor',
		'templates',
		'output',
		'errors',
		'members',
		'parser',
		'listener'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'instance creation' }
AntlrDescriptorRun class >> on: aDescriptor [

	^ self new
		  descriptor: aDescriptor;
		  yourself
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> assertIsList: anObject [

	self assert: anObject isCollection
]

{ #category : 'loading' }
AntlrDescriptorRun >> blockFor: aString [

	^ self compile: aString with: ':recognizer :node'
]

{ #category : 'loading' }
AntlrDescriptorRun >> blockFor: aString as: aKind of: aRuleName [
	"The code of a lexer rule gets the lexer only. The arguments of a parser rule become the elements of an array."

	aRuleName first isUppercase ifTrue: [ ^ self compile: aString with: ':recognizer' ].
	aKind = #arguments ifFalse: [ ^ self blockFor: aString ].
	^ self blockFor: (String streamContents: [ :code | code << '{' << (aString copyReplaceAll: ',' with: '.') << '}' ])
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> child: aString of: aNode [
	"aString is a call such as e(1), which gets the second node of the rule e."

	^ (aNode childrenNamed: (aString copyUpTo: $()) at: ((aString copyAfter: $() copyUpTo: $)) asInteger + 1
]

{ #category : 'loading' }
AntlrDescriptorRun >> compile: aString with: argumentNames [

	^ OpalCompiler new
		  source: ('[ {1} | {2} ]' format: {
						   argumentNames.
						   (AntlrPharoTranslator new translate: aString) });
		  receiver: self;
		  evaluate
]

{ #category : 'initialization' }
AntlrDescriptorRun >> descriptor: aDescriptor [

	descriptor := aDescriptor
]

{ #category : 'accessing' }
AntlrDescriptorRun >> errors [

	^ errors
]

{ #category : 'running' }
AntlrDescriptorRun >> failure [
	"Answer what is wrong, or nil."

	self output = descriptor output ifFalse: [
			^ 'the output is {1} instead of {2}' format: {
					  self output printString.
					  descriptor output printString } ].
	errors = descriptor errors ifFalse: [
			^ 'the errors are {1} instead of {2}' format: {
					  errors printString.
					  descriptor errors printString } ].
	^ nil
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> foo [

	self writeLine: 'foo'
]

{ #category : 'initialization' }
AntlrDescriptorRun >> initialize [

	super initialize.
	templates := AntlrPharoTemplates new.
	output := WriteStream on: String new.
	errors := ''.
	members := Dictionary new
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> inputTextOf: aParser [
	"Answer the text of all tokens that were read until now."

	^ String streamContents: [ :stream | aParser tokens all do: [ :each | each isEnd ifFalse: [ stream << each text ] ] ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> isNextOf: aParser at: anInteger type: aName [
	"aName has the class of the parser before it."

	^ (aParser tokens typeAt: aParser tokens position + anInteger - 1) = (aParser vocabulary typeNamed: (aName copyAfter: $.))
]

{ #category : 'loading' }
AntlrDescriptorRun >> loadGrammar [
	"The grammars get their code from the templates. What is left of it then is compiled."

	| loader source |
	loader := AntlrGrammarLoader new.
	descriptor slaveGrammars do: [ :each | loader library at: (descriptor nameOf: each) put: (self render: each) ].
	source := AntlrGrammarSource new
		          text: (self render: descriptor grammar);
		          yourself.
	^ AntlrGrammar load: source with: loader code: [ :code |
			  code
				  lexerClass: (templates lexerClass ifNil: [ AntlrTracingLexer ]);
				  parserClass: AntlrParser;
				  nodeClass: templates nodeClass;
				  translator: [ :text :kind :rule | self blockFor: text as: kind of: rule ] ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> member: aName [

	^ members at: aName
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> member: aName put: anObject [

	members at: aName put: anObject
]

{ #category : 'running' }
AntlrDescriptorRun >> noteErrors: aCollection [

	errors := String streamContents: [ :stream |
			          aCollection do: [ :each |
					          stream
						          print: each;
						          lf ] ]
]

{ #category : 'accessing' }
AntlrDescriptorRun >> output [

	^ output contents
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> pred: aBoolean [

	self writeLine: 'eval=' , aBoolean printString.
	^ aBoolean
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> printDecisionsOf: aParser [

	(aParser automaton caches reject: [ :each | each states isEmpty ])
		do: [ :each |
				output << 'Decision '.
				output
					print: each number;
					<< ':';
					lf.
				each printStatesOn: output names: aParser vocabulary ]
		separatedBy: [ output lf ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> property [

	^ true
]

{ #category : 'loading' }
AntlrDescriptorRun >> render: aGrammarText [

	^ (AntlrTemplate on: aGrammarText with: templates) render
]

{ #category : 'running' }
AntlrDescriptorRun >> run [

	| grammar |
	grammar := self loadGrammar.
	descriptor isForLexer
		ifTrue: [ self runLexerOf: grammar ]
		ifFalse: [ self runParserOf: grammar ]
]

{ #category : 'running' }
AntlrDescriptorRun >> runLexerOf: aGrammar [

	| lexer |
	lexer := aGrammar lexerOn: descriptor input.
	lexer tokens do: [ :each | self writeLine: each ].
	(descriptor hasFlag: 'showDFA') ifTrue: [ lexer printStatesOn: output ].
	self noteErrors: lexer errors
]

{ #category : 'running' }
AntlrDescriptorRun >> runParserOf: aGrammar [

	parser := aGrammar parserOn: descriptor input.
	aGrammar parser namedActions keysAndValuesDo: [ :name :action |
		(name endsWith: 'members') ifTrue: [ (self blockFor: action text) value: parser value: nil ] ].
	(descriptor hasFlag: 'showDiagnosticErrors') ifTrue: [ parser reportDecisions ].
	(descriptor hasFlag: 'predictionMode=SLL') ifTrue: [ parser predictionMode: #sll ].
	parser isBuildingTree: (descriptor hasFlag: 'notBuildParseTree') not.
	templates listenerClass ifNotNil: [ :class | listener := class on: self ].
	[ parser parse: descriptor startRule ] ensure: [ self noteErrors: parser errors ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> textFrom: aToken to: anotherToken of: aRecognizer [

	^ (anotherToken isNil or: [ anotherToken index < aToken index ])
		  ifTrue: [ '' ]
		  ifFalse: [ aRecognizer tokens textFrom: aToken to: anotherToken ]
]

{ #category : 'printing' }
AntlrDescriptorRun >> textOf: anObject [
	"Answer what Java makes of a value when it prints it."

	anObject ifNil: [ ^ 'null' ].
	anObject isString ifTrue: [ ^ anObject ].
	anObject isCollection ifFalse: [ ^ anObject printString ].
	^ String streamContents: [ :stream |
			  stream << '['.
			  anObject do: [ :each | stream << (self textOf: each) ] separatedBy: [ stream << ', ' ].
			  stream << ']' ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> textOf: aParser at: anInteger [

	^ (aParser tokens visibleAt: aParser tokens position + anInteger - 1) text
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> textOf: aTarget from: aRecognizer [
	"The text of a node has the hidden tokens too."

	^ (aTarget isKindOf: AntlrToken)
		  ifTrue: [ aTarget text ]
		  ifFalse: [ self textFrom: aTarget start to: aTarget stop of: aRecognizer ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> value: aName in: aNode from: aRecognizer [
	"Answer what $aName stands for: something that every rule has, an attribute or a label, or the last thing that was matched for a rule or a token of this name."

	aName = 'ctx' ifTrue: [ ^ aNode ].
	aName = 'text' ifTrue: [ ^ self textFrom: aNode start to: aRecognizer tokens previous of: aRecognizer ].
	(aNode at: aName) ifNotNil: [ :value | ^ value ].
	^ (aNode childrenNamed: aName)
		  ifNotEmpty: [ :nodes | nodes last ]
		  ifEmpty: [ (aNode tokensNamed: aName) ifNotEmpty: [ :tokens | tokens last ] ifEmpty: [ nil ] ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> value: anAttribute of: aName in: aNode from: aRecognizer [
	"Answer what $aName.anAttribute stands for."

	| target |
	target := self value: aName in: aNode from: aRecognizer.
	target ifNil: [ ^ nil ].
	^ anAttribute
		  caseOf: {
				  ([ 'ctx' ] -> [ target ]).
				  ([ 'int' ] -> [ target text asInteger ]).
				  ([ 'stop' ] -> [ target stop ]).
				  ([ 'text' ] -> [ self textOf: target from: aRecognizer ]) }
		  otherwise: [ target at: anAttribute ]
]

{ #category : 'code of the grammars' }
AntlrDescriptorRun >> walk: aNode [

	listener walk: aNode
]

{ #category : 'printing' }
AntlrDescriptorRun >> write: anObject [

	output << (self textOf: anObject)
]

{ #category : 'printing' }
AntlrDescriptorRun >> writeLine: anObject [

	self write: anObject.
	output lf
]
