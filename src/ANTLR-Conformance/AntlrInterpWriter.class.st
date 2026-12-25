"
I write a compiled grammar as the .interp file that the ANTLR tool writes for it, with the names and the numbers of its network.

	AntlrInterpWriter new textOf: aCompiledGrammar
"
Class {
	#name : 'AntlrInterpWriter',
	#superclass : 'Object',
	#category : 'ANTLR-Conformance-Networks',
	#package : 'ANTLR-Conformance',
	#tag : 'Networks'
}

{ #category : 'writing' }
AntlrInterpWriter >> channelNamesOf: aCompiledLexer [
	"The tool leaves two empty places for the channels that every lexer has, which it writes already."

	^ #( 'DEFAULT_TOKEN_CHANNEL' 'HIDDEN' ) , (aCompiledLexer channelNames
		   ifEmpty: [ #(  ) ]
		   ifNotEmpty: [ :names | #( 'null' 'null' ) , names ])
]

{ #category : 'writing' }
AntlrInterpWriter >> textOf: aCompiledGrammar [

	^ String streamContents: [ :stream | self write: aCompiledGrammar on: stream ]
]

{ #category : 'writing' }
AntlrInterpWriter >> write: aCompiledGrammar on: aStream [

	| network literals types |
	network := aCompiledGrammar network.
	literals := Dictionary new.
	aCompiledGrammar tokenTable literalsDo: [ :literal :type | literals at: type put: literal ].
	types := 0 to: network maxTokenType.
	self write: (types collect: [ :each | literals at: each ifAbsent: [ 'null' ] ]) under: 'token literal names' on: aStream.
	self
		write: (types collect: [ :each | (aCompiledGrammar vocabulary symbolicNameAt: each) ifNil: [ 'null' ] ])
		under: 'token symbolic names'
		on: aStream.
	self write: (aCompiledGrammar rules collect: [ :each | each name ]) under: 'rule names' on: aStream.
	network isLexer
		ifTrue: [
				self write: (self channelNamesOf: aCompiledGrammar) under: 'channel names' on: aStream.
				self write: aCompiledGrammar modeNames under: 'mode names' on: aStream ]
		ifFalse: [ aStream lf ].
	aStream << 'atn:'; lf.
	aStream nextPut: $[.
	(AntlrNetworkSerializer new serialize: network) do: [ :each | aStream print: each ] separatedBy: [ aStream << ', ' ].
	aStream nextPut: $]
]

{ #category : 'writing' }
AntlrInterpWriter >> write: aCollection under: aTitle on: aStream [

	aStream
		<< aTitle;
		<< ':';
		lf.
	aCollection do: [ :each |
			aStream
				<< each;
				lf ].
	aStream lf
]
