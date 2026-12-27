Class {
	#name : 'AntlrEscapesTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Grammar',
	#package : 'ANTLR-Tests',
	#tag : 'Grammar'
}

{ #category : 'tests' }
AntlrEscapesTest >> testCodePoints [

	self assert: (AntlrEscapes codePointsOf: '''a\n\''\\\u00e9''') equals: {
			$a asInteger.
			10.
			$' asInteger.
			$\ asInteger.
			16rE9 }
]

{ #category : 'tests' }
AntlrEscapesTest >> testCodePointsBeyondTheFirstPlane [
	"The two last ones write the character as two escape sequences and as one."

	self
		assert: (AntlrEscapes codePointsOf:
				 (String streamContents: [ :stream |
					  stream << '''' << (String with: (Character value: 16r1F600)) << '\uD83D\uDE00\u{1F600}''' ]))
		equals: #( 16r1F600 16r1F600 16r1F600 )
]

{ #category : 'tests' }
AntlrEscapesTest >> testDisplayForm [
	"As the messages of a parser show a literal."

	self assert: (AntlrEscapes displayFormOf: '''\\''') equals: '''\'''
]

{ #category : 'tests' }
AntlrEscapesTest >> testWrongEscape [

	self assert: (AntlrEscapes codePointsOf: '''\q''') isNil
]
