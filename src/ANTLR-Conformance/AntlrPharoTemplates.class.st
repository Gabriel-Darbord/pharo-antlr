"
I am the templates of the runtime test suite for Pharo. Each target of ANTLR has such templates, which say in its language what a test does.

A method with the pragma <template:> writes the code for the template of this name. Its arguments are pieces of code too. In this code, self is an AntlrDescriptorRun, recognizer the lexer or the parser, and node the node of the rule.

Some templates need a class. They write no code, but I keep the class.

Internal representation
	lexerClass: the class of the lexer
	nodeClass: the class of the nodes
	listenerClass: the class of the listener
"
Class {
	#name : 'AntlrPharoTemplates',
	#superclass : 'Object',
	#instVars : [
		'lexerClass',
		'nodeClass',
		'listenerClass'
	],
	#category : 'ANTLR-Conformance-Descriptors',
	#package : 'ANTLR-Conformance',
	#tag : 'Descriptors'
}

{ #category : 'templates' }
AntlrPharoTemplates >> append: a and: b [
	"Java makes a string of what comes after a string."

	<template: 'Append'>
	^ '({1} , (self textOf: ({2})))' format: {
			  a.
			  b }
]

{ #category : 'templates' }
AntlrPharoTemplates >> appendString: a and: b [

	<template: 'AppendStr'>
	^ self append: a and: b
]

{ #category : 'templates' }
AntlrPharoTemplates >> assert: s [
	"Pharo has nothing to assert here: the code only has to compile in Java."

	<template: 'Assert'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> assertIsList: v [

	<template: 'AssertIsList'>
	^ 'self assertIsList: ({1}).' format: { v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> assign: s value: v [

	<template: 'AssignLocal'>
	^ '{1} = {2};' format: {
			  s.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> bailErrorStrategy [

	<template: 'BailErrorStrategy'>
	^ 'recognizer recovery: AntlrNoRecovery new.'
]

{ #category : 'templates' }
AntlrPharoTemplates >> basicListener: x [

	<template: 'BasicListener'>
	listenerClass := AntlrLeafListener.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> buildParseTrees [

	<template: 'BuildParseTrees'>
	^ 'recognizer isBuildingTree: true.'
]

{ #category : 'templates' }
AntlrPharoTemplates >> cast: t of: v [

	<template: 'Cast'>
	^ v
]

{ #category : 'templates' }
AntlrPharoTemplates >> column [

	<template: 'Column'>
	^ 'recognizer column'
]

{ #category : 'templates' }
AntlrPharoTemplates >> concat: a and: b [

	<template: 'Concat'>
	^ a , b
]

{ #category : 'templates' }
AntlrPharoTemplates >> context: ctx child: child member: member [

	<template: 'SubContextLocal'>
	^ '((self child: ''{2}'' of: {1}) at: ''{3}'')' format: {
			  ctx.
			  child.
			  member }
]

{ #category : 'templates' }
AntlrPharoTemplates >> context: ctx list: rule [

	<template: 'ContextListFunction'>
	^ '({1} childrenNamed: ''{2}'')' format: {
			  ctx.
			  rule }
]

{ #category : 'templates' }
AntlrPharoTemplates >> context: ctx member: member [

	<template: 'ContextMember'>
	^ '({1} at: ''{2}'')' format: {
			  ctx.
			  member }
]

{ #category : 'templates' }
AntlrPharoTemplates >> context: ctx rule: rule [

	<template: 'ContextRuleFunction'>
	^ '({1} childNamed: ''{2}'')' format: {
			  ctx.
			  rule }
]

{ #category : 'templates' }
AntlrPharoTemplates >> declareContextListGetters [

	<template: 'DeclareContextListGettersFunction'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> declareFoo [
	"The method is in AntlrDescriptorRun."

	<template: 'Declare_foo'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> declarePred [
	"The method is in AntlrDescriptorRun."

	<template: 'Declare_pred'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> dumpDFA [

	<template: 'DumpDFA'>
	^ 'self printDecisionsOf: recognizer.'
]

{ #category : 'templates' }
AntlrPharoTemplates >> exactAmbiguities [

	<template: 'LL_EXACT_AMBIG_DETECTION'>
	^ 'recognizer predictionMode: #exactLL.'
]

{ #category : 'templates' }
AntlrPharoTemplates >> expectedTokenNames [

	<template: 'GetExpectedTokenNames'>
	^ '(recognizer vocabulary displayStringForAll: recognizer expected)'
]

{ #category : 'templates' }
AntlrPharoTemplates >> false [

	<template: 'False'>
	^ 'false'
]

{ #category : 'templates' }
AntlrPharoTemplates >> getMember: n [

	<template: 'GetMember'>
	^ '(self member: ''{1}'')' format: { n }
]

{ #category : 'templates' }
AntlrPharoTemplates >> importListener: x [

	<template: 'ImportListener'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> importRuleInvocationStack [

	<template: 'ImportRuleInvocationStack'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> initBooleanMember: n value: v [

	<template: 'InitBooleanMember'>
	^ self initMember: n value: v
]

{ #category : 'templates' }
AntlrPharoTemplates >> initIntMember: n value: v [

	<template: 'InitIntMember'>
	^ self initMember: n value: v
]

{ #category : 'templates' }
AntlrPharoTemplates >> initIntVariable: n value: v [

	<template: 'InitIntVar'>
	^ self initMember: n value: v
]

{ #category : 'templates' }
AntlrPharoTemplates >> initMember: n value: v [

	^ 'self member: ''{1}'' put: ({2}).' format: {
			  n.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> inputText [

	<template: 'InputText'>
	^ '(self inputTextOf: recognizer)'
]

{ #category : 'templates' }
AntlrPharoTemplates >> intArgument: n [

	<template: 'IntArg'>
	^ n
]

{ #category : 'templates' }
AntlrPharoTemplates >> invokeFoo [

	<template: 'Invoke_foo'>
	^ 'self foo.'
]

{ #category : 'templates' }
AntlrPharoTemplates >> invokePred: v [

	<template: 'Invoke_pred'>
	^ '(self pred: ({1}))' format: { v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> labelListener: x [

	<template: 'LRWithLabelsListener'>
	listenerClass := AntlrLabelListener.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> lexerClass [

	^ lexerClass
]

{ #category : 'templates' }
AntlrPharoTemplates >> listenerClass [

	^ listenerClass
]

{ #category : 'templates' }
AntlrPharoTemplates >> lookAhead: i is: v [

	<template: 'LTEquals'>
	^ '(self textOf: recognizer at: {1}) = {2}' format: {
			  i.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> lookAhead: i isNot: v [

	<template: 'LANotEquals'>
	^ '(self isNextOf: recognizer at: {1} type: ''{2}'') not' format: {
			  i.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> member: n add: v [

	<template: 'AddMember'>
	^ 'self member: ''{1}'' put: (self member: ''{1}'') + ({2}).' format: {
			  n.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> member: n equals: v [

	<template: 'MemberEquals'>
	^ '(self member: ''{1}'') = ({2})' format: {
			  n.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> member: n modulo: m differsFrom: v [

	<template: 'ModMemberNotEquals'>
	^ '(self member: ''{1}'') \\\\ {2} ~= {3}' format: {
			  n.
			  m.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> member: n modulo: m equals: v [

	<template: 'ModMemberEquals'>
	^ '(self member: ''{1}'') \\\\ {2} = {3}' format: {
			  n.
			  m.
			  v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> member: n set: v [

	<template: 'SetMember'>
	^ self initMember: n value: v
]

{ #category : 'templates' }
AntlrPharoTemplates >> nodeClass [

	^ nodeClass
]

{ #category : 'templates' }
AntlrPharoTemplates >> not: v [

	<template: 'Not'>
	^ '({1}) not' format: { v }
]

{ #category : 'templates' }
AntlrPharoTemplates >> numberedNodes: x [

	<template: 'TreeNodeWithAltNumField'>
	nodeClass := AntlrNumberedTree.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> operatorListener: x [

	<template: 'LRListener'>
	listenerClass := AntlrOperatorListener.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> parser: p call: call [

	<template: 'ParserPropertyCall'>
	^ 'self property'
]

{ #category : 'templates' }
AntlrPharoTemplates >> parser: parser token: token [

	<template: 'ParserToken'>
	^ parser , '.' , token
]

{ #category : 'templates' }
AntlrPharoTemplates >> pass [

	<template: 'Pass'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> plusText: a [

	<template: 'PlusText'>
	^ '(''{1}'' , recognizer text)' format: { a }
]

{ #category : 'templates' }
AntlrPharoTemplates >> positionAdjustingLexer [

	<template: 'PositionAdjustingLexer'>
	lexerClass := AntlrPositionAdjustingLexer.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> positionAdjustingLexerDefinition [

	<template: 'PositionAdjustingLexerDef'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> production: p [

	<template: 'Production'>
	^ p
]

{ #category : 'templates' }
AntlrPharoTemplates >> propertyMember [
	"The method is in AntlrDescriptorRun."

	<template: 'ParserPropertyMember'>
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> render: aName with: arguments [
	"Answer the code for the template aName."

	| pragma |
	pragma := (Pragma allNamed: #template: in: self class) detect: [ :each | (each argumentAt: 1) = aName ].
	^ self perform: pragma methodSelector withArguments: arguments
]

{ #category : 'templates' }
AntlrPharoTemplates >> result: r [

	<template: 'Result'>
	^ r
]

{ #category : 'templates' }
AntlrPharoTemplates >> ruleGetterListener: x [

	<template: 'RuleGetterListener'>
	listenerClass := AntlrRuleGetterListener.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> ruleInvocationStack [

	<template: 'RuleInvocationStack'>
	^ 'recognizer ruleNames'
]

{ #category : 'templates' }
AntlrPharoTemplates >> stringList [

	<template: 'StringList'>
	^ 'List'
]

{ #category : 'templates' }
AntlrPharoTemplates >> stringType [

	<template: 'StringType'>
	^ 'String'
]

{ #category : 'templates' }
AntlrPharoTemplates >> text [

	<template: 'Text'>
	^ 'recognizer text'
]

{ #category : 'templates' }
AntlrPharoTemplates >> textEquals: a [

	<template: 'TextEquals'>
	^ 'recognizer text = ''{1}''' format: { a }
]

{ #category : 'templates' }
AntlrPharoTemplates >> toStringTree: s [

	<template: 'ToStringTree'>
	^ '{1} asTreeString' format: { s }
]

{ #category : 'templates' }
AntlrPharoTemplates >> tokenGetterListener: x [

	<template: 'TokenGetterListener'>
	listenerClass := AntlrTokenGetterListener.
	^ ''
]

{ #category : 'templates' }
AntlrPharoTemplates >> tokenStartColumnEquals: i [

	<template: 'TokenStartColumnEquals'>
	^ 'recognizer tokenColumn = {1}' format: { i }
]

{ #category : 'templates' }
AntlrPharoTemplates >> tokenType: token of: parser [

	<template: 'ParserTokenType'>
	^ token
]

{ #category : 'templates' }
AntlrPharoTemplates >> true [

	<template: 'True'>
	^ 'true'
]

{ #category : 'templates' }
AntlrPharoTemplates >> value: a equals: b [
	"The parentheses show that this is no assignment."

	<template: 'ValEquals'>
	^ '({1}) = ({2})' format: {
			  a.
			  b }
]

{ #category : 'templates' }
AntlrPharoTemplates >> variable: n [
	"The argument of the rule. Java has a variable for it."

	<template: 'VarRef'>
	^ '$' , n
]

{ #category : 'templates' }
AntlrPharoTemplates >> walkListener: s [

	<template: 'WalkListener'>
	^ 'self walk: {1}.' format: { s }
]

{ #category : 'templates' }
AntlrPharoTemplates >> write: s [

	<template: 'write'>
	^ 'self write: ({1}).' format: { s }
]

{ #category : 'templates' }
AntlrPharoTemplates >> writeLine: s [

	<template: 'writeln'>
	^ 'self writeLine: ({1}).' format: { s }
]
