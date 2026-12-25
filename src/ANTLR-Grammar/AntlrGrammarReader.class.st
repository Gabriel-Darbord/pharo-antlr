"
I read a grammar and put into it what it imports: rules, modes, channels, tokens and named actions. A rule of the grammar hides an imported rule of the same name.
"
Class {
	#name : 'AntlrGrammarReader',
	#superclass : 'Object',
	#instVars : [
		'library',
		'log',
		'loaded'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'importing' }
AntlrGrammarReader >> checkImportOf: anImportedGrammar into: aGrammar at: aToken [
	"A lexer grammar imports lexer grammars, a parser grammar imports parser grammars, a combined grammar imports any."

	(aGrammar isCombined or: [ aGrammar kind = anImportedGrammar kind ]) ifTrue: [ ^ self ].
	log error: 111 at: aToken message: ('the {1} grammar {2} cannot import the {3} grammar {4}' format: {
				 aGrammar kind.
				 aGrammar name.
				 anImportedGrammar kind.
				 anImportedGrammar name })
]

{ #category : 'checking' }
AntlrGrammarReader >> checkNameOf: aGrammar [
	"The ANTLR tool refuses such a grammar, because its other files would not find the generated one. Here nothing is generated."

	| expected |
	expected := aGrammar name , '.g4'.
	(aGrammar sourceName isNil or: [ (aGrammar sourceName endsWith: '.g4') not or: [ aGrammar sourceName = expected ] ]) ifTrue: [ ^ self ].
	log warning: 8 at: aGrammar token message: ('the file of the grammar {1} should have the name {2}' format: { aGrammar name. expected })
]

{ #category : 'importing' }
AntlrGrammarReader >> collectImportsOf: aGrammar visited: aSet into: aCollection [
	"Add the imported grammars, each before those it imports itself."

	aGrammar imports ifEmpty: [ ^ self ].
	aSet add: aGrammar name.
	aGrammar imports do: [ :each |
			(aSet includes: each text) ifFalse: [
					(self importedGrammarAt: each) ifNotNil: [ :imported |
							self checkImportOf: imported into: aGrammar at: each.
							(aCollection includes: imported) ifFalse: [ aCollection add: imported ].
							self collectImportsOf: imported visited: aSet into: aCollection ] ] ]
]

{ #category : 'importing' }
AntlrGrammarReader >> importedGrammarAt: aToken [
	"Answer the grammar that aToken names, or nil when there is none."

	^ loaded at: aToken text ifAbsentPut: [
			  (library sourceNamed: aToken text)
				  ifNil: [
						  log error: 110 at: aToken message: ('no grammar {1} is found to import' format: { aToken text }).
						  nil ]
				  ifNotNil: [ :source | self parse: source ] ]
]

{ #category : 'initialization' }
AntlrGrammarReader >> initialize [

	super initialize.
	loaded := Dictionary new
]

{ #category : 'accessing' }
AntlrGrammarReader >> library: aLibrary log: aLog [

	library := aLibrary.
	log := aLog
]

{ #category : 'importing' }
AntlrGrammarReader >> merge: anImportedGrammar into: aGrammar [

	anImportedGrammar channelNames
		reject: [ :each | aGrammar channelNames anySatisfy: [ :channel | channel text = each text ] ]
		thenDo: [ :each | aGrammar channelNames add: each ].
	aGrammar channelsToken ifNil: [ aGrammar channelsToken: anImportedGrammar channelsToken ].
	aGrammar tokenNames addAll: anImportedGrammar tokenNames.
	anImportedGrammar namedActions keysAndValuesDo: [ :name :action | aGrammar namedActions at: name ifAbsentPut: [ action ] ].
	(anImportedGrammar rules select: [ :each | each modeName = 'DEFAULT_MODE' ])
	, (anImportedGrammar rules reject: [ :each | each modeName = 'DEFAULT_MODE' ]) do: [ :each | aGrammar addImportedRule: each ].
	self warnAboutOptionsOf: anImportedGrammar into: aGrammar
]

{ #category : 'reading' }
AntlrGrammarReader >> parse: aSource [
	"A grammar without a name has an error. Stop there, because everything else needs the name."

	| grammar |
	grammar := AntlrGrammarParser parse: aSource text named: aSource name log: log.
	grammar name ifNil: [ log signalErrors ].
	^ grammar
]

{ #category : 'reading' }
AntlrGrammarReader >> read: aSource [
	"Answer the tree of a grammar with what it imports."

	| grammar imported |
	grammar := self parse: aSource.
	self checkNameOf: grammar.
	imported := OrderedCollection new.
	self collectImportsOf: grammar visited: Set new into: imported.
	imported do: [ :each | self merge: each into: grammar ].
	^ grammar
]

{ #category : 'importing' }
AntlrGrammarReader >> warnAboutOptionsOf: anImportedGrammar into: aGrammar [

	(anImportedGrammar options keys allSatisfy: [ :each | (aGrammar optionNamed: each) = (anImportedGrammar optionNamed: each) ])
		ifFalse: [
				log
					warning: 109
					at: anImportedGrammar options values first
					message: ('the options of the imported grammar {1} are ignored' format: { anImportedGrammar name }) ]
]
