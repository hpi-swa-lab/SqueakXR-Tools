Class {
	#name : #SRDictationToolPreview,
	#superclass : #SRObject,
	#instVars : [
		'marker',
		'field',
		'state',
		'transcriber',
		'pressStart',
		'triggerWasPressed',
		'squeezeWasPressed',
		'previewText',
		'pendingText',
		'pendingError',
		'message',
		'messageUntil',
		'typed',
		'focusTarget'
	],
	#category : #'SqueakXRTools-PushToTranscribe'
}

{
	#category : #text,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview class >> deleteCountFor: aString [
	"The last word with the separators around it, so that deleting it leaves no trailing space."
	| n |
	n := aString size.
	[n > 0 and: [(aString at: n) isSeparator]] whileTrue: [n := n - 1].
	[n > 0 and: [(aString at: n) isSeparator not]] whileTrue: [n := n - 1].
	[n > 0 and: [(aString at: n) isSeparator]] whileTrue: [n := n - 1].
	^ aString size - n
]

{
	#category : #help,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:53'
}
SRDictationToolPreview class >> idleHelp [
	^ 'hold: talk  tap: delete word  squeeze: Enter'
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview class >> maximumSeconds [
	^ 60
]

{
	#category : #help,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:53'
}
SRDictationToolPreview class >> recordingHelp [
	^ 'squeeze: cancel'
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview class >> tapMilliseconds [
	^ 300
]

{
	#category : #text,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview class >> textToAppend: aString after: typedString [
	^ (typedString notEmpty and: [typedString last isSeparator not])
		ifTrue: [' ', aString]
		ifFalse: [aString]
]

{
	#category : #display,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationToolPreview >> becomeIdle: aStringOrNil [
	previewText := ''.
	message := aStringOrNil.
	messageUntil := Time millisecondClockValue + 4000.
	self state: #idle.
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> cancelRecording [
	self log: 'cancel' with: {'holdMs' -> (pressStart ifNotNil: [Time millisecondsSince: pressStart])}.
	transcriber ifNotNil: [:each | each cancel].
	transcriber := nil.
	self becomeIdle: 'Cancelled.'.
]

{
	#category : #typing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> deleteLastWord [
	"Only text this tool typed into the current focus: the field's own contents are not readable from here."
	| focus count |
	focus := self keyboardFocus.
	(focus notNil and: [focus == focusTarget and: [typed notEmpty]])
		ifFalse: [
			self log: 'delete-word' with: {'deleted' -> ''}.
			^ self becomeIdle: 'Nothing dictated to delete.'].
	count := self class deleteCountFor: typed.
	self log: 'delete-word' with: {'deleted' -> (typed last: count)}.
	count timesRepeat: [focus keyboardEvent: Character backspace].
	typed := typed first: typed size - count.
	self becomeIdle: 'Deleted the last word.'.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview >> initialize [
	super initialize.
	state := #idle.
	typed := ''.
	previewText := ''.
	triggerWasPressed := false.
	squeezeWasPressed := false.
	self ignoreCollision: true.
	marker := SRCube new
		color: Color orange;
		scale: Vector3 one * 3 cm;
		translation: 0 @ 4 cm @ 0;
		ignoreCollision: true;
		yourself.
	field := SRTextField new
		text: '';
		color: Color white;
		scale: 0.012 asVector3;
		rotation: SRTextField uprightRotation;
		ignoreCollision: true;
		yourself.
	field position: -6 cm @ 10 cm @ 0.
	self addChildren: {marker. field}.
]

{
	#category : #typing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview >> keyboardFocus [
	^ self world ifNotNil: [:world | world keyboardFocus]
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> log: aKind with: someAssociations [
	Smalltalk at: #SRJsonLinesLog ifPresent: [:log |
		log voiceEvents append: (someAssociations as: Dictionary) source: 'dictation-tool' kind: aKind].
]

{
	#category : #typing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> pressEnter [
	| focus |
	focus := self keyboardFocus.
	self log: 'enter' with: {'hasFocus' -> focus notNil}.
	focus ifNil: [^ self becomeIdle: 'No keyboard focus.'].
	(self terminalMorphOf: focus)
		ifNil: [focus keyboardEvent: Character cr]
		ifNotNil: [:terminal | terminal writeInput: (String with: Character cr)].
	typed := ''.
	self becomeIdle: 'Enter.'.
]

{
	#category : #removing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview >> remove [
	transcriber ifNotNil: [:each | each cancel].
	transcriber := nil.
	super remove.
]

{
	#category : #typing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> send: aString to: aFocus [
	self log: 'typed' with: {'text' -> aString. 'terminal' -> (self terminalMorphOf: aFocus) notNil}.
	(self terminalMorphOf: aFocus) ifNotNil: [:terminal |
		"Framed as a bracketed paste, like SWATermMorph>>paste, so @ or / do not open pickers."
		terminal terminal startPaste.
		terminal forwardInput.
		terminal writeInput: aString utf8Encoded.
		terminal terminal endPaste.
		^ terminal forwardInput].
	aString do: [:each | aFocus keyboardEvent: each].
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> startRecording [
	pressStart := Time millisecondClockValue.
	previewText := ''.
	pendingText := nil.
	pendingError := nil.
	message := nil.
	self state: #recording.
	self log: 'record-start' with: #().
	transcriber := SRLiveTranscriber new
		source: 'dictation-tool';
		onPreview: [:text | previewText := text];
		onFinal: [:text | pendingText := text];
		onError: [:text | pendingError := text];
		yourself.
	[transcriber start] forkAt: Processor userBackgroundPriority named: 'Dictation tool'.
]

{
	#category : #display,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationToolPreview >> state: aSymbol [
	state := aSymbol.
	marker color: (aSymbol caseOf: {
		[#recording] -> [Color red].
		[#transcribing] -> [Color yellow]}
		otherwise: [Color orange]).
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:53'
}
SRDictationToolPreview >> step: deltaTime [
	| hand triggerPressed squeezePressed squeezeStarted aimedAtNothing |
	hand := self parent.
	(hand isKindOf: SRHand) ifFalse: [^ self].
	triggerPressed := hand trigger isPressed.
	squeezePressed := hand squeeze isPressed.
	squeezeStarted := squeezePressed and: [squeezeWasPressed not].
	aimedAtNothing := hand cursorTarget isNil.
	state == #idle ifTrue: [
		(triggerPressed and: [triggerWasPressed not and: [aimedAtNothing]])
			ifTrue: [self startRecording]
			ifFalse: [(squeezeStarted and: [aimedAtNothing and: [triggerPressed not]]) ifTrue: [self pressEnter]]].
	state == #recording ifTrue: [
		squeezeStarted
			ifTrue: [self cancelRecording]
			ifFalse: [
				(triggerPressed not or: [(Time millisecondsSince: pressStart) > (self class maximumSeconds * 1000)])
					ifTrue: [self stopRecording]]].
	triggerWasPressed := triggerPressed.
	squeezeWasPressed := squeezePressed.
	pendingError ifNotNil: [:text |
		pendingError := nil.
		transcriber := nil.
		self becomeIdle: text].
	pendingText ifNotNil: [:text |
		pendingText := nil.
		transcriber := nil.
		self type: text].
	self updateDisplay.
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:03'
}
SRDictationToolPreview >> stopRecording [
	| current held |
	current := transcriber.
	held := Time millisecondsSince: pressStart.
	held < self class tapMilliseconds ifTrue: [
		self log: 'tap' with: {'holdMs' -> held}.
		current ifNotNil: [current cancel].
		transcriber := nil.
		self state: #idle.
		^ self deleteLastWord].
	self log: 'record-stop' with: {'holdMs' -> held}.
	self state: #transcribing.
	[current finish] forkAt: Processor userBackgroundPriority named: 'Dictation tool finish'.
]

{
	#category : #typing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview >> terminalMorphOf: aFocus [
	^ (aFocus isMorphPanel and: [aFocus morph isKindOf: SWATermMorph])
		ifTrue: [aFocus morph]
]

{
	#category : #typing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationToolPreview >> type: aString [
	| text focus |
	text := SRPushToTranscribeButton textForSubmission: aString.
	text isEmpty ifTrue: [^ self becomeIdle: 'Nothing heard.'].
	focus := self keyboardFocus.
	focus ifNil: [^ self becomeIdle: 'No keyboard focus.'].
	focus == focusTarget ifFalse: [
		focusTarget := focus.
		typed := ''].
	text := self class textToAppend: text after: typed.
	self send: text to: focus.
	typed := typed, text.
	self becomeIdle: nil.
]

{
	#category : #display,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:53'
}
SRDictationToolPreview >> updateDisplay [
	| text |
	text := state caseOf: {
		[#recording] -> [(SRPushToTranscribeButton tailOf: (previewText ifEmpty: ['Listening...'])), '   (', self class recordingHelp, ')'].
		[#transcribing] -> [SRPushToTranscribeButton tailOf: (previewText ifEmpty: ['Transcribing...'])]}
		otherwise: [(message notNil and: [Time millisecondClockValue < messageUntil])
			ifTrue: [message]
			ifFalse: [self class idleHelp]].
	field text = text ifFalse: [field text: text].
]
