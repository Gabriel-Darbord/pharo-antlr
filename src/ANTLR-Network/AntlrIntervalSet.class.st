"
I am a set of integers, kept as sorted intervals that neither touch nor overlap.
The integers are code points when I label a transition of a lexer, and token types when I label one of a parser. The number -1 stands for the end of the input.

	(AntlrIntervalSet from: $a codePoint to: $z codePoint) includes: $k codePoint. """"true""""

	AntlrIntervalSet new
		add: 1;
		add: 2;
		add: 9;
		printString. """"{1..2, 9}""""

Internal representation
	bounds: an Array holding the first and the last integer of each interval, one after the other
"
Class {
	#name : 'AntlrIntervalSet',
	#superclass : 'Object',
	#instVars : [
		'bounds'
	],
	#category : 'ANTLR-Network-Network',
	#package : 'ANTLR-Network',
	#tag : 'Network'
}

{ #category : 'instance creation' }
AntlrIntervalSet class >> bounds: anArray [
	"anArray holds the first and the last integer of each interval, sorted, with a gap between two intervals."

	^ self new
		  bounds: anArray;
		  yourself
]

{ #category : 'instance creation' }
AntlrIntervalSet class >> from: anInteger to: anotherInteger [

	^ self new
		  addFrom: anInteger to: anotherInteger;
		  yourself
]

{ #category : 'instance creation' }
AntlrIntervalSet class >> with: anInteger [

	^ self from: anInteger to: anInteger
]

{ #category : 'instance creation' }
AntlrIntervalSet class >> withAll: aCollection [

	| set |
	set := self new.
	aCollection do: [ :each | set add: each ].
	^ set
]

{ #category : 'comparing' }
AntlrIntervalSet >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self species = anObject species and: [ bounds = anObject bounds ]
]

{ #category : 'adding' }
AntlrIntervalSet >> add: anInteger [

	self addFrom: anInteger to: anInteger.
	^ anInteger
]

{ #category : 'adding' }
AntlrIntervalSet >> addAll: anIntervalSet [

	anIntervalSet intervalsDo: [ :first :last | self addFrom: first to: last ].
	^ anIntervalSet
]

{ #category : 'adding' }
AntlrIntervalSet >> addFrom: first to: last [
	"Merge the interval with those it touches. An interval that ends before it begins is empty."

	| newFirst newLast before after |
	last < first ifTrue: [ ^ self ].
	(bounds isNotEmpty and: [ bounds last + 1 < first ]) ifTrue: [
			bounds := bounds , {
				          first.
				          last }.
			^ self ].
	newFirst := first.
	newLast := last.
	before := 0.
	[ before < bounds size and: [ (bounds at: before + 2) + 1 < first ] ] whileTrue: [ before := before + 2 ].
	after := before + 1.
	[ after < bounds size and: [ (bounds at: after) <= (last + 1) ] ] whileTrue: [
			newFirst := newFirst min: (bounds at: after).
			newLast := newLast max: (bounds at: after + 1).
			after := after + 2 ].
	bounds := (bounds first: before) , {
		          newFirst.
		          newLast } , (bounds allButFirst: after - 1)
]

{ #category : 'converting' }
AntlrIntervalSet >> asArray [

	^ Array streamContents: [ :stream | self do: [ :each | stream nextPut: each ] ]
]

{ #category : 'private' }
AntlrIntervalSet >> bounds [

	^ bounds
]

{ #category : 'private' }
AntlrIntervalSet >> bounds: anArray [

	bounds := anArray
]

{ #category : 'operations' }
AntlrIntervalSet >> complementFrom: first to: last [
	"Answer the integers between first and last that I do not have."

	| result next |
	result := self class new.
	next := first.
	self intervalsDo: [ :from :to |
			result addFrom: next to: (from - 1 min: last).
			next := next max: to + 1 ].
	result addFrom: next to: last.
	^ result
]

{ #category : 'enumerating' }
AntlrIntervalSet >> do: aBlock [

	self intervalsDo: [ :first :last | first to: last do: aBlock ]
]

{ #category : 'comparing' }
AntlrIntervalSet >> hash [

	^ bounds hash
]

{ #category : 'testing' }
AntlrIntervalSet >> includes: anInteger [

	| low high middle |
	low := 1.
	high := bounds size // 2.
	[ low <= high ] whileTrue: [
			middle := low + high // 2.
			anInteger < (bounds at: middle * 2 - 1)
				ifTrue: [ high := middle - 1 ]
				ifFalse: [
						anInteger <= (bounds at: middle * 2) ifTrue: [ ^ true ].
						low := middle + 1 ] ].
	^ false
]

{ #category : 'initialization' }
AntlrIntervalSet >> initialize [

	super initialize.
	bounds := #(  )
]

{ #category : 'testing' }
AntlrIntervalSet >> intersects: anIntervalSet [

	self intervalsDo: [ :first :last |
		anIntervalSet intervalsDo: [ :otherFirst :otherLast | (first <= otherLast and: [ otherFirst <= last ]) ifTrue: [ ^ true ] ] ].
	^ false
]

{ #category : 'accessing' }
AntlrIntervalSet >> intervalCount [

	^ bounds size // 2
]

{ #category : 'enumerating' }
AntlrIntervalSet >> intervalsDo: aBlock [
	"Evaluate aBlock with the first and the last integer of each interval."

	1 to: bounds size by: 2 do: [ :i | aBlock value: (bounds at: i) value: (bounds at: i + 1) ]
]

{ #category : 'testing' }
AntlrIntervalSet >> isEmpty [

	^ bounds isEmpty
]

{ #category : 'testing' }
AntlrIntervalSet >> isNotEmpty [

	^ bounds isNotEmpty
]

{ #category : 'accessing' }
AntlrIntervalSet >> max [

	^ bounds last
]

{ #category : 'accessing' }
AntlrIntervalSet >> min [

	^ bounds first
]

{ #category : 'printing' }
AntlrIntervalSet >> printOn: aStream [

	aStream nextPut: ${.
	1 to: bounds size by: 2 do: [ :i |
			i > 1 ifTrue: [ aStream << ', ' ].
			aStream print: (bounds at: i).
			(bounds at: i) = (bounds at: i + 1) ifFalse: [
					aStream
						<< '..';
						print: (bounds at: i + 1) ] ].
	aStream nextPut: $}
]

{ #category : 'removing' }
AntlrIntervalSet >> remove: anInteger [
	"Remove an integer that may be absent."

	| old |
	(self includes: anInteger) ifFalse: [ ^ anInteger ].
	old := self copy.
	bounds := #(  ).
	old intervalsDo: [ :first :last |
			(anInteger between: first and: last)
				ifTrue: [
						self
							addFrom: first to: anInteger - 1;
							addFrom: anInteger + 1 to: last ]
				ifFalse: [ self addFrom: first to: last ] ].
	^ anInteger
]

{ #category : 'accessing' }
AntlrIntervalSet >> size [

	| size |
	size := 0.
	self intervalsDo: [ :first :last | size := size + last - first + 1 ].
	^ size
]
