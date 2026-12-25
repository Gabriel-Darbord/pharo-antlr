"
I am a test of the runtime test suite of ANTLR: a grammar, an input, and what a parser must print for it.

	AntlrDescriptor fromFile: 'descriptors/LexerExec/CharSet.txt' asFileReference

Internal representation
	group: the name of the folder
	name: the name of the file
	type: Lexer, Parser, CompositeLexer or CompositeParser
	grammar: the text of the grammar, with templates for the code in it
	slaveGrammars: the texts of the grammars that it imports
	startRule: the rule to begin with
	input: the text to read
	output: what the run prints
	errors: the messages, one in each line
	flags: how to run it
"
Class {
	#name : 'AntlrDescriptor',
	#superclass : 'Object',
	#instVars : [
		'group',
		'name',
		'type',
		'grammar',
		'slaveGrammars',
		'startRule',
		'input',
		'output',
		'errors',
		'flags'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'instance creation' }
AntlrDescriptor class >> fromFile: aFile [

	^ self new
		  group: aFile parent basename;
		  name: aFile basenameWithoutExtension;
		  readFrom: aFile contents;
		  yourself
]

{ #category : 'accessing' }
AntlrDescriptor >> errors [

	^ errors
]

{ #category : 'accessing' }
AntlrDescriptor >> grammar [

	^ grammar
]

{ #category : 'accessing' }
AntlrDescriptor >> group: aString [

	group := aString
]

{ #category : 'testing' }
AntlrDescriptor >> hasFlag: aString [

	^ flags includes: aString
]

{ #category : 'initialization' }
AntlrDescriptor >> initialize [

	super initialize.
	slaveGrammars := OrderedCollection new.
	input := output := errors := ''.
	flags := #(  )
]

{ #category : 'accessing' }
AntlrDescriptor >> input [

	^ input
]

{ #category : 'testing' }
AntlrDescriptor >> isForLexer [

	^ type endsWith: 'Lexer'
]

{ #category : 'accessing' }
AntlrDescriptor >> name: aString [

	name := aString
]

{ #category : 'accessing' }
AntlrDescriptor >> nameOf: aGrammarText [
	"Answer the name in the first line of a grammar."

	^ (aGrammarText lines first copyUpTo: $;) substrings last
]

{ #category : 'accessing' }
AntlrDescriptor >> output [

	^ output
]

{ #category : 'accessing' }
AntlrDescriptor >> path [

	^ group , '/' , name
]

{ #category : 'printing' }
AntlrDescriptor >> printOn: aStream [

	super printOn: aStream.
	aStream << ' ' << self path
]

{ #category : 'reading' }
AntlrDescriptor >> readFrom: aString [
	"A section begins with its name between brackets in a line. The value goes on until the next section."

	| section lines |
	aString lines do: [ :line |
			(self sectionIn: line)
				ifNil: [
						lines ifNotNil: [
								lines
									<< line;
									lf ] ]
				ifNotNil: [ :next |
						section ifNotNil: [ self section: section put: lines contents ].
						section := next.
						lines := WriteStream on: String new ] ].
	section ifNotNil: [ self section: section put: lines contents ]
]

{ #category : 'reading' }
AntlrDescriptor >> section: aName put: aString [
	"The section skip names other targets. Pharo runs all tests."

	| value |
	value := self valueOf: aString.
	aName
		caseOf: {
				([ 'type' ] -> [ type := value ]).
				([ 'grammar' ] -> [ grammar := value ]).
				([ 'slaveGrammar' ] -> [ slaveGrammars add: value ]).
				([ 'start' ] -> [ startRule := value ]).
				([ 'input' ] -> [ input := value ]).
				([ 'output' ] -> [ output := value ]).
				([ 'errors' ] -> [ errors := value ]).
				([ 'flags' ] -> [ flags := value lines ]) }
		otherwise: [ ]
]

{ #category : 'reading' }
AntlrDescriptor >> sectionIn: aLine [
	"Answer the name of the section that begins in this line, or nil."

	| section |
	((aLine beginsWith: '[') and: [ aLine endsWith: ']' ]) ifFalse: [ ^ nil ].
	section := aLine copyFrom: 2 to: aLine size - 1.
	^ (#( 'notes' 'type' 'grammar' 'slaveGrammar' 'start' 'input' 'output' 'errors' 'flags' 'skip' ) includes: section) ifTrue: [
		  section ]
]

{ #category : 'accessing' }
AntlrDescriptor >> slaveGrammars [

	^ slaveGrammars
]

{ #category : 'accessing' }
AntlrDescriptor >> startRule [

	^ startRule
]

{ #category : 'reading' }
AntlrDescriptor >> valueOf: aString [
	"Three double quotes keep the spaces around a value. Else a value of several lines ends with a new line."

	| value |
	value := aString trimBoth.
	(value beginsWith: '"""') ifTrue: [ ^ value copyReplaceAll: '"""' with: '' ].
	^ (value includes: Character lf)
		  ifTrue: [ value , String lf ]
		  ifFalse: [ value ]
]
