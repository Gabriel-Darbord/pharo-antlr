"
I hear of each node of a tree, in the order of the source. A subclass of me has methods for the rules or alternatives that matter: enterSum: before the children of a node with the label Sum, exitSum: after them. Without a label, or without such a method, the name of the rule is used. 

	MyListener new walk: (grammar parse: '1 + 2')

I can also listen while the parser works:

	(grammar parserOn: '1 + 2') addListener: MyListener new; parse

Then a node has no children yet when I hear that it begins, and its label is not known.
"
Class {
	#name : 'AntlrTreeListener',
	#superclass : 'Object',
	#instVars : [
		'enterMethods',
		'exitMethods'
	],
	#category : 'ANTLR-Runtime-Trees',
	#package : 'ANTLR-Runtime',
	#tag : 'Trees'
}

{ #category : 'initialization' }
AntlrTreeListener >> initialize [

	super initialize.
	enterMethods := AntlrNodeMethods for: self prefix: 'enter'.
	exitMethods := AntlrNodeMethods for: self prefix: 'exit'
]

{ #category : 'events' }
AntlrTreeListener >> onEnter: aNode [
	"A node begins. A subclass that wants to hear of all nodes extends me."

	enterMethods tellAbout: aNode ifNone: [ ]
]

{ #category : 'events' }
AntlrTreeListener >> onError: aLeaf [
	"The token does not belong there, or it was missing. A subclass can do something with it."

	
]

{ #category : 'events' }
AntlrTreeListener >> onExit: aNode [
	"A node is complete. A subclass that wants to hear of all nodes extends me."

	exitMethods tellAbout: aNode ifNone: [ ]
]

{ #category : 'events' }
AntlrTreeListener >> onToken: aLeaf [
	"A subclass can do something with the token."

	
]

{ #category : 'walking' }
AntlrTreeListener >> walk: aTree [

	aTree tellListener: self
]
