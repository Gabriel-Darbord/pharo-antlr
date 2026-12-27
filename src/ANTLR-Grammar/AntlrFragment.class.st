"
I am the part of a network made for one element: the state where it begins and the state where it ends.
"
Class {
	#name : 'AntlrFragment',
	#superclass : 'Object',
	#instVars : [
		'left',
		'right'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'instance creation' }
AntlrFragment class >> from: aState to: anotherState [

	^ self new
		  left: aState;
		  right: anotherState;
		  yourself
]

{ #category : 'accessing' }
AntlrFragment >> left [

	^ left
]

{ #category : 'accessing' }
AntlrFragment >> left: anObject [

	left := anObject
]

{ #category : 'accessing' }
AntlrFragment >> right [

	^ right
]

{ #category : 'accessing' }
AntlrFragment >> right: anObject [

	right := anObject
]
