Class {
	#name : #SRApiUsageLogTest,
	#superclass : #TestCase,
	#instVars : [
		'records'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> setUp [
	super setUp.
	records := OrderedCollection new.
	SRApiUsageLog sink: [:record | records add: record].
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> tearDown [
	SRApiUsageLog sink: nil.
	super tearDown.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> testDictationIsOneRecord [
	| transcriber socket |
	socket := SRLiveTranscriberFakeSocket new.
	transcriber := SRLiveTranscriber new socket: socket; yourself.
	transcriber mark: 'start'.
	transcriber handleMessage: '{"type":"session.updated"}'.
	transcriber audioChunk: (ByteArray new: 48000).
	transcriber finish.
	transcriber handleMessage: '{"type":"conversation.item.input_audio_transcription.completed","transcript":"Open a cube","usage":{"type":"duration","seconds":1.0}}'.
	transcriber cancel.
	self assert: 1 equals: records size.
	self assert: 'completed' equals: (records first at: 'outcome').
	self assert: 1.0 equals: (records first at: 'audioSeconds').
	self assert: ((0.017 / 60) closeTo: (records first at: 'costUSD')).
	self assert: (records first at: 'finalAfterReleaseMs') notNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> testDurationCost [
	self
		assert: 0.017
		equals: (SRApiUsageLog
			costOfUsage: (Dictionary newFrom: {'type' -> 'duration'. 'seconds' -> 60})
			model: 'gpt-live-transcribe').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> testRealtimeTokenCostSeparatesCachedAudio [
	| usage |
	usage := STONJSON fromString: '{"input_tokens":1100,"output_tokens":200,"input_token_details":{"text_tokens":100,"audio_tokens":1000,"cached_tokens":500,"cached_tokens_details":{"text_tokens":0,"audio_tokens":500}},"output_token_details":{"text_tokens":50,"audio_tokens":150}}'.
	"100 text x 4 + 500 audio x 32 + 500 cached audio x 0.4 + 50 text out x 24 + 150 audio out x 64, per million"
	self
		assert: ((400 + 16000 + 200 + 1200 + 9600) / 1.0e6 closeTo: (SRApiUsageLog costOfUsage: usage model: 'gpt-realtime-2.1')).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> testTrackerLogsOneRecordPerUserMessageAndResponse [
	| tracker |
	tracker := SRRealtimeUsageTracker new model: 'gpt-realtime-2.1' transcriptionModel: 'gpt-4o-mini-transcribe'.
	tracker observe: (STONJSON fromString: '{"type":"input_audio_buffer.speech_started","item_id":"i1"}').
	tracker observe: (STONJSON fromString: '{"type":"input_audio_buffer.speech_stopped","item_id":"i1"}').
	tracker observe: (STONJSON fromString: '{"type":"response.created","response":{"id":"r1"}}').
	tracker observe: (STONJSON fromString: '{"type":"response.output_audio.delta","response_id":"r1"}').
	tracker observe: (STONJSON fromString: '{"type":"conversation.item.input_audio_transcription.completed","item_id":"i1","transcript":"hello","usage":{"type":"tokens","input_tokens":20,"output_tokens":5}}').
	tracker observe: (STONJSON fromString: '{"type":"response.done","response":{"id":"r1","status":"completed","output":[{"type":"message"}],"usage":{"input_tokens":100,"output_tokens":10,"input_token_details":{"audio_tokens":100},"output_token_details":{"audio_tokens":10}}}}').
	self assert: #('user-message' 'response') equals: (records collect: [:each | each at: 'kind']) asArray.
	self assert: 'hello' equals: (records first at: 'text').
	self assert: (records first at: 'costUSD') notNil.
	self assert: #('message') equals: (records last at: 'outputs').
	self assert: (records last at: 'durationMs') notNil.
	self assert: (records last at: 'firstAudioMs') notNil.
	tracker sessionEnded.
	self assert: 2 equals: (records last at: 'messages').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRApiUsageLogTest >> testUnknownModelHasNoCost [
	self assert: nil equals: (SRApiUsageLog costOfUsage: (Dictionary newFrom: {'input_tokens' -> 10}) model: 'unknown-model').
]
