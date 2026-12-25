"
I am a dictionary whose keys are SmallIntegers and whose values are never nil. A prediction looks up numbers all the time, and I am much faster at it than a Dictionary: I need no association, and the numbers of a prediction, which are often regular, do not fall on the same places.

	AntlrNumberMap new
		at: 3 put: #three;
		at: 3 ifAbsent: [ nil ] ""#three""

Internal representation
	keys: the keys, each at the place that its bits give or behind it
	values: the value of each key, at the same place
	mask: the size of both arrays less one. The size is a power of two
"
Class {
	#name : 'AntlrNumberMap',
	#superclass : 'Object',
	#instVars : [
		'keys',
		'values',
		'size',
		'mask'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'accessing' }
AntlrNumberMap >> at: aNumber ifAbsent: aBlock [

	^ (values at: (self placeOf: aNumber)) ifNil: aBlock
]

{ #category : 'accessing' }
AntlrNumberMap >> at: aNumber ifAbsentPut: aBlock [

	^ (values at: (self placeOf: aNumber)) ifNil: [ self at: aNumber put: aBlock value ]
]

{ #category : 'accessing' }
AntlrNumberMap >> at: aNumber put: anObject [

	| place |
	place := self placeOf: aNumber.
	(keys at: place) ifNil: [
			size * 2 > mask ifTrue: [
					self grow.
					place := self placeOf: aNumber ].
			size := size + 1.
			keys at: place put: aNumber ].
	^ values at: place put: anObject
]

{ #category : 'private' }
AntlrNumberMap >> grow [

	| oldKeys oldValues |
	oldKeys := keys.
	oldValues := values.
	keys := Array new: oldKeys size * 2.
	values := Array new: keys size.
	mask := keys size - 1.
	oldKeys withIndexDo: [ :key :index |
			key ifNotNil: [
					| place |
					place := self placeOf: key.
					keys at: place put: key.
					values at: place put: (oldValues at: index) ] ]
]

{ #category : 'initialization' }
AntlrNumberMap >> initialize [

	super initialize.
	keys := Array new: 16.
	values := Array new: 16.
	mask := 15.
	size := 0
]

{ #category : 'testing' }
AntlrNumberMap >> isEmpty [

	^ size = 0
]

{ #category : 'private' }
AntlrNumberMap >> placeOf: aNumber [
	"Answer where aNumber is, or where it can be put. The factors mix the bits, and they are small enough that the result stays a SmallInteger."

	| place key |
	place := (aNumber bitAnd: 16r3FFFFFFF) * 40503 + ((aNumber bitShift: -30) * 2654435).
	place := (place bitXor: (place bitShift: -15)) bitAnd: mask.
	[ (key := keys at: place + 1) == nil or: [ key == aNumber ] ] whileFalse: [ place := place + 1 bitAnd: mask ].
	^ place + 1
]

{ #category : 'accessing' }
AntlrNumberMap >> size [

	^ size
]

{ #category : 'accessing' }
AntlrNumberMap >> values [

	^ values select: [ :each | each isNotNil ]
]
