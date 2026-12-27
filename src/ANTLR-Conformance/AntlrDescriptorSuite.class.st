"
I run all tests of the runtime test suite of ANTLR.

	(AntlrDescriptorSuite on: 'antlr4/runtime-testsuite' asFileReference) runOn: Transcript

Internal representation
	folder: the folder with the descriptors
"
Class {
	#name : 'AntlrDescriptorSuite',
	#superclass : 'Object',
	#instVars : [
		'folder'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'instance creation' }
AntlrDescriptorSuite class >> on: aFolder [
	"aFolder is the folder runtime-testsuite of the repository of ANTLR."

	^ self new
		  folder: (aFolder asFileReference resolve: 'resources/org/antlr/v4/test/runtime/descriptors' asFileReference path);
		  yourself
]

{ #category : 'accessing' }
AntlrDescriptorSuite >> descriptors [
	"Answer the tests, sorted by the name of their group and their own."

	^ ((folder allChildrenMatching: '*.txt') collect: [ :each | AntlrDescriptor fromFile: each ] as: Array) sort: [ :a :b | a path <= b path ]
]

{ #category : 'running' }
AntlrDescriptorSuite >> failureOf: aDescriptor [
	"Answer what is wrong, or nil. An error is wrong too."

	^ [
		  (AntlrDescriptorRun on: aDescriptor)
			  run;
			  failure ]
		  on: Error
		  do: [ :error | error class name , ': ' , error messageText asString ]
]

{ #category : 'initialization' }
AntlrDescriptorSuite >> folder: aFolder [

	folder := aFolder
]

{ #category : 'running' }
AntlrDescriptorSuite >> runOn: aStream [
	"Write a line for each test that fails, and one with the counts. Answer whether no test failed."

	| descriptors failed |
	descriptors := self descriptors.
	failed := 0.
	descriptors do: [ :each |
			(self failureOf: each) ifNotNil: [ :failure |
					failed := failed + 1.
					aStream << 'FAILED ' << each path << ': ' << failure; lf ] ].
	aStream << ('{1} descriptors, {2} failed' format: { descriptors size. failed }); lf.
	^ failed = 0
]
