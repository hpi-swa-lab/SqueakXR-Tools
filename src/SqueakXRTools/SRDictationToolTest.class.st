Class {
	#name : #SRDictationToolTest,
	#superclass : #TestCase,
	#instVars : [
		'logged'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolTest >> setUp [
	logged := OrderedCollection new.
	SRJsonLinesLog voiceEvents sink: [:record | logged add: record].
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolTest >> tearDown [
	SRJsonLinesLog voiceEvents sink: nil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationToolTest >> testBackspaceDeletesTheLastWordAndItsSpace [
	self assert: 5 equals: (SRDictationToolPreview deleteCountFor: 'open a cube').
	self assert: 6 equals: (SRDictationToolPreview deleteCountFor: 'open a cube ').
	self assert: 4 equals: (SRDictationToolPreview deleteCountFor: 'open').
	self assert: 0 equals: (SRDictationToolPreview deleteCountFor: '').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationToolTest >> testCancelBeforeConnectingLogsNothing [
	| records transcriber |
	records := OrderedCollection new.
	SRApiUsageLog sink: [:record | records add: record].
	[transcriber := SRLiveTranscriber new source: 'dictation-tool'; yourself.
	 transcriber mark: 'start'.
	 transcriber cancel]
		ensure: [SRApiUsageLog sink: nil].
	self assert: records isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationToolTest >> testDictationsAreJoinedWithOneSpace [
	self assert: 'hello' equals: (SRDictationToolPreview textToAppend: 'hello' after: '').
	self assert: ' world' equals: (SRDictationToolPreview textToAppend: 'world' after: 'hello').
	self assert: 'world' equals: (SRDictationToolPreview textToAppend: 'world' after: 'hello ').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolTest >> testGesturesAreLogged [
	| preview |
	preview := SRDictationToolPreview new.
	preview cancelRecording.
	preview deleteLastWord.
	self assert: #('cancel' 'delete-word') equals: (logged collect: [:each | each at: 'kind']) asArray.
	self assert: (logged allSatisfy: [:each | (each at: 'source') = 'dictation-tool']).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationToolTest >> testTheToolIsInTheToolsMenu [
	self assert: ((SRMenuRegistry current registry) anySatisfy: [:each |
		each label = 'Dictation tool' and: [each path = #(world tools)]]).
]
