"
I walk through the tree of a grammar. My subclasses redefine the messages for the nodes they care about.
"
Class {
	#name : 'AntlrNodeVisitor',
	#superclass : 'Object',
	#category : 'ANTLR-Grammar-Nodes',
	#package : 'ANTLR-Grammar',
	#tag : 'Nodes'
}

{ #category : 'visiting' }
AntlrNodeVisitor >> visit: aNode [

	^ aNode acceptVisitor: self
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitAction: anAction [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitAll: aCollection [

	aCollection do: [ :each | self visit: each ]
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitAlternative: anAlternative [

	self visitAll: anAlternative elements.
	self visitAll: anAlternative commands
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitBlock: aBlock [

	self visitAll: aBlock alternatives
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitCharacterRange: aRange [

	self visit: aRange from.
	self visit: aRange to
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitCharacterSet: aSet [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitCommand: aCommand [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitGrammar: aGrammar [

	self visitAll: aGrammar rules
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitLabel: aLabel [

	self visit: aLabel element
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitLiteral: aLiteral [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitOptional: anOptional [

	^ self visitRepeat: anOptional
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitPlus: aPlus [

	^ self visitRepeat: aPlus
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitPrecedence: aPrecedence [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitPredicate: aPredicate [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitRepeat: aRepeat [

	self visit: aRepeat block
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitRule: aRule [

	self visit: aRule block
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitRuleCall: aCall [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitSet: aSet [

	self visitAll: aSet elements
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitStar: aStar [

	^ self visitRepeat: aStar
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitToken: aToken [

	
]

{ #category : 'visiting' }
AntlrNodeVisitor >> visitWildcard: aWildcard [

	
]
