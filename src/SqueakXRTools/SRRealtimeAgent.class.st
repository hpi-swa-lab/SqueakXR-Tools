"
A voice conversation with an OpenAI Realtime model. OpenCode holds the API key and hands out a one-minute token (POST /api/experimental/voice/session); the model calls tools in this image directly and hands system changes to an OpenCode session.
"
Class {
	#name : #SRRealtimeAgent,
	#superclass : #Object,
	#instVars : [
		'model',
		'voice',
		'instructions',
		'socket',
		'sendMutex',
		'microphone',
		'speaker',
		'state',
		'transcript',
		'items',
		'responseActive',
		'audioItem',
		'pendingAnnouncements',
		'targetSessionId',
		'muted',
		'echoGuard',
		'version'
	],
	#category : #'SqueakXRTools-Realtime',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent class >> defaultInstructions [
	^ 'You are a voice assistant inside the user''s running Squeak/Smalltalk image, the Windows SqueakXR image. The user talks to you, often while wearing a VR headset. Keep spoken answers short: one or two sentences, plain words, no code read aloud.

Your tools work directly in the image:
- squeak_search and squeak_source: read the code. For questions about classes and methods, read the code; never answer from memory.
- squeak_evaluate: run a Smalltalk expression in the live image.
- opencode_send: hand work to the coding session (an OpenCode agent). It is slower but careful, and its changes go through git.

Do it yourself, quickly: questions about the code, looking at live objects, small changes to live objects (create an object, change colour, position, size, name or text, move something, remove something you created).

Hand it to the coding session with opencode_send: any change to the system itself (adding, changing or removing classes, methods, instance variables, categories), anything with files, git, tests, builds, native libraries or the VM, and work that takes more than a few steps. When unsure, hand it off. Write a clear, complete request, then tell the user it is on its way. When the session finishes, you are told its reply; then summarise it for the user in a sentence or two.

Evaluating safely:
- One short expression per call that answers a small summary string, never a large object.
- Never run anything that opens a dialog: confirm:, request:, inform:, chooseFrom:, debuggers, deprecated methods. Wrap anything that might fail: [ ... ] on: Error do: [:error | ''Error: '', error messageText].
- Every expression must finish within a few seconds.
- The XR world: SRWorld current answers the running world, or nil. Never create or start an SRWorld. Never store a world or anything in it in a global variable; use temporaries.
- SRObjects are not Morphs: use addChild:, children and remove. Positions are in metres as x @ y @ z with y up. Example: | world cube | world := SRWorld current. cube := SRCube new. cube color: Color green; position: 0 @ 1.5 @ -2; name: ''voice-cube-1''. world addChild: cube. ''added voice-cube-1''
- Name everything you create starting with "voice-".
- Never save or snapshot the image. Ask before removing or changing something you did not create.

