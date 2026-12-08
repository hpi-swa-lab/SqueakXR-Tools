Class {
	#name : #SRLiveTranscriberTest,
	#superclass : #TestCase,
	#instVars : [
		'transcriber',
		'socket',
		'finals',
		'errors',
		'previews'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> readyWithAudio [
	self receive: 'session.updated'.
	transcriber audioChunk: #[1 2 3 4].
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> receive: aType [
	self receive: aType with: #().
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> receive: aType with: associations [
	| event |
	event := Dictionary newFrom: associations.
	event at: 'type' put: aType.
	transcriber handleMessage: (STONJSON toString: event).
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> setUp [
	super setUp.
	socket := SRLiveTranscriberFakeSocket new.
	finals := OrderedCollection new.
	errors := OrderedCollection new.
	previews := OrderedCollection new.
	transcriber := SRLiveTranscriber new
		socket: socket;
		onFinal: [:text | finals add: text];
		onError: [:text | errors add: text];
		onPreview: [:text | previews add: text];
		yourself.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> tearDown [
	transcriber cancel.
	super tearDown.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testAudioWaitsForTheSession [
	transcriber audioChunk: #[1 2 3 4].
	self assert: #() equals: socket sentTypes.
	self receive: 'session.updated'.
	self assert: #('input_audio_buffer.append') equals: socket sentTypes.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testCancelSendsNoCommit [
	self readyWithAudio.
	transcriber cancel.
	self deny: (socket sentTypes includes: 'input_audio_buffer.commit').
	self assert: socket closed.
	self assert: finals isEmpty.
	self assert: errors isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testCompletedBeforeCommitIsIgnored [
	self readyWithAudio.
	self receive: 'conversation.item.input_audio_transcription.completed' with: {'transcript' -> 'early'}.
	self assert: finals isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testCompletedIsDeliveredOnce [
	self readyWithAudio.
	transcriber finish.
	2 timesRepeat: [self receive: 'conversation.item.input_audio_transcription.completed' with: {'transcript' -> 'Open a cube'}].
	self assert: #('Open a cube') equals: finals asArray.
	self assert: errors isEmpty.
	self assert: socket closed.
	self deny: (socket sentTypes includes: 'response.create').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testDeltasBuildThePreview [
	self receive: 'conversation.item.input_audio_transcription.delta' with: {'delta' -> 'Hallo '}.
	self receive: 'conversation.item.input_audio_transcription.delta' with: {'delta' -> 'world'}.
	self assert: 'Hallo world' equals: previews last.
	self assert: finals isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testFailureReportsAnErrorAndNoText [
	self readyWithAudio.
	transcriber finish.
	self receive: 'conversation.item.input_audio_transcription.failed' with: {'error' -> ({'message' -> 'bad audio'} as: Dictionary)}.
	self assert: finals isEmpty.
	self assert: 1 equals: errors size.
	self assert: (errors first includesSubstring: 'bad audio').
	self assert: socket closed.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testFinishWithoutAudioDoesNotCommit [
	self receive: 'session.updated'.
	transcriber finish.
	self deny: (socket sentTypes includes: 'input_audio_buffer.commit').
	self assert: 1 equals: errors size.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testReleaseBeforeTheSessionCommitsAfterTheAudio [
	transcriber audioChunk: #[1 2 3 4].
	transcriber finish.
	self assert: #() equals: socket sentTypes.
	self receive: 'session.updated'.
	self assert: #('input_audio_buffer.append' 'input_audio_buffer.commit') equals: socket sentTypes.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testServerErrorIsReported [
	self receive: 'error' with: {'error' -> ({'message' -> 'invalid session'} as: Dictionary)}.
	self assert: 1 equals: errors size.
	self assert: transcriber isDone.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testSessionIsTranscriptionOnly [
	| session input |
	session := transcriber sessionUpdate at: 'session'.
	input := (session at: 'audio') at: 'input'.
	self assert: 'transcription' equals: (session at: 'type').
	self deny: (session includesKey: 'model').
	self assert: 'gpt-live-transcribe' equals: ((input at: 'transcription') at: 'model').
	self assert: (input includesKey: 'turn_detection').
	self assert: nil equals: (input at: 'turn_detection').
	self assert: (SRLiveTranscriber url endsWith: '?intent=transcription').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberTest >> testTextForSubmissionIsOneLine [
	self
		assert: 'open a cube'
		equals: (SRPushToTranscribeButton textForSubmission: ' open a', (String with: Character cr with: Character lf), 'cube ').
]
