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
AntlrExampleResult >> failure: anObject [

	failure := anObject
]

{ #category : 'accessing' }
AntlrExampleResult >> milliseconds [

	^ milliseconds
]

{ #category : 'accessing' }
AntlrExampleResult >> milliseconds: anObject [

	milliseconds := anObject
]

{ #category : 'reading' }
AntlrExampleResult >> readLines: lines [

	| place |
	(lines first beginsWith: 'time: ') ifFalse: [ ^ failure := lines first ].
	milliseconds := (lines first allButFirst: 6) asInteger.
	place := 2 + (self countIn: (lines at: 2)).
	errors := lines copyFrom: 3 to: place.
	tokens := lines copyFrom: place + 2 to: place + 1 + (self countIn: (lines at: place + 1)).
	tree := lines at: place + 3 + tokens size ifAbsent: [ '' ]
]

{ #category : 'accessing' }
AntlrExampleResult >> tokens [

	^ tokens
]

{ #category : 'accessing' }
AntlrExampleResult >> tokens: anObject [

	tokens := anObject
]

{ #category : 'accessing' }
AntlrExampleResult >> tree [

	^ tree
]

{ #category : 'accessing' }
AntlrExampleResult >> tree: anObject [

	tree := anObject
]
