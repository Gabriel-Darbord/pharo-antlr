"
I give back the smallest of the numbers that were added to me. I am a binary heap: each number is not greater than the two at twice its place.

	AntlrAgenda new
		add: 3;
		add: 1;
		removeFirst ""1""
"
Class {
	#name : 'AntlrAgenda',
	#superclass : 'Object',
	#instVars : [
		'items',
		'size'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'adding' }
AntlrAgenda >> add: aNumber [

	| place |
	size = items size ifTrue: [ items := items , (Array new: size) ].
	place := size := size + 1.
	[
		| parent |
		parent := place // 2.
		parent > 0 and: [ (items at: parent) > aNumber ] ] whileTrue: [
			items at: place put: (items at: place // 2).
			place := place // 2 ].
	^ items at: place put: aNumber
]

{ #category : 'initialization' }
AntlrAgenda >> initialize [

	super initialize.
	items := Array new: 32.
	size := 0
]

{ #category : 'testing' }
AntlrAgenda >> isEmpty [

	^ size = 0
]

{ #category : 'removing' }
AntlrAgenda >> removeAll [

	size := 0
]

{ #category : 'removing' }
AntlrAgenda >> removeFirst [

	| first last place child |
	first := items at: 1.
	last := items at: size.
	size := size - 1.
	place := 1.
	[ (child := place * 2) <= size ] whileTrue: [
			(child < size and: [ (items at: child + 1) < (items at: child) ]) ifTrue: [ child := child + 1 ].
			(items at: child) < last ifFalse: [
					items at: place put: last.
					^ first ].
			items at: place put: (items at: child).
			place := child ].
	items at: place put: last.
	^ first
]
