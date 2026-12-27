"
I find the method that a visitor or a listener has for a node. Its name is a prefix and the label of the node, such as visitSum: for an alternative with # Sum. When there is none, it is the prefix and the name of the rule, such as visitExpr:.

	(AntlrNodeMethods for: aVisitor prefix: 'visit') selectorFor: aNode

Internal representation
	owner: the visitor or the listener
	prefix: how the names of these methods begin
	selectors: what I found, by label or rule name; nil when there is no such method
"
Class {
	#name : 'AntlrNodeMethods',
	#superclass : 'Object',
	#instVars : [
		'owner',
		'prefix',
		'selectors'
	],
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'instance creation' }
AntlrNodeMethods class >> for: anObject prefix: aString [

	^ self new
		  owner: anObject prefix: aString;
		  yourself
]

{ #category : 'initialization' }
AntlrNodeMethods >> initialize [

	super initialize.
	selectors := Dictionary new
]

{ #category : 'initialization' }
AntlrNodeMethods >> owner: anObject prefix: aString [

	owner := anObject.
	prefix := aString
]

{ #category : 'accessing' }
AntlrNodeMethods >> selectorFor: aNode [
	"Answer the name of the method for the node, or nil when my owner has none."

	aNode label ifNotNil: [ :label | (self selectorNamed: label) ifNotNil: [ :selector | ^ selector ] ].
	^ self selectorNamed: aNode ruleName
]

{ #category : 'private' }
AntlrNodeMethods >> selectorNamed: aName [
	"The methods of my owner are data here: which of them exist says which nodes it wants."

	^ selectors at: aName ifAbsentPut: [
			  | selector |
			  selector := (prefix , aName capitalized , ':') asSymbol.
			  (owner respondsTo: selector) ifTrue: [ selector ] ]
]

{ #category : 'evaluating' }
AntlrNodeMethods >> tellAbout: aNode ifNone: aBlock [
	"Send my owner the message for the node. When it has no such method, answer the value of aBlock."

	^ (self selectorFor: aNode) ifNil: [ aBlock value ] ifNotNil: [ :selector | owner perform: selector with: aNode ]
]
