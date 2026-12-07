"
Streams PCM chunks through one OpenAL source, one buffer per chunk.
"
Class {
	#name : #SRRealtimeSpeaker,
	#superclass : #Object,
	#instVars : [
		'source',
		'buffers',
		'played',
		'mutex'
	],
	#category : #'SqueakXRTools-Realtime',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> close [
	source ifNil: [^ self].
	mutex critical: [
		self stop.
		OpenAL alDeleteSourcesN: 1 sources: source.
		source := nil].
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> initialize [
	super initialize.
	mutex := Mutex new.
	buffers := OrderedCollection new.
	played := 0.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> isPlaying [
	| state |
	source ifNil: [^ false].
	state := ExternalType int32_t allocate.
	OpenAL alGetSourceiSource: source first param: AlDefines alSourceState value: state.
	^ state first = AlDefines alPlaying
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> open [
	"Answers whether audio can play."
	source ifNotNil: [^ true].
	SRAudioObject ensureOpenAL ifFalse: [^ false].
	source := ExternalType uint32_t allocate.
	OpenAL alGenSourcesN: 1 sources: source.
	OpenAL alSourceiSource: source first param: AlDefines alSourceRelative value: 1.
	^ true
]

{
	#category : #playing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> play: pcm [
	"pcm is 16-bit mono little-endian at the microphone's rate."
	| buffer |
	pcm isEmpty ifTrue: [^ self].
	mutex critical: [
		source ifNil: [^ self].
		"A stopped source replays every buffer still queued, so the played ones go first."
		self reclaim.
		buffer := ExternalType uint32_t allocate.
		OpenAL alGenBuffersN: 1 buffers: buffer.
		OpenAL alBufferDataBuffer: buffer first format: AlDefines alFormatMono16 data: pcm size: pcm size samplerate: SRRealtimeMicrophone rate.
		OpenAL alSourceQueueBuffersSource: source first nb: 1 buffers: buffer.
		buffers addLast: pcm size.
		self isPlaying ifFalse: [OpenAL alSourcePlaySource: source first]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> playedMilliseconds [
	"Since #startItem; what the user heard before an interruption."
	| offset |
	^ mutex critical: [
		source ifNil: [0] ifNotNil: [
			offset := ExternalType int32_t allocate.
			self reclaim.
			OpenAL alGetSourceiSource: source first param: AlDefines alByteOffset value: offset.
			played + offset first * 1000 // (SRRealtimeMicrophone rate * 2)]]
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> reclaim [
	| count holder |
	count := ExternalType int32_t allocate.
	OpenAL alGetSourceiSource: source first param: AlDefines alBuffersProcessed value: count.
	count first timesRepeat: [
		holder := ExternalType uint32_t allocate.
		OpenAL alSourceUnqueueBuffersSource: source first nb: 1 buffers: holder.
		OpenAL alDeleteBuffersN: 1 buffers: holder.
		buffers isEmpty ifFalse: [played := played + buffers removeFirst]].
]

{
	#category : #playing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> startItem [
	"Counting starts again for the next response, see #playedMilliseconds."
	mutex critical: [played := 0].
]

{
	#category : #playing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:43'
}
SRRealtimeSpeaker >> stop [
	"Drops what is still queued."
	mutex critical: [
		source ifNil: [^ self].
		OpenAL alSourceStopSource: source first.
		self reclaim].
]
