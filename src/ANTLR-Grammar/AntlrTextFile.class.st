"
I read a file as text in UTF-8, without the byte order mark it may begin with. As in Java, a byte that is no valid UTF-8 becomes the replacement character.
"
Class {
	#name : 'AntlrTextFile',
	#superclass : 'Object',
	#category : 'ANTLR-Grammar-Reading',
	#package : 'ANTLR-Grammar',
	#tag : 'Reading'
}

{ #category : 'reading' }
AntlrTextFile class >> contentsOf: aFileReference [

	| text |
	text := aFileReference binaryReadStreamDo: [ :stream | self decode: stream upToEnd ].
	^ (text isNotEmpty and: [ text first asInteger = 16rFEFF ])
		  ifTrue: [ text allButFirst ]
		  ifFalse: [ text ]
]

{ #category : 'reading' }
AntlrTextFile class >> decode: aByteArray [

	^ [ ZnUTF8Encoder new decodeBytes: aByteArray ]
		  on: ZnCharacterEncodingError
		  do: [ :error | error return: (self decodeWithReplacement: aByteArray) ]
]

{ #category : 'reading' }
AntlrTextFile class >> decodeWithReplacement: aByteArray [

	| input |
	input := aByteArray readStream.
	^ String streamContents: [ :out |
			  [ input atEnd ] whileFalse: [
					  | position |
					  position := input position.
					  [ out nextPut: (ZnUTF8Encoder new nextFromStream: input) ]
						  on: ZnCharacterEncodingError
						  do: [ :error |
								  input position: position + 1.
								  out nextPut: 16rFFFD asCharacter.
								  error return ] ] ]
]
