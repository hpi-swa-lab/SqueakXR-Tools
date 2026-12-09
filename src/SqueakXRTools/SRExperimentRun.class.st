"
One trial of the voice experiment. Logs start, phase, marker and stop to experiment.jsonl on the host clock, so the trial joins the OBS recording and the chat by time.
"
Class {
	#name : #SRExperimentRun,
	#superclass : #Object,
	#instVars : [
		'name',
		'condition',
		'state',
		'phase',
		'startedAt',
		'stoppedAt',
		'outcome',
		'version',
		'message'
	],
	#category : #'SqueakXRTools-Experiment',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> changed [
	version := version + 1.
	super changed.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> condition [
	^ condition
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> condition: aString [
	condition := aString.
	self changed.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> elapsedMs [
	startedAt ifNil: [^ 0].
	^ ((stoppedAt ifNil: [DateAndTime now]) - startedAt) asMilliSeconds
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> finish [
	self stop: 'finished'.
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> initialize [
	super initialize.
	name := 'run'.
	condition := ''.
	state := #ready.
	phase := 1.
	version := 0.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> isRunning [
	^ state == #running
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> log: aKind with: someAssociations [
	| record |
	record := someAssociations as: Dictionary.
	record
		at: 'run' put: name;
		at: 'condition' put: condition;
		at: 'phase' put: phase.
	Smalltalk at: #SRJsonLinesLog ifPresent: [:log |
		log experiment append: record source: 'experiment-helper' kind: aKind].
	self changed.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> mark: aString [
	self log: 'marker' with: {'text' -> aString}.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRun >> message [
	^ message ifNil: ['']
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRun >> message: aString [
	message := aString.
	self changed.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> name [
	^ name
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> name: aString [
	name := aString.
	self changed.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> nextPhase [
	self isRunning ifFalse: [^ self].
	phase := phase + 1.
	self log: 'phase' with: #().
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> outcome [
	^ outcome
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> phase [
	^ phase
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> start [
	self isRunning ifTrue: [^ self].
	startedAt := DateAndTime now.
	stoppedAt := nil.
	outcome := nil.
	phase := 1.
	state := #running.
	self log: 'start' with: #().
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> state [
	^ state
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> stop: anOutcome [
	self isRunning ifFalse: [^ self].
	stoppedAt := DateAndTime now.
	outcome := anOutcome.
	state := #stopped.
	self log: 'stop' with: {'outcome' -> anOutcome. 'elapsedMs' -> self elapsedMs}.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> timeUp [
	self stop: 'time-limit'.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentRun >> version [
	^ version
]
