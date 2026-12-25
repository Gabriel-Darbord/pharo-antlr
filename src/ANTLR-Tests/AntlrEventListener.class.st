"
I note what a listener hears, for the tests of listeners.

Internal representation
	events: a string for each event
"
Class {
	#name : 'AntlrEventListener',
	#superclass : 'AntlrTreeListener',
	#instVars : [
		'events'
	],
	#category : 'ANTLR-Tests-Runtime',
	#package : 'ANTLR-Tests',
	#tag : 'Runtime'
}

{ #category : 'events' }
AntlrEventListener >> enterSum: aNode [

	events add: 'sum begins at ' , aNode start text
]

{ #category : 'events' }
AntlrEventListener >> events [

	^ events asArray
]

{ #category : 'events' }
AntlrEventListener >> exitS: aNode [

	events add: 's ends'
]

{ #category : 'events' }
AntlrEventListener >> exitSum: aNode [

	events add: 'sum ends at ' , aNode stop text
]

{ #category : 'initialization' }
AntlrEventListener >> initialize [

	super initialize.
	events := OrderedCollection new
]

{ #category : 'events' }
AntlrEventListener >> onError: aLeaf [

	events add: 'error ' , aLeaf text
]

{ #category : 'events' }
AntlrEventListener >> onToken: aLeaf [

	events add: aLeaf text
]
