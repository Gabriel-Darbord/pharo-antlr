"
I stop at the first error. Use me when only a text without errors is of use: parser recovery: AntlrNoRecovery new.
"
Class {
	#name : 'AntlrNoRecovery',
	#superclass : 'AntlrErrorRecovery',
	#category : 'ANTLR-Runtime-Parsing',
	#package : 'ANTLR-Runtime',
	#tag : 'Parsing'
}

{ #category : 'recovering' }
AntlrNoRecovery >> recoverFrom: anError [

	(AntlrParseError new
		 errors: parser errors;
		 yourself) signal
]

{ #category : 'recovering' }
AntlrNoRecovery >> recoverInline [

	^ self mismatchHere signal
]

{ #category : 'recovering' }
AntlrNoRecovery >> synchronize [
	"The next token that cannot be read is an error anyway."

	
]
