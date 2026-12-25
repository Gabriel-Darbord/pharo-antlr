"
I am the condition of an alternative that is always possible.
"
Class {
	#name : 'AntlrNoCondition',
	#superclass : 'AntlrCondition',
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'comparing' }
AntlrNoCondition >> = anObject [

	^ self class = anObject class
]

{ #category : 'combining' }
AntlrNoCondition >> and: aCondition [

	^ aCondition
]

{ #category : 'comparing' }
AntlrNoCondition >> hash [

	^ self class hash
]

{ #category : 'testing' }
AntlrNoCondition >> holdsFor: aParser in: aNode [

	^ true
]

{ #category : 'testing' }
AntlrNoCondition >> isNone [

	^ true
]

{ #category : 'combining' }
AntlrNoCondition >> or: aCondition [

	^ self
]

{ #category : 'printing' }
AntlrNoCondition >> printOn: aStream [

	aStream << '{}'
]
