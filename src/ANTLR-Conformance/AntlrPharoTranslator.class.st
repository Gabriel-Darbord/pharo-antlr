"
I make Pharo code from the code in a grammar of the test suite, after the templates are filled in. I translate what all targets write in the same way: strings between double quotes, attributes such as $x.text, assignments such as $v = 3, and the semicolon at the end.

	AntlrPharoTranslator new translate: '$v = $INT.int;'

Internal representation
	stream: on the code to translate
	output: the Pharo code
	isAssigning: whether an assignment began in this statement
"
Class {
	#name : 'AntlrPharoTranslator',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'output',
		'isAssigning'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'translating' }
AntlrPharoTranslator >> endStatement [

	isAssigning ifTrue: [ output << ')' ].
	isAssigning := false
]

{ #category : 'translating' }
AntlrPharoTranslator >> name [

	^ String streamContents: [ :name |
		  [ stream atEnd not and: [ stream peek isAlphaNumeric or: [ stream peek = $_ ] ] ] whileTrue: [ name nextPut: stream next ] ]
]

{ #category : 'translating' }
AntlrPharoTranslator >> peekMatches: aBlock and: anotherBlock [
	"Answer whether the next two characters are such ones."

	| position first second |
	position := stream position.
	first := stream next.
	second := stream next.
	stream position: position.
	^ first isNotNil and: [ second isNotNil and: [ (aBlock value: first) and: [ anotherBlock value: second ] ] ]
]

{ #category : 'translating' }
AntlrPharoTranslator >> translate: aString [

	stream := aString readStream.
	isAssigning := false.
	^ String streamContents: [ :code |
			  output := code.
			  [ stream atEnd ] whileFalse: [ self translateNext ].
			  self endStatement ]
]

{ #category : 'translating' }
AntlrPharoTranslator >> translateAttribute [
	"$x = value sets an attribute, and $x.y and $x get one."

	| name |
	name := self name.
	(self peekMatches: [ :each | each = $. ] and: [ :each | each isLetter ]) ifTrue: [
			stream next.
			output << ('(self value: ''{1}'' of: ''{2}'' in: node from: recognizer)' format: {
					 self name.
					 name }).
			^ self ].
	stream skipSeparators.
	(self peekMatches: [ :each | each = $= ] and: [ :each | each ~= $= ]) ifTrue: [
			stream next.
			isAssigning := true.
			output << ('node at: ''{1}'' put: (' format: { name }).
			^ self ].
	output << ('(self value: ''{1}'' in: node from: recognizer) ' format: { name })
]

{ #category : 'translating' }
AntlrPharoTranslator >> translateNext [

	| each |
	each := stream next.
	each
		caseOf: {
				([ $' ] -> [ output << $' << (stream upTo: $') << $' ]).
				([ $" ] -> [ self translateString ]).
				([ $$ ] -> [ self translateAttribute ]).
				([ $; ] -> [
					 self endStatement.
					 output << '.' ]) }
		otherwise: [ output nextPut: each ]
]

{ #category : 'translating' }
AntlrPharoTranslator >> translateString [

	output nextPut: $'.
	output << ((stream upTo: $") copyReplaceAll: '''' with: '''''').
	output nextPut: $'
]
