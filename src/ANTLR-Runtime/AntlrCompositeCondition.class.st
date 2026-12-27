"
I combine conditions. I have at most one precedence among them, and never the same condition twice.
"
Class {
	#name : 'AntlrCompositeCondition',
	#superclass : 'AntlrCondition',
	#instVars : [
		'operands'
	],
	#category : 'ANTLR-Runtime-Predicting',
	#package : 'ANTLR-Runtime',
	#tag : 'Predicting'
}

{ #category : 'instance creation' }
AntlrCompositeCondition class >> decisiveOf: precedences [
	"Answer the only one of precedences that matters."

	^ self subclassResponsibility
]

{ #category : 'instance creation' }
AntlrCompositeCondition class >> joining: aCondition with: anotherCondition [
	"Answer the combination. It is one of the operands when the other one adds nothing."

	| operands precedences |
	operands := OrderedCollection new.
	precedences := OrderedCollection new.
	{
		aCondition.
		anotherCondition } do: [ :each |
			(each operandsFor: self) do: [ :operand |
					operand isPrecedence
						ifTrue: [ precedences add: operand precedence ]
						ifFalse: [ (operands includes: operand) ifFalse: [ operands add: operand ] ] ] ].
	precedences ifNotEmpty: [ operands add: (AntlrPrecedenceCondition precedence: (self decisiveOf: precedences)) ].
	^ operands size = 1
		  ifTrue: [ operands first ]
		  ifFalse: [
				  self new
					  operands: operands asArray;
					  yourself ]
]

{ #category : 'comparing' }
AntlrCompositeCondition >> = anObject [

	^ self class = anObject class and: [
		  operands size = anObject operands size and: [ operands allSatisfy: [ :each | anObject operands includes: each ] ] ]
]

{ #category : 'comparing' }
AntlrCompositeCondition >> hash [

	^ operands inject: self class hash into: [ :hash :each | hash bitXor: each hash ]
]

{ #category : 'accessing' }
AntlrCompositeCondition >> operands [

	^ operands
]

{ #category : 'accessing' }
AntlrCompositeCondition >> operands: anObject [

	operands := anObject
]

{ #category : 'combining' }
AntlrCompositeCondition >> operandsFor: aClass [

	^ self class = aClass
		  ifTrue: [ operands ]
		  ifFalse: [ { self } ]
]

{ #category : 'printing' }
AntlrCompositeCondition >> operator [

	^ self subclassResponsibility
]

{ #category : 'printing' }
AntlrCompositeCondition >> printOn: aStream [

	operands do: [ :each | aStream print: each ] separatedBy: [ aStream << self operator ]
]
