"
I put characters into classes. A lexer never tells two characters of one class apart, so it keeps one answer for a class and not one for each character. That works in the same way for all of Unicode.

	(AntlrCharacterClasses for: aLexerNetwork) classOf: $a asInteger

The first class is the end of the source.

Internal representation
	bounds: the first code point of each interval, in order
	classes: the class of each interval
	representatives: one code point of each class, by class
	pages: for each 256 code points an Array of their classes, or nil until it is needed
"
Class {
	#name : 'AntlrCharacterClasses',
	#superclass : 'Object',
	#instVars : [
		'bounds',
		'classes',
		'representatives',
		'pages'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'instance creation' }
AntlrCharacterClasses class >> for: aNetwork [

	^ self new network: aNetwork
]

{ #category : 'accessing' }
AntlrCharacterClasses >> classOf: aCodePoint [

	^ (self pageAt: aCodePoint // 256 + 1) at: aCodePoint \\ 256 + 1
]

{ #category : 'private' }
AntlrCharacterClasses >> intervalOf: aCodePoint [

	| low high |
	low := 1.
	high := bounds size.
	[ high - low > 1 ] whileTrue: [
			| middle |
			middle := low + high // 2.
			(bounds at: middle) <= aCodePoint
				ifTrue: [ low := middle ]
				ifFalse: [ high := middle ] ].
	^ low
]

{ #category : 'initialization' }
AntlrCharacterClasses >> network: aNetwork [

	self split: (self setsOf: aNetwork)
]

{ #category : 'private' }
AntlrCharacterClasses >> newPageFrom: aCodePoint [

	| index |
	index := self intervalOf: aCodePoint.
	^ (aCodePoint to: aCodePoint + 255) asArray collect: [ :each |
			  (bounds at: index + 1) <= each ifTrue: [ index := index + 1 ].
			  classes at: index ]
]

{ #category : 'private' }
AntlrCharacterClasses >> numberClasses [
	"Number the classes from 2: the first one is the end of the source."

	| numbers |
	numbers := Dictionary new.
	representatives := OrderedCollection with: -1.
	classes := classes withIndexCollect: [ :each :index |
			           numbers at: each ifAbsentPut: [
					           representatives add: (bounds at: index).
					           representatives size ] ].
	representatives := representatives asArray
]

{ #category : 'accessing' }
AntlrCharacterClasses >> pageAt: anIndex [

	^ (pages at: anIndex) ifNil: [ pages at: anIndex put: (self newPageFrom: (anIndex - 1) * 256) ]
]

{ #category : 'accessing' }
AntlrCharacterClasses >> representativeOf: aClass [
	"Answer a code point of the class, or -1 for the end of the source."

	^ representatives at: aClass
]

{ #category : 'private' }
AntlrCharacterClasses >> separate: aSet at: places from: aNumber [
	"Give new numbers to the intervals in aSet, one for each number they had. Answer the last number used."

	| renamed last |
	renamed := Dictionary new.
	last := aNumber.
	aSet intervalsDo: [ :from :to |
			to >= 0 ifTrue: [
					(places at: (from max: 0)) to: (places at: to + 1) - 1 do: [ :index |
					classes at: index put: (renamed at: (classes at: index) ifAbsentPut: [ last := last + 1 ]) ] ] ].
	^ last
]

{ #category : 'private' }
AntlrCharacterClasses >> setsOf: aNetwork [
	"Answer the sets of characters of the transitions, each one once."

	| sets |
	sets := Set new.
	aNetwork states do: [ :state | state transitions do: [ :each | each labelSet ifNotNil: [ :set | sets add: set ] ] ].
	^ sets
]

{ #category : 'accessing' }
AntlrCharacterClasses >> size [

	^ representatives size
]

{ #category : 'private' }
AntlrCharacterClasses >> split: sets [
	"Cut the code points where a set begins or ends. Two intervals are in one class when each set has both or none."

	| places numbers |
	places := Set withAll: #( 0 16r110000 ).
	sets do: [ :set |
			set intervalsDo: [ :from :to |
					from >= 0 ifTrue: [ places add: from ].
					to >= 0 ifTrue: [ places add: to + 1 ] ] ].
	bounds := places asArray sort.
	places := Dictionary new.
	bounds doWithIndex: [ :each :index | places at: each put: index ].
	classes := Array new: bounds size - 1 withAll: 1.
	numbers := 1.
	sets do: [ :set | numbers := self separate: set at: places from: numbers ].
	self numberClasses.
	pages := Array new: 16r1100
]
