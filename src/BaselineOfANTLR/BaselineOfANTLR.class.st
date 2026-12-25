"
I load ANTLR for Pharo.

- default: read grammars and parse with them, with the inspectors
- Tests: the same with its tests
- Conformance: the same with what compares it with the official tool
"
Class {
	#name : 'BaselineOfANTLR',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfANTLR',
	#package : 'BaselineOfANTLR'
}

{ #category : 'baselines' }
BaselineOfANTLR >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				package: 'ANTLR-Network';
				package: 'ANTLR-Grammar' with: [ spec requires: #( 'ANTLR-Network' ) ];
				package: 'ANTLR-Runtime' with: [ spec requires: #( 'ANTLR-Grammar' ) ];
				package: 'ANTLR-Conformance' with: [ spec requires: #( 'ANTLR-Runtime' ) ];
				package: 'ANTLR-Tests' with: [ spec requires: #( 'ANTLR-Conformance' ) ].
			spec
				group: 'Core' with: #( 'ANTLR-Runtime' );
				group: 'Conformance' with: #( 'Core' 'ANTLR-Conformance' );
				group: 'Tests' with: #( 'Conformance' 'ANTLR-Tests' );
				group: 'default' with: #( 'Core' ) ]
]
