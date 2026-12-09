"
Starts and stops the OBS recording of a run through scripts/voice-experiment-run.ps1, which also creates the run directory and collects the logs into it.
"
Class {
	#name : #SRExperimentRecorder,
	#superclass : #Object,
	#instVars : [
		'state',
		'message'
	],
	#category : #'SqueakXRTools-Experiment',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder class >> commandFor: someArguments [
	^ String streamContents: [:stream |
		stream
			nextPutAll: 'cmd /c powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "';
			nextPutAll: self script;
			nextPutAll: '" '.
		someArguments do: [:each | stream nextPut: $"; nextPutAll: (each copyWithout: $"); nextPutAll: '" '].
		stream nextPutAll: '> "'; nextPutAll: self outputFile; nextPutAll: '" 2>&1']
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder class >> outputFile [
	^ SRJsonLinesLog directory, 'voice-experiment-run.out'
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder class >> script [
	^ Smalltalk imagePath, '\scripts\voice-experiment-run.ps1'
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder class >> timeoutSeconds [
	"Stop exports the OpenCode sessions and copies the logs."
	^ 120
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> initialize [
	super initialize.
	state := #idle.
	message := ''.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> isBusy [
	^ state == #starting or: [state == #stopping]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> isRecording [
	^ state == #recording
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> lastLineOfOutput [
	| lines |
	lines := [FileStream readOnlyFileNamed: self class outputFile do: [:stream | stream contents lines]]
		on: Error do: [:error | #()].
	lines := lines reject: [:each | each withBlanksTrimmed isEmpty].
	^ lines isEmpty ifTrue: [''] ifFalse: [lines last withBlanksTrimmed]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> message [
	^ message
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> run: someArguments then: aBlock [
	"Waits in the background; the world and MCP evaluations keep running."
	[| process deadline ok |
	 process := OSProcess command: (self class commandFor: someArguments).
	 deadline := Time millisecondClockValue + (self class timeoutSeconds * 1000).
	 [process isComplete or: [Time millisecondClockValue > deadline]]
		whileFalse: [(Delay forMilliseconds: 100) wait].
	 ok := process isComplete and: [process exitStatus = 0].
	 message := process isComplete
		ifTrue: [self lastLineOfOutput]
		ifFalse: ['No answer from the script after ', self class timeoutSeconds printString, ' s.'].
	 aBlock value: ok]
		forkAt: Processor userBackgroundPriority
		named: 'Experiment recorder'.
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> start: aName then: aBlock [
	"aBlock gets whether OBS is recording."
	self isBusy ifTrue: [^ self].
	state := #starting.
	message := 'Starting OBS...'.
	self run: {'start'. '-Name'. aName} then: [:ok |
		state := ok ifTrue: [#recording] ifFalse: [#idle].
		aBlock value: ok]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> state [
	^ state
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:15'
}
SRExperimentRecorder >> stopThen: aBlock [
	self isBusy ifTrue: [^ self].
	state := #stopping.
	message := 'Stopping OBS, collecting logs...'.
	self run: #('stop') then: [:ok |
		state := #idle.
		aBlock value: ok]
]