When something fails, say so in one sentence with the reason.'
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:50'
}
SRRealtimeAgent class >> eventHandlers [
	^ {
		'input_audio_buffer.speech_started' -> #speechStarted:.
		'input_audio_buffer.speech_stopped' -> #speechStopped:.
		'input_audio_buffer.committed' -> #userItemCommitted:.
		'conversation.item.input_audio_transcription.completed' -> #userTranscript:.
		'response.created' -> #responseCreated:.
		'response.output_audio.delta' -> #audioDelta:.
		'response.output_audio_transcript.delta' -> #transcriptDelta:.
		'response.output_audio_transcript.done' -> #transcriptDone:.
		'response.done' -> #responseDone:.
		'error' -> #serverError:} as: Dictionary
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent class >> toolSelectors [
	^ {
		'squeak_search' -> #searchTool:.
		'squeak_source' -> #sourceTool:.
		'squeak_evaluate' -> #evaluateTool:.
		'opencode_send' -> #sendTool:} as: Dictionary
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent class >> webSocketTo: aWssUrl token: aToken [
	"WebClient class>>webSocket07:protocol: sends version 7 and no Authorization header; OpenAI wants version 13 and a bearer token. The frames are the same."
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
	request headerAt: 'Authorization' put: 'Bearer ', aToken.
	response := client sendRequest: request.
	(response code = 101 and: [(WebUtils webSocketHash07: nonce) = (response headerAt: 'Sec-WebSocket-Accept')])
		ifFalse: [client close. ^ self error: 'The Realtime API refused the connection: ', response code printString].
	^ WebSocket07 on: response stream
]

{
	#category : #transcript,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> add: aRole text: aString item: anItemId [
	"Answers the entry; an entry for the same item is updated in place."
	| entry |
	entry := anItemId ifNotNil: [items at: anItemId ifAbsent: [nil]].
	entry
		ifNil: [
			entry := aRole -> aString.
			transcript addLast: entry.
			anItemId ifNotNil: [items at: anItemId put: entry].
			transcript size > 200 ifTrue: [transcript removeFirst]]
		ifNotNil: [entry value: aString].
	version := version + 1.
	^ entry
]

{
	#category : #'hand-off',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> announce: aString [
	"A response cannot start while another runs; #responseDone: announces it then."
	self add: #note text: (self shorten: aString to: 300) item: nil.
	sendMutex critical: [pendingAnnouncements addLast: aString].
	responseActive ifFalse: [self announcePending].
]

{
	#category : #'hand-off',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> announcePending [
	sendMutex critical: [
		pendingAnnouncements isEmpty ifTrue: [^ self].
		[pendingAnnouncements isEmpty] whileFalse: [
			self send: ({
				'type' -> 'conversation.item.create'.
				'item' -> ({
					'type' -> 'message'.
					'role' -> 'system'.
					'content' -> {{'type' -> 'input_text'. 'text' -> pendingAnnouncements removeFirst} as: Dictionary}} as: Dictionary)} as: Dictionary)].
		self send: ({'type' -> 'response.create'} as: Dictionary)].
]

{
	#category : #'hand-off',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> announceReplyOf: aSessionId [
	"A session is listed in /api/session/active while it works."
	| seenBusy deadline busy |
	seenBusy := false.
	deadline := Time millisecondClockValue + 15000.
	[socket notNil] whileTrue: [
		(Delay forSeconds: 2) wait.
		busy := (self service get: '/api/session/active') includesKey: aSessionId.
		busy ifTrue: [seenBusy := true].
		(busy not and: [seenBusy or: [Time millisecondClockValue > deadline]]) ifTrue: [
			^ self announce: 'The coding session finished. Its reply: ', (self lastReplyOf: aSessionId)]].
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> audioDelta: event [
	audioItem = (event at: 'item_id') ifFalse: [
		audioItem := event at: 'item_id'.
		speaker startItem].
	speaker play: (Base64MimeConverter mimeDecodeToBytes: (event at: 'delta') readStream) contents.
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> changed [
	version := version + 1.
	super changed.
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRRealtimeAgent >> connect [
	"Waits on the network: call it from a background process."
	| transport started minted |
	self isConnected ifTrue: [^ self].
	state := #connecting.
	self changed.
	[started := Time millisecondClockValue.
	 transport := self mintTransport.
	 minted := Time millisecondClockValue.
	 socket := self class webSocketTo: (transport at: 'url') token: (transport at: 'token').
	 Smalltalk at: #SRRealtimeUsageTracker ifPresent: [:tracker |
		(tracker startFor: self) connectedAfterMint: minted - started handshake: (Time millisecondsSince: minted)].
	 "A quiet room sends nothing, and the stream would time out after 30 s."
	 socket timeout: 24 * 3600.
	 socket onMessage: [:data | self handleMessage: data].
	 socket onError: [:error | self note: 'Connection error: ', error messageText].
	 socket onClose: [self connectionClosed].
	 [socket run] forkAt: Processor userInterruptPriority named: 'Realtime agent'.
	 self send: self sessionUpdate.
	 speaker open ifFalse: [self note: 'No audio output: the preference Audio enabled is off.'].
	 (microphone start: [:pcm | self microphoneChunk: pcm]) ifFalse: [self note: 'No microphone.'].
	 state := #listening.
	 self note: 'Connected to ', model, '.']
		on: Error do: [:error |
			self note: 'Could not connect: ', error messageText.
			self disconnect].
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRRealtimeAgent >> connectionClosed [
	socket ifNil: [^ self].
	Smalltalk at: #SRRealtimeUsageTracker ifPresent: [:tracker | tracker stopFor: self].
	socket := nil.
	microphone stop.
	speaker stop.
	state := #disconnected.
	self note: 'The connection closed.'.
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> describe: aClass [
	^ String streamContents: [:stream |
		stream nextPutAll: aClass definition; cr; cr.
		aClass isMeta ifFalse: [stream nextPutAll: aClass comment asString; cr; cr].
		aClass organization categories do: [:category |
			stream nextPutAll: category; nextPutAll: ': '.
			(aClass organization listAtCategoryNamed: category) do: [:each | stream nextPutAll: each] separatedBy: [stream space].
			stream cr]]
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> disconnect [
	| ws |
	Smalltalk at: #SRRealtimeUsageTracker ifPresent: [:tracker | tracker stopFor: self].
	microphone stop.
	speaker close.
	ws := socket.
	socket := nil.
	ws ifNotNil: [[ws close] on: Error do: [:error | ]].
	responseActive := false.
	state := #disconnected.
	self log: 'disconnected' with: #().
	self changed.
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> evaluateTool: arguments [
	"Answers false to confirmations: a dialog would wait for a click nobody gives."
	| result |
	result := [[Compiler evaluate: (arguments at: 'expression')]
		valueSupplyingAnswers: #(#('*' false))]
			on: Warning do: [:warning | warning resume: true].
	^ self shorten: result printString to: 2000
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:49'
}
SRRealtimeAgent >> handleMessage: aString [
	| event |
	event := STONJSON fromString: aString.
	Smalltalk at: #SRRealtimeUsageTracker ifPresent: [:tracker |
		(tracker existingFor: self) ifNotNil: [:each | each observe: event]].
	(self class eventHandlers at: (event at: 'type') ifAbsent: [^ self])
		ifNotNil: [:selector | self perform: selector with: event].
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> hasEchoGuard [
	^ echoGuard
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> initialize [
	super initialize.
	model := 'gpt-realtime-2.1'.
	voice := 'marin'.
	sendMutex := Mutex new.
	microphone := SRRealtimeMicrophone new.
	speaker := SRRealtimeSpeaker new.
	transcript := OrderedCollection new.
	items := Dictionary new.
	pendingAnnouncements := OrderedCollection new.
	responseActive := false.
	muted := false.
	echoGuard := true.
	version := 0.
	state := #disconnected.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> instructions [
	^ instructions ifNil: [self class defaultInstructions]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> instructions: aString [
	instructions := aString.
]

{
	#category : #sending,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> interrupt [
	self log: 'interrupt' with: {'responseActive' -> responseActive}.
	responseActive ifTrue: [self send: ({'type' -> 'response.cancel'} as: Dictionary)].
	self truncateAudio.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> isConnected [
	^ socket notNil
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> isMuted [
	^ muted
]

{
	#category : #'hand-off',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> lastReplyOf: aSessionId [
	| reply |
	reply := (self service messagesOf: aSessionId newest: 10)
		detect: [:message | (message at: 'type') = 'assistant' and: [(self textOf: message) notEmpty]]
		ifNone: [^ '(no text)'].
	^ self shorten: (self textOf: reply) to: 2000
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> log: aKind with: someAssociations [
	Smalltalk at: #SRJsonLinesLog ifPresent: [:log |
		log voiceEvents append: (someAssociations as: Dictionary) source: 'realtime-agent' kind: aKind].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> micLevel [
	^ (muted or: [microphone isRunning not]) ifTrue: [0] ifFalse: [microphone level]
]

{
	#category : #sending,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> microphoneChunk: pcm [
	"The echo guard keeps the model from hearing itself through the speakers; then only the Interrupt button interrupts it."
	(muted or: [echoGuard and: [speaker isPlaying]]) ifTrue: [^ self].
	self send: ({'type' -> 'input_audio_buffer.append'. 'audio' -> pcm base64Encoded} as: Dictionary).
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> mintTransport [
	"OpenCode holds the OpenAI key and hands out a token that is good for one minute."
	^ ((self service
		post: '/api/experimental/voice/session'
		json: ({
			'model' -> model.
			'session' -> ({'type' -> 'realtime'} as: Dictionary).
			'transport' -> ({'type' -> 'websocket'} as: Dictionary)} as: Dictionary))
				at: 'data') at: 'transport'
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> model [
	^ model
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> model: aString [
	"One of the openai-realtime models of GET /api/experimental/voice/models, used from the next connect on."
	model := aString.
]

{
	#category : #transcript,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> note: aString [
	self add: #note text: aString item: nil.
	self log: 'note' with: {'text' -> aString}.
	self changed.
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> pcmFormat [
	"A new one each time: STONJSON refuses a dictionary it has written already."
	^ {'type' -> 'audio/pcm'. 'rate' -> SRRealtimeMicrophone rate} as: Dictionary
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> responseCreated: event [
	responseActive := true.
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> responseDone: event [
	| calls |
	responseActive := false.
	calls := ((event at: 'response') at: 'output' ifAbsent: [#()])
		select: [:item | (item at: 'type') = 'function_call'].
	calls isEmpty ifFalse: [^ self runToolCalls: calls].
	state := #listening.
	self changed.
	self announcePending.
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> runTool: aName arguments: aJsonString [
	"A tool still running after 10 s keeps running; the model hears that instead of waiting."
	| selector done output |
	selector := self class toolSelectors at: aName ifAbsent: [^ 'Error: no tool ', aName].
	done := Semaphore new.
	[output := [self perform: selector with: (STONJSON fromString: aJsonString)]
		on: Error do: [:error | 'Error: ', error description].
	 done signal] forkAt: Processor activePriority named: 'Realtime agent tool ', aName.
	(done waitTimeoutSeconds: 10) ifTrue: [^ 'Still running after 10 seconds; it continues in the background.'].
	^ output asString
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> runToolCalls: calls [
	"Below the world's priority, like an MCP evaluation."
	state := #working.
	self changed.
	[calls do: [:call | | entry started output |
		self log: 'tool-call' with: {
			'name' -> (call at: 'name').
			'callId' -> (call at: 'call_id').
			'arguments' -> (call at: 'arguments')}.
		entry := self add: #tool text: (call at: 'name'), ' ', (self shorten: (call at: 'arguments') to: 160) item: nil.
		started := Time millisecondClockValue.
		output := self runTool: (call at: 'name') arguments: (call at: 'arguments').
		self log: 'tool-result' with: {
			'name' -> (call at: 'name').
			'callId' -> (call at: 'call_id').
			'output' -> output.
			'ms' -> (Time millisecondsSince: started)}.
		entry value: entry value, ' -> ', (self shorten: output to: 120).
		self send: ({
			'type' -> 'conversation.item.create'.
			'item' -> ({
				'type' -> 'function_call_output'.
				'call_id' -> (call at: 'call_id').
				'output' -> output} as: Dictionary)} as: Dictionary)].
	 self send: ({'type' -> 'response.create'} as: Dictionary)]
		forkAt: Processor userBackgroundPriority
		named: 'Realtime agent tools'.
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> searchTool: arguments [
	| text classes selectors |
	text := arguments at: 'text'.
	classes := ((Smalltalk allClasses select: [:each | each name includesSubstring: text caseSensitive: false])
		collect: [:each | each name]) asSortedCollection asArray.
	selectors := (Symbol selectorsContaining: text) asSortedCollection asArray.
	^ String streamContents: [:stream |
		stream nextPutAll: 'Classes: '.
		(classes first: (classes size min: 30)) do: [:each | stream nextPutAll: each] separatedBy: [stream nextPutAll: ', '].
		classes size > 30 ifTrue: [stream nextPutAll: ' (', classes size printString, ' in all)'].
		stream cr; nextPutAll: 'Selectors: '.
		(selectors first: (selectors size min: 30))
			do: [:each | | classNames |
				classNames := (SystemNavigation default allImplementorsOf: each) collect: [:method | method classSymbol].
				stream nextPutAll: each; nextPutAll: ' in '.
				(classNames first: (classNames size min: 3)) do: [:name | stream nextPutAll: name] separatedBy: [stream space]]
			separatedBy: [stream nextPutAll: '; '].
		selectors size > 30 ifTrue: [stream nextPutAll: ' (', selectors size printString, ' in all)']]
]

{
	#category : #sending,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> send: aDictionary [
	| json |
	json := STONJSON toString: aDictionary.
	sendMutex critical: [socket ifNotNil: [:ws | ws send: json]].
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> sendTool: arguments [
	| id |
	id := self targetSessionId ifNil: [^ 'Error: there is no OpenCode session to send to. Ask the user to open the OpenCode terminal in XR.'].
	self service
		post: '/api/session/', id, '/prompt'
		json: ({'text' -> (arguments at: 'message'). 'delivery' -> 'queue'} as: Dictionary).
	[self announceReplyOf: id] forkAt: Processor userBackgroundPriority named: 'Realtime agent hand-off'.
	^ 'Sent to the coding session. Its reply will be announced when it is done.'
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> serverError: event [
	self note: 'Error: ', ((event at: 'error') at: 'message' ifAbsent: [event printString]).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> service [
	^ OpenCodeService current
]

{
	#category : #connecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> sessionUpdate [
	^ {
		'type' -> 'session.update'.
		'session' -> ({
			'type' -> 'realtime'.
			'instructions' -> self instructions.
			'output_modalities' -> #('audio').
			'audio' -> ({
				'input' -> ({
					'format' -> self pcmFormat.
					'transcription' -> ({'model' -> 'gpt-4o-mini-transcribe'} as: Dictionary).
					'noise_reduction' -> ({'type' -> 'far_field'} as: Dictionary).
					'turn_detection' -> ({
						'type' -> 'semantic_vad'.
						'create_response' -> true.
						'interrupt_response' -> true} as: Dictionary)} as: Dictionary).
				'output' -> ({'format' -> self pcmFormat. 'voice' -> voice} as: Dictionary)} as: Dictionary).
			'tools' -> self toolDefinitions.
			'tool_choice' -> 'auto'} as: Dictionary)} as: Dictionary
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> shorten: aString to: aSize [
	^ aString size > aSize ifTrue: [(aString first: aSize), '...'] ifFalse: [aString]
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> sourceTool: arguments [
	| words class selector method |
	words := (arguments at: 'class_name') substrings.
	class := (Smalltalk classNamed: words first) ifNil: [^ 'Error: no class ', words first].
	(words size > 1 and: [words second = 'class']) ifTrue: [class := class class].
	selector := (arguments at: 'selector' ifAbsent: [nil]) ifNotNil: [:each | each withBlanksTrimmed].
	(selector isNil or: [selector isEmpty]) ifTrue: [^ self shorten: (self describe: class) to: 6000].
	method := (class lookupSelector: selector asSymbol) ifNil: [^ 'Error: ', class name, ' does not understand ', selector].
	^ self shorten: method methodClass name, '>>', method getSource asString to: 6000
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> speechStarted: event [
	state := #hearing.
	self log: 'speech-started' with: {
		'item' -> (event at: 'item_id' ifAbsent: [nil]).
		'audioStartMs' -> (event at: 'audio_start_ms' ifAbsent: [nil])}.
	self truncateAudio.
	self changed.
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> speechStopped: event [
	state := #thinking.
	self log: 'speech-stopped' with: {
		'item' -> (event at: 'item_id' ifAbsent: [nil]).
		'audioEndMs' -> (event at: 'audio_end_ms' ifAbsent: [nil])}.
	self changed.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> state [
	(state == #disconnected or: [state == #connecting]) ifTrue: [^ state].
	speaker isPlaying ifTrue: [^ #speaking].
	^ state
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> targetSessionId [
	"Unless set: the session shown by an OpenCode terminal in the running world."
	| world |
	targetSessionId ifNotNil: [^ targetSessionId].
	world := SRWorld current ifNil: [^ nil].
	SROpenCode allInstancesDo: [:each |
		(each world == world and: [each terminalId notNil]) ifTrue: [
			((OpenCodeService terminalState: each terminalId) ifNotNil: [:terminal | terminal at: 'sessionID' ifAbsent: [nil]])
				ifNotNil: [:id | ^ id]]].
	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> targetSessionId: aSessionId [
	targetSessionId := aSessionId.
]

{
	#category : #'hand-off',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> textOf: aMessage [
	^ String streamContents: [:stream |
		(aMessage at: 'content' ifAbsent: [#()]) do: [:part |
			(part at: 'type' ifAbsent: [nil]) = 'text' ifTrue: [stream nextPutAll: (part at: 'text' ifAbsent: [''])]]]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> toggleEchoGuard [
	echoGuard := echoGuard not.
	self log: 'echo-guard' with: {'on' -> echoGuard}.
	self note: (echoGuard
		ifTrue: ['Echo guard on: the microphone pauses while I speak.']
		ifFalse: ['Echo guard off: you can interrupt by voice. Use headphones, or I hear myself.']).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> toggleMute [
	muted := muted not.
	self log: 'mute' with: {'muted' -> muted}.
	self changed.
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> tool: aName description: aString parameters: someAssociations required: someNames [
	^ {
		'type' -> 'function'.
		'name' -> aName.
		'description' -> aString.
		'parameters' -> ({
			'type' -> 'object'.
			'properties' -> (someAssociations
				inject: Dictionary new
				into: [:properties :each |
					properties
						at: each key put: ({'type' -> 'string'. 'description' -> each value} as: Dictionary);
						yourself]).
			'required' -> someNames} as: Dictionary)} as: Dictionary
]

{
	#category : #tools,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> toolDefinitions [
	^ {
		self tool: 'squeak_search'
			description: 'Find classes and selectors in the Squeak image whose names contain a text, case-insensitive.'
			parameters: {'text' -> 'Part of a class name or selector, e.g. Cube or addChild'}
			required: #('text').
		self tool: 'squeak_source'
			description: 'Read code: a method''s source, or for a class without selector its definition, comment and selectors.'
			parameters: {'class_name' -> 'e.g. SRObject, or SRWorld class for the class side'. 'selector' -> 'e.g. addChild: (optional)'}
			required: #('class_name').
		self tool: 'squeak_evaluate'
			description: 'Run one short Smalltalk expression in the live image and answer its printString.'
			parameters: {'expression' -> 'Smalltalk code; answer a short summary string'}
			required: #('expression').
		self tool: 'opencode_send'
			description: 'Hand a request to the OpenCode coding session. Answers at once; its reply is announced when it is done.'
			parameters: {'message' -> 'The complete request, with everything the coding agent needs to know'}
			required: #('message')}
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> transcript [
	^ transcript
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> transcriptDelta: event [
	| entry |
	entry := items at: (event at: 'item_id') ifAbsent: [
		self add: #assistant text: '' item: (event at: 'item_id')].
	entry value: entry value, (event at: 'delta').
	version := version + 1.
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> transcriptDone: event [
	self add: #assistant text: (event at: 'transcript') item: (event at: 'item_id').
	self log: 'assistant-transcript' with: {'text' -> (event at: 'transcript'). 'item' -> (event at: 'item_id')}.
]

{
	#category : #sending,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> truncateAudio [
	"Cuts what the user did not hear from the conversation; otherwise the model believes it was said."
	| item heard |
	item := audioItem.
	audioItem := nil.
	(item isNil or: [speaker isPlaying not]) ifTrue: [^ speaker stop].
	heard := speaker playedMilliseconds.
	speaker stop.
	self send: ({
		'type' -> 'conversation.item.truncate'.
		'item_id' -> item.
		'content_index' -> 0.
		'audio_end_ms' -> heard} as: Dictionary).
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:44'
}
SRRealtimeAgent >> userItemCommitted: event [
	"Holds the user's place in the transcript: the transcription arrives after the answer has started."
	self add: #user text: '...' item: (event at: 'item_id').
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRRealtimeAgent >> userTranscript: event [
	| text |
	text := (event at: 'transcript') withBlanksTrimmed.
	self add: #user text: text item: (event at: 'item_id').
	self log: 'user-transcript' with: {'text' -> text. 'item' -> (event at: 'item_id')}.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> version [
	"Changes whenever the transcript or the state does."
	^ version
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:45'
}
SRRealtimeAgent >> voice: aString [
	voice := aString.
]
