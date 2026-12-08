Class {
	#name : #SRPushToTranscribeMicrophone,
	#superclass : #Object,
	#instVars : [
		'device',
		'process',
		'running',
		'onChunk',
		'level',
		'lastError'
	],
	#category : #'SqueakXRTools-PushToTranscribe'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone class >> peakOf: pcm [
	"0 to 1. Every fourth sample is enough for a meter."
	| peak |
	peak := 0.
	1 to: pcm size - 1 by: 8 do: [:i |
		peak := peak max: (pcm shortAt: i bigEndian: false) abs].
	^ peak / 32768.0
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone class >> rate [
	^ 24000
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> captureLoop [
	[[running] whileTrue: [
		(Delay forMilliseconds: 40) wait.
		running ifTrue: [self drain]]]
			ensure: [self closeDevice].
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> closeDevice [
	device ifNil: [^ self].
	[OpenAL alcCaptureStopDevice: device.
	 OpenAL alcCaptureCloseDevice: device]
		ensure: [device := nil. level := 0. running := false].
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> drain [
	| count n pcm |
	count := ExternalType int32_t allocate.
	OpenAL alcGetIntegervDevice: device param: AlDefines alcCaptureSamples size: 1 values: count.
	n := count first.
	n > 0 ifFalse: [^ self].
	pcm := ByteArray new: n * 2.
	OpenAL alcCaptureSamplesDevice: device buffer: pcm samples: n.
	level := self class peakOf: pcm.
	onChunk ifNotNil: [:block | [block value: pcm] on: Error do: [:error | lastError := error]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> isRunning [
	^ running == true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> lastError [
	^ lastError
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> level [
	^ level ifNil: [0]
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> start: aBlock [
	"aBlock gets each captured chunk as 16-bit mono little-endian PCM. Answers whether a microphone opened."
	self isRunning ifTrue: [^ true].
	SRAudioObject ensureOpenAL ifFalse: [^ false].
	device := OpenAL
		alcCaptureOpenDeviceDevicename: nil
		frequency: self class rate
		format: AlDefines alFormatMono16
		buffersize: self class rate * 2.
	(device isNil or: [device isNull]) ifTrue: [device := nil. ^ false].
	OpenAL alcCaptureStartDevice: device.
	onChunk := aBlock.
	level := 0.
	running := true.
	process := [self captureLoop] forkAt: Processor userInterruptPriority named: 'Push-to-transcribe microphone'.
	^ true
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:45'
}
SRPushToTranscribeMicrophone >> stop [
	"The capture loop closes the device itself: closing it here could free it under a running drain."
	running := false.
	onChunk := nil.
]
