"
I am a node of the tree that a parser makes. My subclasses are the nodes of rules, which have children, and the leaves, which have a token.

	tree := grammar parse: '1 + 2'.
	tree children first text.

Internal representation
	parent: the node above me, or nil
"
Class {
	#name : 'AntlrParseTree',
	#superclass : 'Object',
	#instVars : [
		'parent'
	],
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'visiting' }
AntlrParseTree >> acceptVisitor: aVisitor [
	"Answer what aVisitor answers for me."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
AntlrParseTree >> allNamed: aRuleName [
	"Answer all the nodes of a rule at any depth, me included."

	^ self select: [ :each | each isRule and: [ each ruleName = aRuleName ] ]
]

{ #category : 'printing' }
AntlrParseTree >> asTreeString [
	"Answer me as ANTLR prints a tree: (rule child child)."

	^ String streamContents: [ :stream | self printTreeOn: stream ]
]

{ #category : 'accessing' }
AntlrParseTree >> children [

	^ #(  )
]

{ #category : 'enumerating' }
AntlrParseTree >> do: aBlock [
	"Evaluate aBlock with me and all nodes below me, in the order of the source."

	aBlock value: self.
	self children do: [ :each | each do: aBlock ]
]

{ #category : 'testing' }
AntlrParseTree >> isError [
	"Answer whether I am a token that does not belong here."

	^ false
]

{ #category : 'testing' }
AntlrParseTree >> isRule [

	^ false
]

{ #category : 'testing' }
AntlrParseTree >> isToken [

	^ false
]

{ #category : 'enumerating' }
AntlrParseTree >> leavesDo: aBlock [

	self children do: [ :each | each leavesDo: aBlock ]
]

{ #category : 'accessing' }
AntlrParseTree >> parent [

	^ parent
]

{ #category : 'accessing' }
AntlrParseTree >> parent: anObject [

	parent := anObject
]

{ #category : 'printing' }
AntlrParseTree >> printOn: aStream [

	self printTreeOn: aStream
]

{ #category : 'printing' }
AntlrParseTree >> printTreeOn: aStream [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
AntlrParseTree >> root [

	^ parent ifNil: [ self ] ifNotNil: [ parent root ]
]

{ #category : 'enumerating' }
AntlrParseTree >> select: aBlock [
	"Answer the nodes for which aBlock is true, me included."

	^ Array streamContents: [ :stream | self do: [ :each | (aBlock value: each) ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'accessing' }
AntlrParseTree >> sourceInterval [
	"Answer the places of my first and last characters in the source. The interval is empty when I have no text."

	| first last |
	first := self start.
	last := self stop.
	^ (first isNil or: [ last isNil or: [ last stop < first start ] ])
		  ifTrue: [ 1 to: 0 ]
		  ifFalse: [ first start to: last stop ]
]

{ #category : 'accessing' }
AntlrParseTree >> sourceText [
	"Answer my piece of the source as it is written there."

	^ self sourceInterval ifEmpty: [ '' ] ifNotEmpty: [ :interval | self wholeSource copyFrom: interval first to: interval last ]
]

{ #category : 'accessing' }
AntlrParseTree >> start [
	"Answer my first token."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
AntlrParseTree >> stop [
	"Answer my last token."

	^ self subclassResponsibility
]

{ #category : 'visiting' }
AntlrParseTree >> tellListener: aListener [
	"Tell aListener about me and all nodes below me."

	self subclassResponsibility
]

{ #category : 'accessing' }
AntlrParseTree >> text [
	"Answer the text of my tokens, without what the parser did not see, such as spaces."

	^ String streamContents: [ :stream | self leavesDo: [ :each | stream << each token text ] ]
]

{ #category : 'accessing' }
AntlrParseTree >> wholeSource [
	"Answer the text that was parsed."

	^ self start ifNil: [ '' ] ifNotNil: [ :first | first source ]
]
