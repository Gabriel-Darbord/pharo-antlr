"
I fill in a text with templates, such as {<Text():writeln()>}. I read what the test suite needs of the language of StringTemplate: a call with arguments, a chain of calls with a colon, strings, texts in braces, and comments.

	(AntlrTemplate on: 'a <True()> b' with: AntlrPharoTemplates new) render

Internal representation
	stream: on the text
	templates: knows what each name stands for
"
Class {
	#name : 'AntlrTemplate',
	#superclass : 'Object',
	#instVars : [
		'stream',
		'templates'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'instance creation' }
AntlrTemplate class >> on: aString with: templates [

	^ self new
		  on: aString with: templates;
		  yourself
]

{ #category : 'reading' }
AntlrTemplate >> argument [
	"An argument can have a name before it. The place is enough to know which one it is."

	| position |
	position := stream position.
	(stream peek isLetter and: [
			 self name.
			 stream peekFor: $= ]) ifFalse: [ stream position: position ].
	^ self expression
]

{ #category : 'reading' }
AntlrTemplate >> arguments [

	| arguments |
	self expect: $(.
	arguments := OrderedCollection new.
	[
		stream skipSeparators.
		stream peekFor: $) ] whileFalse: [
			arguments add: self argument.
			stream skipSeparators.
			stream peekFor: $, ].
	^ arguments asArray
]

{ #category : 'reading' }
AntlrTemplate >> expect: aCharacter [

	stream skipSeparators.
	(stream peekFor: aCharacter) ifFalse: [
			self error: ('{1} expected at {2}' format: {
						 aCharacter.
						 stream position }) ]
]

{ #category : 'reading' }
AntlrTemplate >> expression [
	"A colon gives the value before it to the next template, as its first argument."

	| value |
	value := self primary.
	[
		stream skipSeparators.
		stream peekFor: $: ] whileTrue: [ value := templates render: self name with: { value } , self arguments ].
	^ value
]

{ #category : 'reading' }
AntlrTemplate >> name [

	stream skipSeparators.
	^ String streamContents: [ :name |
		  [ stream atEnd not and: [ stream peek isAlphaNumeric or: [ stream peek = $_ ] ] ] whileTrue: [ name nextPut: stream next ] ]
]

{ #category : 'reading' }
AntlrTemplate >> on: aString with: someTemplates [

	stream := aString readStream.
	templates := someTemplates
]

{ #category : 'reading' }
AntlrTemplate >> primary [

	stream skipSeparators.
	(stream peekFor: $") ifTrue: [ ^ self string ].
	(stream peekFor: ${) ifTrue: [ ^ self textUpTo: $} ].
	^ templates render: self name with: self arguments
]

{ #category : 'reading' }
AntlrTemplate >> render [
	"Answer the text with all templates filled in."

	^ self textUpTo: nil
]

{ #category : 'reading' }
AntlrTemplate >> string [

	^ String streamContents: [ :text |
			  | each |
			  [ (each := stream next) = $" ] whileFalse: [
					  text nextPut: (each = $\
							   ifTrue: [ stream next ]
							   ifFalse: [ each ]) ] ]
]

{ #category : 'reading' }
AntlrTemplate >> tag [
	"Answer what stands for a tag. A comment is empty."

	| value |
	(stream peekFor: $!) ifTrue: [
			stream upToAll: '!>'.
			^ '' ].
	value := self expression.
	self expect: $>.
	^ value
]

{ #category : 'reading' }
AntlrTemplate >> textUpTo: aCharacter [
	"Read text until aCharacter, or until the end. A backslash protects the characters that mean something here."

	^ String streamContents: [ :text |
			  | each |
			  [ stream atEnd or: [ (each := stream next) = aCharacter ] ] whileFalse: [
					  each
						  caseOf: {
								  ([ $\ ] -> [
									   text nextPut: (('\<}' includes: stream peek)
											    ifTrue: [ stream next ]
											    ifFalse: [ each ]) ]).
								  ([ $< ] -> [ text << self tag ]) }
						  otherwise: [ text nextPut: each ] ] ]
]
