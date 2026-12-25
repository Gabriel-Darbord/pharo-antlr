"
I compare the library with ANTLR on files that are not in this repository. Variables of the environment say where they are. Without them my tests are skipped.

- ANTLR_TESTSUITE: the folder runtime-testsuite of a clone of ANTLR
- ANTLR_GRAMMARS: a clone of grammars-v4
- ANTLR_EXPECTED: what the script ParseExamples.java wrote for that clone
"
Class {
	#name : 'AntlrConformanceTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Conformance',
	#package : 'ANTLR-Tests',
	#tag : 'Conformance'
}

{ #category : 'running' }
AntlrConformanceTest >> defaultTimeLimit [

	^ 20 minutes
]

{ #category : 'running' }
AntlrConformanceTest >> folderIn: aVariableName [
	"A variable that names a folder that does not exist is a mistake, and not a reason to skip the test."

	| folder |
	folder := (OSEnvironment current at: aVariableName ifAbsent: [ self skip: aVariableName , ' is not set' ]) asFileReference.
	self assert: folder isDirectory description: folder pathString , ' is not a folder'.
	^ folder
]

{ #category : 'tests' }
AntlrConformanceTest >> testDescriptors [

	| suite output passed |
	suite := AntlrDescriptorSuite on: (self folderIn: 'ANTLR_TESTSUITE').
	self denyEmpty: suite descriptors.
	output := WriteStream on: ''.
	passed := suite runOn: output.
	self assert: passed description: output contents
]

{ #category : 'tests' }
AntlrConformanceTest >> testExampleFiles [

	| output counts |
	output := WriteStream on: ''.
	counts := AntlrExampleComparison new
		          grammarsFolder: (self folderIn: 'ANTLR_GRAMMARS');
		          expectedFolder: (self folderIn: 'ANTLR_EXPECTED');
		          runOn: output.
	self deny: counts isEmpty.
	self assert: (counts occurrencesOf: #same) = counts size description: output contents
]
