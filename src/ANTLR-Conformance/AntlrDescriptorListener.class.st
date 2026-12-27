"
I print something while I hear of a tree. My subclasses are the listeners of the runtime test suite.

Internal representation
	run: prints for me
"
Class {
	#name : 'AntlrDescriptorListener',
	#superclass : 'AntlrTreeListener',
	#instVars : [
		'run'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'instance creation' }
AntlrDescriptorListener class >> on: aRun [

	^ self new
		  run: aRun;
		  yourself
]

{ #category : 'initialization' }
AntlrDescriptorListener >> run: aRun [

	run := aRun
]
