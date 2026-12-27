Class {
	#name : 'AntlrUnicodeTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Grammar',
	#package : 'ANTLR-Tests',
	#tag : 'Grammar'
}

{ #category : 'tests' }
AntlrUnicodeTest >> testCases [
	"As Java converts them: the dotted capital I becomes i."

	self assert: (AntlrUnicode lowercaseOf: $A asInteger) equals: $a asInteger.
	self assert: (AntlrUnicode uppercaseOf: 16rE9) equals: 16rC9.
	self assert: (AntlrUnicode lowercaseOf: 16r130) equals: $i asInteger.
	self assert: (AntlrUnicode uppercaseOf: $1 asInteger) equals: $1 asInteger
]

{ #category : 'tests' }
AntlrUnicodeTest >> testNameBeforeAlias [
	"The ANTLR tool has a list of its own for this name, and the one of Unicode for its alias."

	self assert: (AntlrUnicode charactersOf: 'Extended_Pictographic') size equals: 2744.
	self assert: (AntlrUnicode charactersOf: 'ExtPict') size equals: 3537
]

{ #category : 'tests' }
AntlrUnicodeTest >> testNamesAreRelaxed [

	#( 'script=greek' 'Greek' 'GREK' ) do: [ :each |
		self assert: (AntlrUnicode charactersOf: each) equals: (AntlrUnicode charactersOf: 'Script=Greek') ]
]

{ #category : 'tests' }
AntlrUnicodeTest >> testSizes [
	"The sizes are those of the ANTLR 4.13.2 tool."

	self assert: (AntlrUnicode charactersOf: 'Greek') size equals: 518.
	self assert: (AntlrUnicode charactersOf: 'Lu') size equals: 1831.
	self assert: (AntlrUnicode charactersOf: 'InGreek_and_Coptic') size equals: 144.
	self assert: (AntlrUnicode charactersOf: 'Emoji') size equals: 1424
]

{ #category : 'tests' }
AntlrUnicodeTest >> testUnknownName [

	self assert: (AntlrUnicode charactersOf: 'Nothing') isNil
]
