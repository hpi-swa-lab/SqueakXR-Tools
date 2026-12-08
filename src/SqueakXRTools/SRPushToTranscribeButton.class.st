"
Experiment: hold the trigger on this button to dictate into the OpenCode terminal; release sends the final transcript. A subclass only because bar buttons fire on press. Remove together with the category SqueakXRTools-PushToTranscribe.
"
Class {
	#name : #SRPushToTranscribeButton,
	#superclass : #SRButtonBarButton,
	#instVars : [
		'openCode',
		'transcriber',
		'hand',
		'startTime',
		'state',
		'previewField',
		'previewText',
		'pendingText',
		'pendingError',
		'message',
		'messageUntil'
	],
	#category : #'SqueakXRTools-PushToTranscribe',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton class >> idleLabel [
	^ 'Hold to talk'
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton class >> maximumSeconds [
	^ 60
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton class >> minimumMilliseconds [
	^ 300
]

{
	#category : #text,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton class >> tailOf: aString [
	^ aString size <= 60
		ifTrue: [aString]
		ifFalse: ['...', (aString last: 57)]
]

{
	#category : #text,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRPushToTranscribeButton class >> textForSubmission: aString [
	^ ((aString asString lines collect: [:each | each withBlanksTrimmed])
		reject: [:each | each isEmpty]) joinSeparatedBy: ' '
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> becomeIdle: aStringOrNil [
	state := #idle.
	hand := nil.
	previewText := ''.
	message := aStringOrNil.
	messageUntil := Time millisecondClockValue + 5000.
	self label: self class idleLabel action: nil.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> initialize [
	super initialize.
	state := #idle.
	previewText := ''.
	previewField := SRTextField new
		text: '';
		color: self class textColorNormal;
		scale: 0.015 asVector3;
		rotation: SRTextField uprightRotation;
		yourself.
	self addChild: previewField.
	self label: self class idleLabel action: nil.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> naturalWidth [
	"Fixed, so the other buttons stay put while the label changes."
	^ 16cm
]

{
	#category : #input,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> onButtonPress: anEvent [
	(anEvent button = #trigger and: [state == #idle]) ifTrue: [self startRecordingWith: anEvent hand].
]

{
	#category : #input,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> onButtonRelease: anEvent [
	(anEvent button = #trigger and: [anEvent hand == hand]) ifTrue: [self stopRecording].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> openCode: anSROpenCode [
	openCode := anSROpenCode.
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> releaseMissed [
	"Release events only reach objects the pointer still aims at."
	^ (hand notNil and: [hand trigger isPressed not])
		or: [(Time millisecondsSince: startTime) > (self class maximumSeconds * 1000)]
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> startRecordingWith: aHand [
	hand := aHand.
	startTime := Time millisecondClockValue.
	previewText := ''.
	pendingText := nil.
	pendingError := nil.
	message := nil.
	state := #recording.
	self label: 'Listening...' action: nil.
	transcriber := SRLiveTranscriber new
		onPreview: [:text | previewText := text];
		onFinal: [:text | pendingText := text];
		onError: [:text | pendingError := text];
		yourself.
	[transcriber start] forkAt: Processor userBackgroundPriority named: 'Push to transcribe'.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> state [
	^ state
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> step: deltaTime [
	(state == #recording and: [self releaseMissed]) ifTrue: [self stopRecording].
	pendingError ifNotNil: [:text |
		pendingError := nil.
		transcriber := nil.
		self becomeIdle: text].
	pendingText ifNotNil: [:text |
		pendingText := nil.
		transcriber := nil.
		self submit: text].
	self updatePreview.
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> stopRecording [
	| current |
	state == #recording ifFalse: [^ self].
	hand := nil.
	current := transcriber.
	(Time millisecondsSince: startTime) < self class minimumMilliseconds ifTrue: [
		current cancel.
		transcriber := nil.
		^ self becomeIdle: 'Too short.'].
	state := #transcribing.
	self label: 'Transcribing...' action: nil.
	[current finish] forkAt: Processor userBackgroundPriority named: 'Push to transcribe finish'.
]

{
	#category : #submitting,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> submit: aString [
	| text terminal |
	text := self class textForSubmission: aString.
	text isEmpty ifTrue: [^ self becomeIdle: 'Nothing heard.'].
	terminal := openCode ifNotNil: [:each | each panel ifNotNil: [:panel | panel morph]].
	terminal ifNil: [^ self becomeIdle: 'No terminal.'].
	"Framed as a bracketed paste, like SWATermMorph>>paste, so @ or / do not open pickers."
	terminal terminal startPaste.
	terminal forwardInput.
	terminal writeInput: text utf8Encoded.
	terminal terminal endPaste.
	terminal forwardInput.
	terminal writeInput: (String with: Character cr).
	self becomeIdle: nil.
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeButton >> updatePreview [
	| text |
	text := state == #idle
		ifTrue: [(message notNil and: [Time millisecondClockValue < messageUntil]) ifTrue: [message] ifFalse: ['']]
		ifFalse: [self class tailOf: previewText].
	previewField text = text ifFalse: [previewField text: text].
	previewField position: size x / -2 @ (size y / 2 + 3cm) @ (size z / 2 + 1mm).
]
