Class {
	#name : #SRRealtimeUsageTracker,
	#superclass : #Object,
	#instVars : [
		'model',
		'transcriptionModel',
		'connectedAt',
		'userTurns',
		'responses',
		'lastSpeechStoppedAt',
		'messages',
		'costUSD'
	],
	#classVars : [
		'Trackers'
	],
	#category : #'SqueakXRTools-ApiUsage'
}

{
	#category : #registry,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker class >> existingFor: anAgent [
	^ self trackers at: anAgent ifAbsent: [nil]
]

{
	#category : #registry,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker class >> startFor: anAgent [
	"Only real connections register, so tests that feed events to an agent log nothing."
	| tracker |
	tracker := self new model: anAgent model transcriptionModel: (self transcriptionModelOf: anAgent).
	self trackers at: anAgent put: tracker.
	^ tracker
]

{
	#category : #registry,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker class >> stopFor: anAgent [
	(self trackers removeKey: anAgent ifAbsent: [nil]) ifNotNil: [:tracker | tracker sessionEnded].
]

{
	#category : #registry,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker class >> trackers [
	^ Trackers ifNil: [Trackers := WeakIdentityKeyDictionary new]
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker class >> transcriptionModelOf: anAgent [
	^ [((((anAgent sessionUpdate at: 'session') at: 'audio') at: 'input') at: 'transcription') at: 'model']
		on: Error do: [:error | nil]
]

{
	#category : #session,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> connectedAfterMint: mintMs handshake: handshakeMs [
	connectedAt := Time millisecondClockValue.
	SRApiUsageLog append: ((self record: 'session-start' model: model usage: nil)
		at: 'mintMs' put: mintMs;
		at: 'handshakeMs' put: handshakeMs;
		yourself).
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> from: startMs to: endMs [
	^ (startMs notNil and: [endMs notNil]) ifTrue: [endMs - startMs]
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> log: aRecord [
	messages := messages + 1.
	(aRecord at: 'costUSD') ifNotNil: [:cost | costUSD := costUSD + cost].
	SRApiUsageLog append: aRecord.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> model: aModel transcriptionModel: aTranscriptionModel [
	model := aModel.
	transcriptionModel := aTranscriptionModel.
	userTurns := Dictionary new.
	responses := Dictionary new.
	messages := 0.
	costUSD := 0.
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> observe: anEvent [
	| type now |
	now := Time millisecondClockValue.
	type := anEvent at: 'type' ifAbsent: [^ self].
	type = 'input_audio_buffer.speech_started' ifTrue: [^ (self turnFor: anEvent) at: 'speechStartedAt' put: now].
	type = 'input_audio_buffer.speech_stopped' ifTrue: [
		lastSpeechStoppedAt := now.
		^ (self turnFor: anEvent) at: 'speechStoppedAt' put: now].
	type = 'conversation.item.input_audio_transcription.completed' ifTrue: [^ self userMessage: anEvent at: now].
	type = 'response.created' ifTrue: [
		^ responses
			at: ((anEvent at: 'response' ifAbsent: [Dictionary new]) at: 'id' ifAbsent: [nil])
			put: (Dictionary newFrom: {'createdAt' -> now})].
	type = 'response.output_audio.delta' ifTrue: [
		^ (responses at: (anEvent at: 'response_id' ifAbsent: [nil]) ifAbsent: [nil])
			ifNotNil: [:times | times at: 'firstAudioAt' ifAbsentPut: [now]]].
	type = 'response.done' ifTrue: [^ self response: anEvent at: now].
	type = 'error' ifTrue: [
		SRApiUsageLog append: ((self record: 'error' model: model usage: nil)
			at: 'error' put: (anEvent at: 'error' ifAbsent: [nil]);
			yourself)].
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> record: aKind model: aModel usage: usage [
	^ Dictionary newFrom: {
		'source' -> 'realtime-agent'.
		'kind' -> aKind.
		'model' -> aModel.
		'usage' -> usage.
		'costUSD' -> (SRApiUsageLog costOfUsage: usage model: aModel)}
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> response: anEvent at: now [
	| response times createdAt record |
	response := anEvent at: 'response' ifAbsent: [Dictionary new].
	times := responses removeKey: (response at: 'id' ifAbsent: [nil]) ifAbsent: [Dictionary new].
	createdAt := times at: 'createdAt' ifAbsent: [nil].
	record := self record: 'response' model: model usage: (response at: 'usage' ifAbsent: [nil]).
	record at: 'status' put: (response at: 'status' ifAbsent: [nil]).
	record at: 'outputs' put: (((response at: 'output' ifAbsent: [#()]) ifNil: [#()]) collect: [:item | item at: 'type' ifAbsent: ['?']]) asArray.
	record at: 'startAfterSpeechMs' put: (self from: lastSpeechStoppedAt to: createdAt).
	record at: 'firstAudioMs' put: (self from: createdAt to: (times at: 'firstAudioAt' ifAbsent: [nil])).
	record at: 'durationMs' put: (self from: createdAt to: now).
	self log: record.
]

{
	#category : #session,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> sessionEnded [
	SRApiUsageLog append: ((self record: 'session-end' model: model usage: nil)
		at: 'messages' put: messages;
		at: 'sessionCostUSD' put: costUSD;
		at: 'durationMs' put: (connectedAt ifNotNil: [:t | Time millisecondsSince: t]);
		yourself).
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> turnFor: anEvent [
	^ userTurns at: (anEvent at: 'item_id' ifAbsent: ['?']) ifAbsentPut: [Dictionary new]
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRRealtimeUsageTracker >> userMessage: anEvent at: now [
	| times record |
	times := userTurns removeKey: (anEvent at: 'item_id' ifAbsent: ['?']) ifAbsent: [Dictionary new].
	record := self record: 'user-message' model: transcriptionModel usage: (anEvent at: 'usage' ifAbsent: [nil]).
	record at: 'speechMs' put: (self from: (times at: 'speechStartedAt' ifAbsent: [nil]) to: (times at: 'speechStoppedAt' ifAbsent: [nil])).
	record at: 'transcriptAfterSpeechMs' put: (self from: (times at: 'speechStoppedAt' ifAbsent: [nil]) to: now).
	record at: 'text' put: (anEvent at: 'transcript' ifAbsent: ['']).
	self log: record.
]
