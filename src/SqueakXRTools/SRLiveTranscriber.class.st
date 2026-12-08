"
Speech to text only: a gpt-live-transcribe transcription session straight to OpenAI, with the key read from a file outside the image on every connect. Never a conversational model, never response.create.
"
Class {
	#name : #SRLiveTranscriber,
	#superclass : #Object,
	#instVars : [
		'microphone',
		'socket',
		'lock',
		'pending',
		'ready',
		'finishRequested',
		'committed',
		'done',
		'sentAudio',
		'preview',
		'onPreview',
		'onFinal',
		'onError',
		'timeline',
		'audioBytes',
		'source'
	],
	#category : #'SqueakXRTools-PushToTranscribe',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #credentials,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:42'
}
SRLiveTranscriber class >> askForApiKey [
	"In the Morphic UI process: a modal request from the MCP or the XR world process would block it."
	WorldState addDeferredUIMessage: [self requestAndStoreApiKey].
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> eventHandlers [
	^ Dictionary newFrom: {
		'session.updated' -> #sessionUpdated:.
		'conversation.item.input_audio_transcription.delta' -> #transcriptDelta:.
		'conversation.item.input_audio_transcription.completed' -> #transcriptCompleted:.
		'conversation.item.input_audio_transcription.failed' -> #transcriptFailed:.
		'error' -> #serverError:}
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> finalTimeoutSeconds [
	^ 15
]

{
	#category : #credentials,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> keyFile [
	^ (OSProcess thisOSProcess environmentAt: 'USERPROFILE'), '\.config\squeakxr\openai-api-key'
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> keywords [
	^ #('Squeak' 'Smalltalk' 'SqueakXR' 'OpenCode' 'Morphic' 'SRWorld' 'SRObject')
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> messageOf: anEvent [
	| error |
	error := anEvent at: 'error' ifAbsent: [nil].
	^ (error isKindOf: Dictionary)
		ifTrue: [(error at: 'message' ifAbsent: ['unknown']) asString]
		ifFalse: ['unknown']
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> model [
	^ 'gpt-live-transcribe'
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> prompt [
	^ 'A developer dictating a request to a coding agent about Squeak/Smalltalk and SqueakXR, in German or English.'
]

{
	#category : #credentials,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> readApiKey [
	"Read on every connect, so the key never lives in the image."
	| path |
	path := self keyFile.
	(FileDirectory default fileExists: path) ifFalse: [^ nil].
	^ (FileStream readOnlyFileNamed: path do: [:stream | stream upToEnd]) asString withBlanksTrimmed
]

{
	#category : #credentials,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:42'
}
SRLiveTranscriber class >> requestAndStoreApiKey [
	| key |
	(FileDirectory default fileExists: self keyFile) ifTrue: [^ self].
	key := UIManager default requestPassword: 'OpenAI API key for push to transcribe'.
	key isEmptyOrNil ifTrue: [^ self].
	self storeApiKey: key asString withBlanksTrimmed.
]

{
	#category : #credentials,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:42'
}
SRLiveTranscriber class >> storeApiKey: aString [
	| path |
	aString isEmpty ifTrue: [^ self].
	path := self keyFile.
	FileDirectory default assureExistenceOfPath: (FileDirectory dirPathFor: path).
	FileStream forceNewFileNamed: path do: [:stream | stream nextPutAll: aString].
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> url [
	"Without a model in the URL: a model URL opens a conversation session instead."
	^ 'wss://api.openai.com/v1/realtime?intent=transcription'
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber class >> webSocketTo: aWssUrl apiKey: aKey [
	"WebClient class>>webSocket07:protocol: sends version 7 and no Authorization header; OpenAI wants version 13 and a bearer token."
	| url nonce client request response |
	url := aWssUrl copyReplaceAll: 'wss://' with: 'https://'.
	nonce := ((ByteArray new: 16) collect: [:each | 256 atRandom - 1]) base64Encoded.
	client := WebClient new.
	client initializeFromUrl: url.
	request := client requestWithUrl: url.
	request method: 'GET'.
	request headerAt: 'Upgrade' put: 'websocket'.
	request headerAt: 'Connection' put: 'Upgrade'.
	request headerAt: 'Sec-WebSocket-Key' put: nonce.
	request headerAt: 'Sec-WebSocket-Version' put: '13'.
	request headerAt: 'Authorization' put: 'Bearer ', aKey.
	response := client sendRequest: request.
	(response code = 101 and: [(WebUtils webSocketHash07: nonce) = (response headerAt: 'Sec-WebSocket-Accept')])
		ifFalse: [client close. ^ self error: 'OpenAI refused the connection: ', response code printString].
	^ WebSocket07 on: response stream
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> audioChunk: pcm [
	lock critical: [
		done ifTrue: [^ self].
		ready
			ifTrue: [self sendAudio: pcm]
			ifFalse: [pending add: pcm]].
]

{
	#category : #'usage log',
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> audioSeconds [
	^ audioBytes / (SRPushToTranscribeMicrophone rate * 2) asFloat
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRLiveTranscriber >> cancel [
	| wasDone |
	lock critical: [
		wasDone := done.
		done := true.
		microphone stop].
	self close.
	(wasDone not and: [timeline includesKey: 'connected'])
		ifTrue: [self logOutcome: 'cancelled' text: nil usage: nil error: nil].
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> close [
	| ws |
	ws := socket.
	socket := nil.
	ws ifNotNil: [[ws close] on: Error do: [:error | ]].
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> commit [
	committed ifTrue: [^ self].
	sentAudio ifFalse: [^ self fail: 'Nothing recorded.'].
	committed := true.
	self mark: 'committed'.
	self send: ({'type' -> 'input_audio_buffer.commit'} as: Dictionary).
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> fail: aString [
	lock critical: [
		done ifTrue: [^ self].
		done := true].
	microphone stop.
	self close.
	self logOutcome: 'failed' text: nil usage: nil error: aString.
	onError ifNotNil: [:block | block value: aString].
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> finish [
	"Stop listening; the final transcript follows once the server has all the audio."
	self mark: 'released'.
	microphone stop.
	lock critical: [
		done ifTrue: [^ self].
		finishRequested := true.
		ready ifTrue: [self commit]].
	self startDeadline.
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> handleMessage: aString [
	| event |
	event := STONJSON fromString: aString.
	(self class eventHandlers at: (event at: 'type' ifAbsent: [nil]) ifAbsent: [nil])
		ifNotNil: [:selector | self perform: selector with: event].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> initialize [
	super initialize.
	microphone := SRPushToTranscribeMicrophone new.
	lock := Mutex new.
	pending := OrderedCollection new.
	ready := false.
	finishRequested := false.
	committed := false.
	done := false.
	sentAudio := false.
	preview := ''.
	timeline := Dictionary new.
	audioBytes := 0.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> isDone [
	^ done
]

{
	#category : #'usage log',
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> logOutcome: anOutcome text: aText usage: usage error: anError [
	"Only real runs have a start mark; the tests feed events without one."
	(timeline includesKey: 'start') ifFalse: [^ self].
	Smalltalk at: #SRApiUsageLog ifPresent: [:log |
		log append: (self usageRecord: anOutcome text: aText usage: usage error: anError log: log)].
]

{
	#category : #'usage log',
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> mark: aName [
	timeline at: aName ifAbsentPut: [Time millisecondClockValue].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> onError: aBlock [
	onError := aBlock.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> onFinal: aBlock [
	onFinal := aBlock.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> onPreview: aBlock [
	onPreview := aBlock.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> preview [
	^ preview
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> send: aDictionary [
	| json |
	json := STONJSON toString: aDictionary.
	lock critical: [socket ifNotNil: [:ws | ws send: json]].
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> sendAudio: pcm [
	pcm isEmpty ifTrue: [^ self].
	sentAudio := true.
	audioBytes := audioBytes + pcm size.
	self send: ({'type' -> 'input_audio_buffer.append'. 'audio' -> pcm base64Encoded} as: Dictionary).
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> serverError: anEvent [
	self fail: 'OpenAI: ', (self class messageOf: anEvent).
]

{
	#category : #session,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> sessionUpdate [
	^ {'type' -> 'session.update'.
		'session' -> ({
			'type' -> 'transcription'.
			'audio' -> ({'input' -> ({
				'format' -> ({'type' -> 'audio/pcm'. 'rate' -> SRPushToTranscribeMicrophone rate} as: Dictionary).
				'transcription' -> ({
					'model' -> self class model.
					'languages' -> #('de' 'en').
					'delay' -> 'low'.
					'prompt' -> self class prompt.
					'keywords' -> self class keywords} as: Dictionary).
				'turn_detection' -> nil} as: Dictionary)} as: Dictionary)} as: Dictionary)} as: Dictionary
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> sessionUpdated: anEvent [
	self mark: 'sessionReady'.
	lock critical: [
		ready ifTrue: [^ self].
		ready := true.
		pending do: [:pcm | self sendAudio: pcm].
		pending := OrderedCollection new.
		finishRequested ifTrue: [self commit]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> socket: aWebSocket [
	socket := aWebSocket.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRLiveTranscriber >> source: aString [
	source := aString.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> start [
	"Waits on the network: call it from a background process. The microphone starts first, so speech before the socket is ready is kept."
	| opened key ws |
	self mark: 'start'.
	opened := false.
	lock critical: [
		done ifTrue: [^ self].
		opened := microphone start: [:pcm | self audioChunk: pcm]].
	opened ifFalse: [^ self fail: 'No microphone.'].
	key := self class readApiKey.
	key isEmptyOrNil ifTrue: [
		self class askForApiKey.
		^ self fail: 'No API key: enter it in the Squeak prompt.'].
	ws := [self class webSocketTo: self class url apiKey: key]
		on: Error do: [:error | ^ self fail: 'Could not connect: ', error messageText].
	key := nil.
	self mark: 'connected'.
	lock critical: [done ifFalse: [socket := ws]].
	socket == ws ifFalse: [[ws close] on: Error do: [:error | ]. ^ self].
	ws timeout: 120.
	ws onMessage: [:data | self handleMessage: data].
	ws onError: [:error | self fail: 'Connection error: ', error messageText].
	ws onClose: [self fail: 'Connection closed.'].
	[ws run] forkAt: Processor userInterruptPriority named: 'Live transcriber'.
	self send: self sessionUpdate.
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> startDeadline [
	[(Delay forSeconds: self class finalTimeoutSeconds) wait.
	 self fail: 'No transcript after ', self class finalTimeoutSeconds printString, ' s.']
		forkAt: Processor userBackgroundPriority named: 'Live transcriber deadline'.
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> transcriptCompleted: anEvent [
	| text |
	lock critical: [
		(done or: [committed not]) ifTrue: [^ self].
		done := true].
	self close.
	text := anEvent at: 'transcript' ifAbsent: [''].
	self logOutcome: 'completed' text: text usage: (anEvent at: 'usage' ifAbsent: [nil]) error: nil.
	onFinal ifNotNil: [:block | block value: text].
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRLiveTranscriber >> transcriptDelta: anEvent [
	| text |
	self mark: 'firstPreview'.
	lock critical: [
		done ifTrue: [^ self].
		preview := preview, (anEvent at: 'delta' ifAbsent: ['']).
		text := preview].
	onPreview ifNotNil: [:block | block value: text].
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRLiveTranscriber >> transcriptFailed: anEvent [
	self fail: 'Transcription failed: ', (self class messageOf: anEvent).
]

{
	#category : #'usage log',
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRLiveTranscriber >> usageRecord: anOutcome text: aText usage: usage error: anError log: log [
	| record now since cost |
	now := Time millisecondClockValue.
	since := [:from :to | ((timeline includesKey: from) and: [to isNil or: [timeline includesKey: to]])
		ifTrue: [(to ifNil: [now] ifNotNil: [timeline at: to]) - (timeline at: from)]].
	cost := log costOfUsage: usage model: self class model.
	record := Dictionary newFrom: {
		'source' -> (source ifNil: ['push-to-transcribe']).
		'kind' -> 'dictation'.
		'model' -> self class model.
		'outcome' -> anOutcome.
		'error' -> anError.
		'text' -> aText.
		'audioSeconds' -> (self audioSeconds roundTo: 0.01).
		'usage' -> usage.
		'costUSD' -> cost.
		'holdMs' -> (since value: 'start' value: 'released').
		'connectMs' -> (since value: 'start' value: 'connected').
		'sessionReadyMs' -> (since value: 'start' value: 'sessionReady').
		'firstPreviewMs' -> (since value: 'start' value: 'firstPreview').
		'finalAfterReleaseMs' -> (since value: 'released' value: nil).
		'totalMs' -> (since value: 'start' value: nil)}.
	(cost isNil and: [audioBytes > 0]) ifTrue: [
		record at: 'estimatedCostUSD' put: (log
			costOfUsage: (Dictionary newFrom: {'type' -> 'duration'. 'seconds' -> self audioSeconds})
			model: self class model)].
	^ record
]
