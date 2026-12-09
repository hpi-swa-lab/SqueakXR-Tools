Class {
	#name : #SRRealtimeAgentTest,
	#superclass : #TestCase,
	#instVars : [
		'agent',
		'logged'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgentTest >> setUp [
	agent := SRRealtimeAgent new.
	logged := OrderedCollection new.
	SRJsonLinesLog voiceEvents sink: [:record | logged add: record].
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgentTest >> tearDown [
	SRJsonLinesLog voiceEvents sink: nil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testEvaluateTool [
	self assert: '7' equals: (agent runTool: 'squeak_evaluate' arguments: '{"expression":"3 + 4"}').
	self assert: ((agent runTool: 'squeak_evaluate' arguments: '{"expression":"1/0"}') beginsWith: 'Error: ZeroDivide').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgentTest >> testEventsAreLogged [
	agent userTranscript: ({'transcript' -> ' hello '. 'item_id' -> 'item1'} as: Dictionary).
	agent transcriptDone: ({'transcript' -> 'Hi.'. 'item_id' -> 'item2'} as: Dictionary).
	agent toggleMute.
	self assert: #('user-transcript' 'assistant-transcript' 'mute') equals: (logged collect: [:each | each at: 'kind']) asArray.
	self assert: 'hello' equals: (logged first at: 'text').
	self assert: (logged last at: 'muted').
	self assert: (logged allSatisfy: [:each | (each at: 'source') = 'realtime-agent' and: [(each at: 'unixMs') isInteger]]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testResponseDoneListensAgain [
	agent handleMessage: '{"type":"input_audio_buffer.speech_stopped"}'.
	self assert: #thinking equals: agent state.
	agent handleMessage: '{"type":"response.done","response":{"output":[]}}'.
	self assert: #listening equals: agent state.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testSearchTool [
	self assert: ((agent runTool: 'squeak_search' arguments: '{"text":"RealtimeAgent"}') includesSubstring: 'SRRealtimeAgentApp').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testServerErrorIsShown [
	agent handleMessage: '{"type":"error","error":{"message":"Invalid value"}}'.
	self assert: 'Error: Invalid value' equals: agent transcript last value.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testSessionUpdateOffersEveryTool [
	| session names |
	session := (STONJSON fromString: (STONJSON toString: agent sessionUpdate)) at: 'session'.
	names := (session at: 'tools') collect: [:each | each at: 'name'].
	self assert: (SRRealtimeAgent toolSelectors keys asSet) equals: names asSet.
	self assert: 24000 equals: ((((session at: 'audio') at: 'input') at: 'format') at: 'rate').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testSourceTool [
	self assert: ((agent runTool: 'squeak_source' arguments: '{"class_name":"SRRealtimeAgent","selector":"connect"}') beginsWith: 'SRRealtimeAgent>>connect').
	self assert: ((agent runTool: 'squeak_source' arguments: '{"class_name":"SRRealtimeAgent class","selector":"eventHandlers"}') beginsWith: 'SRRealtimeAgent class>>eventHandlers').
	self assert: ((agent runTool: 'squeak_source' arguments: '{"class_name":"NoSuchClassAnywhere"}') beginsWith: 'Error').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testTranscriptKeepsTheUsersPlace [
	agent handleMessage: '{"type":"input_audio_buffer.committed","item_id":"u1"}'.
	agent handleMessage: '{"type":"response.output_audio_transcript.delta","item_id":"a1","delta":"Hel"}'.
	agent handleMessage: '{"type":"response.output_audio_transcript.delta","item_id":"a1","delta":"lo"}'.
	agent handleMessage: '{"type":"conversation.item.input_audio_transcription.completed","item_id":"u1","transcript":" Hi "}'.
	self assert: {#user -> 'Hi'. #assistant -> 'Hello'} equals: (agent transcript collect: [:each | each key -> each value]) asArray.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testUnknownEventsAreIgnored [
	agent handleMessage: '{"type":"session.updated","session":{}}'.
	self assert: agent transcript isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testUnknownTool [
	self assert: 'Error: no tool nope' equals: (agent runTool: 'nope' arguments: '{}').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgentTest >> testViewShowsStateAndTranscript [
	| view |
	agent add: #user text: 'Hello' item: nil.
	view := SRRealtimeAgentMorph on: agent.
	self assert: (view statusText beginsWith: 'Not connected').
	agent toggleMute.
	view refresh.
	self assert: (view statusText includesSubstring: 'mic muted').
]
