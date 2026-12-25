"
I am what came out of one example file: the errors, the tokens and the tree as text, or a failure. The script ParseExamples.java writes the results of the Java parsers. I read them.
"
Class {
	#name : 'AntlrExampleResult',
	#superclass : 'Object',
	#instVars : [
		'errors',
		'tokens',
		'tree',
		'milliseconds',
		'failure'
	],
	#category : 'ANTLR-Conformance-Examples',
	#package : 'ANTLR-Conformance',
	#tag : 'Examples'
}

{ #category : 'instance creation' }
AntlrExampleResult class >> lineOf: aToken [
	"The script writes the type, the channel, the places from 0, the line and the column."

	^ String streamContents: [ :stream |
			  stream
				  print: aToken type;
				  space;
				  print: aToken channel;
				  space;
				  print: aToken start - 1;
				  space;
				  print: aToken stop - 1;
				  space;
				  print: aToken line;
				  space;
				  print: aToken column ]
]

{ #category : 'instance creation' }
AntlrExampleResult class >> lineOfError: anError [

	^ (anError printString copyReplaceAll: String lf with: '\n') copyReplaceAll: String cr with: '\r'
]

{ #category : 'instance creation' }
AntlrExampleResult class >> readFrom: aFileReference [

	^ self new
		  readLines: (aFileReference readStreamDo: [ :stream | stream upToEnd ]) lines;
		  yourself
]

{ #category : 'reading' }
AntlrExampleResult >> countIn: aLine [

	^ (aLine copyAfter: $:) trimBoth asInteger
]

{ #category : 'comparing' }
AntlrExampleResult >> differenceIn: aString between: lines and: otherLines [

	| index |
	index := (1 to: (lines size min: otherLines size))
		         detect: [ :each | (lines at: each) ~= (otherLines at: each) ]
		         ifNone: [ (lines size min: otherLines size) + 1 ].
	^ {
		  aString.
		  (lines at: index ifAbsent: [ 'nothing' ]).
		  (otherLines at: index ifAbsent: [ 'nothing' ]) }
]

{ #category : 'comparing' }
AntlrExampleResult >> differenceInTree: aString [

	| index |
	index := (1 to: (tree size min: aString size))
		         detect: [ :each | (tree at: each) ~= (aString at: each) ]
		         ifNone: [ (tree size min: aString size) + 1 ].
	^ {
		  'tree'.
		  (self pieceOf: tree at: index).
		  (self pieceOf: aString at: index) }
]

{ #category : 'comparing' }
AntlrExampleResult >> differenceTo: anotherResult [
	"Answer what differs first with the two values, or nil. I am the result that is expected."

	tokens = anotherResult tokens ifFalse: [ ^ self differenceIn: 'tokens' between: tokens and: anotherResult tokens ].
	errors = anotherResult errors ifFalse: [ ^ self differenceIn: 'errors' between: errors and: anotherResult errors ].
	tree = anotherResult tree ifFalse: [ ^ self differenceInTree: anotherResult tree ].
	^ nil
]

{ #category : 'accessing' }
AntlrExampleResult >> errors [

	^ errors
]

{ #category : 'accessing' }
AntlrExampleResult >> errors: anObject [

	errors := anObject
]

{ #category : 'accessing' }
AntlrExampleResult >> failure [

	^ failure
]

{ #category : 'accessing' }
AntlrExampleResult >> milliseconds [

	^ milliseconds
]

{ #category : 'initialization' }
AntlrExampleResult >> parser: aParser tree: aTree [

	errors := aParser errors collect: [ :each | self class lineOfError: each ] as: Array.
	tokens := aParser tokens all collect: [ :each | self class lineOf: each ] as: Array.
	tree := aTree asTreeString
]

{ #category : 'comparing' }
AntlrExampleResult >> pieceOf: aString at: anIndex [

	^ aString copyFrom: (anIndex - 60 max: 1) to: (anIndex + 60 min: aString size)
]

{ #category : 'reading' }
AntlrExampleResult >> readLines: lines [

	| place |
	(lines first beginsWith: 'time: ') ifFalse: [ ^ failure := lines first ].
	milliseconds := (lines first allButFirst: 6) asInteger.
	place := 2 + (self countIn: (lines at: 2)).
	errors := (lines copyFrom: 3 to: place) asArray.
	tokens := (lines copyFrom: place + 2 to: place + 1 + (self countIn: (lines at: place + 1))) asArray.
	tree := lines at: place + 3 + tokens size ifAbsent: [ '' ]
]

{ #category : 'accessing' }
AntlrExampleResult >> tokens [

	^ tokens
]

{ #category : 'accessing' }
AntlrExampleResult >> tree [

	^ tree
]

{ #category : 'accessing' }
AntlrExampleResult >> tree: anObject [

	tree := anObject
]
