Extension { #name : 'AntlrTransition' }

{ #category : '*ANTLR-Runtime' }
AntlrTransition >> follow: aConfiguration in: aSimulation depth: anInteger [
	"Go on without reading a token. I read one, so this is only possible for the end of the source, which can be read again and again."

	(aSimulation isAtEnd and: [ self matches: -1 upTo: 1 ]) ifTrue: [
		aSimulation close: (aConfiguration at: target) depth: anInteger ]
]
