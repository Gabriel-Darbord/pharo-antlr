"
I am a rule of a parser that is ready to run.

Internal representation
	name: my name in the grammar
	index: my number, from 0
	startState: the number of my first state in the network
	body: the step that does my work
	isLeftRecursive: whether I call myself first. Then I run as a loop over my operators.
	labels: whether a label stands for a list, by its name
	argumentNames: the names of my arguments
	beginning, ending, handler, final: the blocks for the code around me, or nil
	nodeClass: the class of my nodes, AntlrRuleTree or a subclass
	vocabulary: the names of the tokens
"
Class {
	#name : 'AntlrParserRule',
	#superclass : 'Object',
	#instVars : [
		'name',
		'index',
		'startState',
		'body',
		'isLeftRecursive',
		'labels',
		'argumentNames',
		'beginning',
		'ending',
		'handler',
		'final',
		'vocabulary',
		'nodeClass'
	],
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
AntlrParserRule >> argumentNames [

	^ argumentNames
]

{ #category : 'accessing' }
AntlrParserRule >> argumentNames: anObject [

	argumentNames := anObject
]

{ #category : 'accessing' }
AntlrParserRule >> beginning [

	^ beginning
]

{ #category : 'accessing' }
AntlrParserRule >> beginning: anObject [

	beginning := anObject
]

{ #category : 'accessing' }
AntlrParserRule >> body [

	^ body
]

{ #category : 'accessing' }
AntlrParserRule >> body: anObject [

	body := anObject
]

{ #category : 'accessing' }
AntlrParserRule >> ending [

	^ ending
]

{ #category : 'accessing' }
AntlrParserRule >> ending: anObject [

	ending := anObject
]

{ #category : 'accessing' }
AntlrParserRule >> final [

	^ final
]

{ #category : 'accessing' }
AntlrParserRule >> final: anObject [

	final := anObject
]

{ #category : 'running' }
AntlrParserRule >> handle: anError by: aParser [

	aParser context error: anError.
	handler ifNotNil: [ ^ handler cull: aParser cull: aParser context cull: anError ].
	aParser recovery
		report: anError;
		recoverFrom: anError
]

{ #category : 'accessing' }
AntlrParserRule >> handler [

	^ handler
]

{ #category : 'accessing' }
AntlrParserRule >> handler: anObject [

	handler := anObject
]

{ #category : 'accessing' }
AntlrParserRule >> index [

	^ index
]

{ #category : 'accessing' }
AntlrParserRule >> index: anObject [

	index := anObject
]

{ #category : 'initialization' }
AntlrParserRule >> initialize [

	super initialize.
	isLeftRecursive := false.
	labels := Dictionary new.
	argumentNames := #(  ).
	nodeClass := AntlrRuleTree
]

{ #category : 'accessing' }
AntlrParserRule >> isLeftRecursive [

	^ isLeftRecursive
]

{ #category : 'accessing' }
AntlrParserRule >> isLeftRecursive: anObject [

	isLeftRecursive := anObject
]

{ #category : 'testing' }
AntlrParserRule >> isListLabel: aName [

	^ labels at: aName ifAbsent: [ false ]
]

{ #category : 'accessing' }
AntlrParserRule >> labels [

	^ labels
]

{ #category : 'accessing' }
AntlrParserRule >> name [

	^ name
]

{ #category : 'accessing' }
AntlrParserRule >> name: anObject [

	name := anObject
]

{ #category : 'running' }
AntlrParserRule >> newNode [

	^ nodeClass new
		  rule: self;
		  yourself
]

{ #category : 'accessing' }
AntlrParserRule >> nodeClass: aClass [

	nodeClass := aClass
]

{ #category : 'printing' }
AntlrParserRule >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << name
]

{ #category : 'running' }
AntlrParserRule >> runBodyOn: aParser [
	"The error is handled after the body has ended, not inside it, so that the stack does not grow."

	| error |
	error := [
		         body runOn: aParser.
		         aParser context stop: aParser tokens previous.
		         ending ifNotNil: [ ending cull: aParser cull: aParser context ].
		         nil ]
		         on: AntlrRecognitionError
		         do: [ :signaled | signaled ].
	error ifNotNil: [ self handle: error by: aParser ]
]

{ #category : 'running' }
AntlrParserRule >> runOn: aParser precedence: aPrecedence with: values [
	"Answer my node. An error ends me, but not the rule that called me."

	| node caller |
	caller := aParser context.
	node := self newNode
		        parent: caller;
		        invokingState: aParser state;
		        yourself.
	values ifNotNil: [ argumentNames with: values do: [ :argument :value | node at: argument put: value ] ].
	aParser state: startState.
	isLeftRecursive
		ifTrue: [ aParser beginOperatorsOf: node precedence: aPrecedence ]
		ifFalse: [ aParser enterRule: node ].
	beginning ifNotNil: [ beginning cull: aParser cull: node ].
	self runBodyOn: aParser.
	final ifNotNil: [ final cull: aParser cull: aParser context ].
	isLeftRecursive ifTrue: [ ^ aParser endOperatorsIn: caller ].
	aParser exitRule.
	^ node
]

{ #category : 'accessing' }
AntlrParserRule >> startState [

	^ startState
]

{ #category : 'accessing' }
AntlrParserRule >> startState: anObject [

	startState := anObject
]

{ #category : 'accessing' }
AntlrParserRule >> typeNamed: aTokenName [

	^ vocabulary typeNamed: aTokenName
]

{ #category : 'accessing' }
AntlrParserRule >> vocabulary [

	^ vocabulary
]

{ #category : 'accessing' }
AntlrParserRule >> vocabulary: anObject [

	vocabulary := anObject
]
