"
I show a parse tree beside its source. Select a node, and its text is selected in the source.

	(AntlrTreePresenter on: tree) open

The inspector shows me for each node of a tree.

Internal representation
	nodes: the table with a line for each node
	source: the text
"
Class {
	#name : 'AntlrTreePresenter',
	#superclass : 'SpPresenterWithModel',
	#instVars : [
		'nodes',
		'source'
	],
	#category : 'ANTLR-Inspector-Presenters',
	#package : 'ANTLR-Inspector',
	#tag : 'Presenters'
}

{ #category : 'accessing' }
AntlrTreePresenter >> colorOf: aNode [
	"Show the tokens that are wrong here, and the rules that ended with an error. The other nodes have the color of the theme."

	^ aNode hasError
		  ifTrue: [ self theme dangerTextColor ]
		  ifFalse: [ nil ]
]

{ #category : 'initialization' }
AntlrTreePresenter >> connectPresenters [

	nodes whenSelectedItemChangedDo: [ :node | node ifNotNil: [ self showSourceOf: node ] ]
]

{ #category : 'layout' }
AntlrTreePresenter >> defaultLayout [

	^ SpPanedLayout newLeftToRight
		  add: nodes;
		  add: source;
		  yourself
]

{ #category : 'initialization' }
AntlrTreePresenter >> initializePresenters [

	nodes := self newTreeTable.
	nodes
		addColumn: ((SpStringTableColumn title: 'Node' evaluated: [ :node | node inspectorName ])
				 displayColor: [ :node | self colorOf: node ];
				 beNotSortable;
				 yourself);
		addColumn: ((SpStringTableColumn title: 'Text' evaluated: [ :node | node inspectorText ])
				 beNotSortable;
				 yourself);
		children: [ :node | node children ];
		beResizable.
	source := self newText.
	source beNotEditable
]

{ #category : 'initialization' }
AntlrTreePresenter >> modelChanged [

	self updatePresenter
]

{ #category : 'accessing' }
AntlrTreePresenter >> nodes [

	^ nodes
]

{ #category : 'selection' }
AntlrTreePresenter >> showSourceOf: aNode [

	aNode sourceInterval ifNotEmpty: [ :interval | source selectionInterval: interval ]
]

{ #category : 'updating' }
AntlrTreePresenter >> showTree: aTree [
	"Show the nodes, and leave the source alone."

	nodes roots: (aTree ifNil: [ #(  ) ] ifNotNil: [ { aTree } ]).
	aTree ifNotNil: [ nodes expandRoots ]
]

{ #category : 'accessing' }
AntlrTreePresenter >> source [

	^ source
]

{ #category : 'updating' }
AntlrTreePresenter >> updatePresenter [

	self model ifNil: [ ^ self ].
	source text: self model wholeSource.
	self showTree: self model.
	self showSourceOf: self model
]
