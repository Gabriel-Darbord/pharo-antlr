"
I am the actions to run once a token is matched. An action that asks for the position must run at the place where it stands in its rule, so I also keep how far that is from the beginning of the token.

Internal representation
	actions: lexer actions
	offsets: for each action its distance from the beginning of the token, or nil to run at the end
"
Class {
	#name : 'AntlrLexerActionList',
	#superclass : 'Object',
	#instVars : [
		'actions',
		'offsets'
	],
	#category : 'ANTLR-Runtime-Lexing',
	#package : 'ANTLR-Runtime',
	#tag : 'Lexing'
}

{ #category : 'comparing' }
AntlrLexerActionList >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self species = anObject species and: [ actions = anObject actions and: [ offsets = anObject offsets ] ]
]

{ #category : 'accessing' }
AntlrLexerActionList >> actions [

	^ actions
]

{ #category : 'accessing' }
AntlrLexerActionList >> actions: anObject [

	actions := anObject
]

{ #category : 'copying' }
AntlrLexerActionList >> at: anOffset [
	"Answer me with this place for the actions that depend on it and have none yet."

	| fixed |
	fixed := actions with: offsets collect: [ :action :offset |
			         (offset isNil and: [ action dependsOnPosition ])
				         ifTrue: [ anOffset ]
				         ifFalse: [ offset ] ].
	fixed = offsets ifTrue: [ ^ self ].
	^ self class new
		  actions: actions;
		  offsets: fixed;
		  yourself
]

{ #category : 'copying' }
AntlrLexerActionList >> copyWith: anAction [

	^ self class new
		  actions: (actions copyWith: anAction);
		  offsets: (offsets copyWith: nil);
		  yourself
]

{ #category : 'comparing' }
AntlrLexerActionList >> hash [

	^ actions hash bitXor: offsets hash
]

{ #category : 'initialization' }
AntlrLexerActionList >> initialize [

	super initialize.
	actions := #(  ).
	offsets := #(  )
]

{ #category : 'accessing' }
AntlrLexerActionList >> offsets [

	^ offsets
]

{ #category : 'accessing' }
AntlrLexerActionList >> offsets: anObject [

	offsets := anObject
]

{ #category : 'running' }
AntlrLexerActionList >> runOn: aLexer [

	| end |
	end := aLexer position.
	actions with: offsets do: [ :action :offset |
			action dependsOnPosition ifTrue: [ aLexer position: (offset ifNil: [ end ] ifNotNil: [ aLexer matchStart + offset ]) ].
			action runOn: aLexer ].
	aLexer position: end
]
