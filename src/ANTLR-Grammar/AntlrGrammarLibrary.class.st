"
I find the text of a grammar by its name, in memory or in a folder. A grammar needs me for the grammars it imports and for its token vocabulary.

	AntlrGrammarLibrary new
		at: 'Common' put: 'lexer grammar Common; WS : '' '' -> skip;';
		sourceNamed: 'Common'
"
Class {
	#name : 'AntlrGrammarLibrary',
	#superclass : 'Object',
	#instVars : [
		'folders',
		'texts'
	],
	#category : 'ANTLR-Grammar-Compiling',
	#package : 'ANTLR-Grammar',
	#tag : 'Compiling'
}

{ #category : 'adding' }
AntlrGrammarLibrary >> addFolder: aFileReference [

	folders add: aFileReference
]

{ #category : 'adding' }
AntlrGrammarLibrary >> at: aName put: aString [
	"Hold the text of a grammar. It comes before a file of the same name."

	texts at: aName put: aString
]

{ #category : 'accessing' }
AntlrGrammarLibrary >> fileNamed: aString [
	"Answer the first file with this name in my folders, or nil."

	folders do: [ :each |
			| file |
			file := each / aString.
			file isFile ifTrue: [ ^ file ] ].
	^ nil
]

{ #category : 'initialization' }
AntlrGrammarLibrary >> initialize [

	super initialize.
	folders := OrderedCollection new.
	texts := Dictionary new
]

{ #category : 'accessing' }
AntlrGrammarLibrary >> sourceNamed: aName [
	"Answer the source of a grammar, or nil."

	texts at: aName ifPresent: [ :text |
			^ AntlrGrammarSource new
				  name: aName , '.g4';
				  text: text;
				  yourself ].
	^ (self fileNamed: aName , '.g4') ifNotNil: [ :file | self sourceOf: file ]
]

{ #category : 'accessing' }
AntlrGrammarLibrary >> sourceOf: aFileReference [

	^ AntlrGrammarSource new
		  name: aFileReference basename;
		  text: (AntlrTextFile contentsOf: aFileReference);
		  yourself
]
