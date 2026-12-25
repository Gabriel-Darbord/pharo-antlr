"
I test what reads and runs the runtime test suite of ANTLR, with small tests of the same form. In each of them the run is as expected, or it must fail.
"
Class {
	#name : 'AntlrDescriptorTest',
	#superclass : 'TestCase',
	#category : 'ANTLR-Tests-Conformance',
	#package : 'ANTLR-Tests',
	#tag : 'Conformance'
}

{ #category : 'tests' }
AntlrDescriptorTest >> failureOf: output errors: errors [
	"Run a test with this output and these errors expected. Answer what is wrong, or nil."

	| descriptor run |
	descriptor := AntlrDescriptor new.
	descriptor readFrom: ('[type]
Parser

[grammar]
grammar T;
s @after \{<ToStringTree("$ctx"):writeln()>\} : e \{<writeln("$e.v")>\} EOF ;
e returns [int v] : a=e ''+'' b=e \{$v = $a.v + $b.v;\} | INT \{$v = $INT.int;\} ;
INT : [0-9]+ ;
WS : [ \n] -> skip ;

[start]
s

[input]
1 + 2 )

[output]
"""{1}"""

[errors]
"""{2}"""' withUnixLineEndings format: {
				 output.
				 errors }).
	run := AntlrDescriptorRun on: descriptor.
	run run.
	^ run failure
]

{ #category : 'tests' }
AntlrDescriptorTest >> testRun [

	| output errors |
	output := String lf join: #( '3' '(s (e (e 1) + (e 2)) <EOF>)' '' ).
	errors := 'line 1:6 token recognition error at: '')''' , String lf.
	self assert: (self failureOf: output errors: errors) equals: nil.
	self assert: ((self failureOf: '4' errors: errors) beginsWith: 'the output is').
	self assert: ((self failureOf: output errors: '') beginsWith: 'the errors are')
]

{ #category : 'tests' }
AntlrDescriptorTest >> testTemplate [

	self
		assert: (AntlrTemplate on: 'a \< b {<Append("\"x: \"", "$y"):writeln()>} <! nothing !>c' with: AntlrPharoTemplates new) render
		equals: 'a < b {self writeLine: (("x: " , (self textOf: ($y)))).} c'
]

{ #category : 'tests' }
AntlrDescriptorTest >> testTranslation [

	self
		assert: (AntlrPharoTranslator new translate: '$v = $a.v + 1; self write: "it''s".')
		equals: 'node at: ''v'' put: ( (self value: ''v'' of: ''a'' in: node from: recognizer) + 1). self write: ''it''''s''.'
]

{ #category : 'tests' }
AntlrDescriptorTest >> testValues [

	| descriptor |
	descriptor := AntlrDescriptor new
		              readFrom: '[type]
Lexer

[input]
""" a
"""

[output]
[@0,0:0=''a'',<1>,1:0]
[@1,1:0=''<EOF>'',<-1>,1:1]

[flags]
showDFA' withUnixLineEndings;
		              yourself.
	self assert: descriptor isForLexer.
	self assert: descriptor input equals: ' a' , String lf.
	self assert: descriptor output lines size equals: 2.
	self assert: (descriptor hasFlag: 'showDFA')
]
