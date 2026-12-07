Class {
	#name : #SRRealtimeAgentMorph,
	#superclass : #Morph,
	#instVars : [
		'agent',
		'status',
		'level',
		'transcriptMorph',
		'shownVersion'
	],
	#category : #'SqueakXRTools-Realtime'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph class >> on: anAgent [
	^ self new setAgent: anAgent
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> colorFor: aRole [
	^ ({
		#user -> Color white.
		#assistant -> (Color r: 0.55 g: 0.85 b: 1.0).
		#tool -> (Color gray: 0.6).
		#note -> (Color r: 1.0 g: 0.7 b: 0.4)} as: Dictionary) at: aRole ifAbsent: [Color white]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> labelFor: aRole [
	^ ({#user -> 'You: '. #assistant -> 'Agent: '. #tool -> 'Tool: '. #note -> ''} as: Dictionary) at: aRole ifAbsent: ['']
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> refresh [
	"Changes only what changed: every change repaints the panel's texture."
	| text width |
	text := self statusText.
	status contents = text ifFalse: [
		status contents: text.
		status color: self statusColor].
	width := ((agent micLevel * 4 min: 1) * (self width - 32)) rounded.
	level width = width ifFalse: [level width: width].
	shownVersion = agent version ifFalse: [
		shownVersion := agent version.
		self showTranscript].
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> setAgent: anAgent [
	agent := anAgent.
	self
		color: (Color r: 0.11 g: 0.12 b: 0.15);
		extent: 640 @ 480.
	status := StringMorph contents: '' font: (TextStyle default fontOfPointSize: 18).
	level := Morph new
		color: (Color r: 0.3 g: 0.85 b: 0.45);
		extent: 0 @ 6;
		yourself.
	transcriptMorph := TextMorph new.
	transcriptMorph lock.
	self addMorph: status; addMorph: level; addMorph: transcriptMorph.
	status position: self position + (16 @ 10).
	level position: self position + (16 @ 44).
	transcriptMorph position: self position + (16 @ 60).
	self refresh.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> showTranscript [
	"The newest entries that fit, the newest at the bottom."
	| entries count |
	entries := agent transcript copy.
	count := entries size min: 14.
	[transcriptMorph contents: (self textFor: (entries last: count)) wrappedTo: self width - 32.
	 transcriptMorph height > (self height - 70) and: [count > 1]]
		whileTrue: [count := count - 1].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> statusColor [
	^ ({
		#disconnected -> (Color gray: 0.6).
		#connecting -> Color yellow.
		#hearing -> (Color r: 0.3 g: 0.85 b: 0.45).
		#speaking -> (Color r: 0.55 g: 0.85 b: 1.0)} as: Dictionary) at: agent state ifAbsent: [Color white]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> statusText [
	^ String streamContents: [:stream |
		stream nextPutAll: (({
			#disconnected -> 'Not connected: press Call'.
			#connecting -> 'Connecting...'.
			#listening -> 'Listening'.
			#hearing -> 'Hearing you'.
			#thinking -> 'Thinking'.
			#working -> 'Using tools'.
			#speaking -> 'Speaking'} as: Dictionary) at: agent state ifAbsent: [agent state asString]).
		agent isMuted ifTrue: [stream nextPutAll: '   mic muted'].
		agent hasEchoGuard ifFalse: [stream nextPutAll: '   echo guard off']]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentMorph >> textFor: entries [
	^ Text streamContents: [:stream |
		entries
			do: [:each |
				stream
					withAttributes: {TextColor color: (self colorFor: each key). TextFontReference toFont: (TextStyle default fontOfPointSize: 14)}
					do: [
						stream withAttribute: TextEmphasis bold do: [stream nextPutAll: (self labelFor: each key)].
						stream nextPutAll: each value]]
			separatedBy: [stream cr]]
]
