"
I am the state after one iteration of a star loop. I lead back to the entry of the loop.
"
Class {
	#name : 'AntlrStarLoopBackState',
	#superclass : 'AntlrState',
	#category : 'ANTLR-Network-States',
	#package : 'ANTLR-Network',
	#tag : 'States'
}

{ #category : 'testing' }
AntlrStarLoopBackState >> isLoopBack [

	^ true
]

{ #category : 'accessing' }
AntlrStarLoopBackState >> typeCode [

	^ 9
]
