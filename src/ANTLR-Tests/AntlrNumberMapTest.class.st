"
I test the two collections that a prediction works with.
"
Class {
	#name : 'AntlrNumberMapTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'tests' }
AntlrNumberMapTest >> testAgendaGivesTheSmallest [

	| agenda numbers |
	agenda := AntlrAgenda new.
	numbers := (1 to: 100) collect: [ :each | each * 37 \\ 101 ].
	numbers do: [ :each | agenda add: each ].
	self assert: (numbers collect: [ :each | agenda removeFirst ]) equals: (1 to: 100) asArray.
	self assert: agenda isEmpty
]

{ #category : 'tests' }
AntlrNumberMapTest >> testManyKeys [

	| map keys |
	map := AntlrNumberMap new.
	keys := (0 to: 300) collect: [ :each | each * each bitShift: 40 ].
	keys do: [ :each | map at: each put: each + 1 ].
	self assert: map size equals: 301.
	keys do: [ :each | self assert: (map at: each ifAbsent: [ nil ]) equals: each + 1 ]
]

{ #category : 'tests' }
AntlrNumberMapTest >> testMissingKey [

	| map |
	map := AntlrNumberMap new.
	self assert: (map at: 5 ifAbsent: [ #none ]) equals: #none.
	self assert: (map at: 5 ifAbsentPut: [ #some ]) equals: #some.
	self assert: (map at: 5 ifAbsent: [ #none ]) equals: #some
]

{ #category : 'tests' }
AntlrNumberMapTest >> testReplacedValue [

	| map |
	map := AntlrNumberMap new.
	map
		at: 7 put: #a;
		at: 7 put: #b.
	self assert: map size equals: 1.
	self assert: map values equals: #( #b )
]
