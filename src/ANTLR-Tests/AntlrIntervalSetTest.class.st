Class {
	#name : 'AntlrIntervalSetTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Network',
	#package : 'ANTLR-Tests',
	#tag : 'Network'
}

{ #category : 'tests' }
AntlrIntervalSetTest >> testAddJoinsNeighbours [

	| set |
	set := AntlrIntervalSet new.
	set
		addFrom: 1 to: 3;
		addFrom: 8 to: 9;
		addFrom: 4 to: 5.
	self assert: set bounds asArray equals: #( 1 5 8 9 ).
	set addFrom: 0 to: 20.
	self assert: set bounds asArray equals: #( 0 20 )
]

{ #category : 'tests' }
AntlrIntervalSetTest >> testComplement [

	| set |
	set := AntlrIntervalSet withAll: #( 3 4 7 ).
	self assert: (set complementFrom: 1 to: 9) asArray equals: #( 1 2 5 6 8 9 ).
	self assertEmpty: (set complementFrom: 3 to: 4)
]

{ #category : 'tests' }
AntlrIntervalSetTest >> testIncludes [

	| set |
	set := AntlrIntervalSet withAll: #( 10 11 12 20 ).
	#( 10 12 20 ) do: [ :each | self assert: (set includes: each) ].
	#( 9 13 19 21 ) do: [ :each | self deny: (set includes: each) ]
]

{ #category : 'tests' }
AntlrIntervalSetTest >> testIntersects [

	| set |
	set := AntlrIntervalSet withAll: #( 1 2 9 ).
	self assert: (set intersects: (AntlrIntervalSet withAll: #( 5 9 ))).
	self deny: (set intersects: (AntlrIntervalSet withAll: #( 3 8 )))
]

{ #category : 'tests' }
AntlrIntervalSetTest >> testRemoveSplits [

	| set |
	set := AntlrIntervalSet from: 1 to: 5.
	set remove: 3.
	self assert: set asArray equals: #( 1 2 4 5 ).
	self assert: set intervalCount equals: 2
]

{ #category : 'tests' }
AntlrIntervalSetTest >> testSize [

	self assert: (AntlrIntervalSet from: 0 to: 16r10FFFF) size equals: 16r110000
]
