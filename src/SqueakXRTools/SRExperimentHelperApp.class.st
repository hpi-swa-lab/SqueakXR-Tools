"
The experimenter's panel in XR: buttons for the run and a wall clock that the OBS video records, for syncing the video with the logs. Not the light widget under study.
"
Class {
	#name : #SRExperimentHelperApp,
	#superclass : #SRObject,
	#instVars : [
		'run',
		'panel',
		'buttonBar',
		'recorder',
		'recordButton'
	],
	#category : #'SqueakXRTools-Experiment',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp class >> open [
	| app |
	app := self new
		startView;
		openInFront;
		yourself.
	app panel alignTowards: app world camera globalTranslation.
	^ app
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp class >> xrMenuOpenExperimentHelper: aMenu [
	<xrMenu: #(world tools) label: 'Experiment Helper' priority: 217>
	^ self open
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperApp >> askForName [
	"In the Morphic UI process: a modal request from the XR world process would block it."
	run isRunning ifTrue: [^ self].
	WorldState addDeferredUIMessage: [
		(UIManager default request: 'Name of the run' initialAnswer: run name)
			ifNotEmpty: [:answer | run name: answer withBlanksTrimmed]].
]

{
	#category : #closing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperApp >> close [
	self stop: 'closed'.
	panel morph ifNotNil: [:morph | morph delete].
	self remove.
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:32'
}
SRExperimentHelperApp >> initialize [
	super initialize.
	run := SRExperimentRun new.
	recorder := SRExperimentRecorder new.
	panel := SRMorphPanel new
		grabTarget: self;
		localRotation: (Quaternion angle: 180 axis: Vector3 up);
		yourself.
	recordButton := SRExperimentRecordButton new
		label: 'Start' action: [self toggleRecording];
		yourself.
	buttonBar := SRButtonBar new
		grabTarget: self;
		yourself.
	buttonBar addChild: recordButton.
	buttonBar
		addButton: 'Name' action: [self askForName];
		addButton: 'Close' action: [self close].
	self addChildren: {panel. buttonBar}.
	self name: 'Experiment Helper'.
]

{
	#category : #view,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> mountView [
	| morphicWorld |
	panel morph ifNil: [^ self].
	panel morph owner ifNotNil: [^ self].
	morphicWorld := (self world ifNil: [^ self]) morphicWorld ifNil: [^ self].
	SRMorphPanel withoutAddingToWorldDo: [morphicWorld addMorph: panel morph].
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> onWorldChanged: oldWorld [
	super onWorldChanged: oldWorld.
	self mountView.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> panel [
	^ panel
]

{
	#category : #view,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> positionButtonBar [
	| halfWidth halfHeight |
	panel morph ifNil: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	buttonBar localPosition: panel localPosition
		+ ((buttonBar slabWidth / 2 - halfWidth) @ (halfHeight + (buttonBar slabHeight / 2) + 1cm) @ 0).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> run [
	^ run
]

{
	#category : #view,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> startView [
	panel morph: (SRExperimentHelperMorph on: run).
	self mountView.
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperApp >> step: deltaTime [
	super step: deltaTime.
	self positionButtonBar.
	self updateRecordButton.
	panel morph ifNotNil: [:morph | morph refresh].
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperApp >> stop: anOutcome [
	run isRunning ifFalse: [^ self].
	run stop: anOutcome.
	recorder stopThen: [:ok | run message: recorder message].
	run message: recorder message.
]

{
	#category : #recording,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperApp >> toggleRecording [
	"OBS records before the run starts, so the start event is in the video."
	run isRunning ifTrue: [^ self stop: 'finished'].
	recorder isBusy ifTrue: [^ self].
	recorder start: run name then: [:ok |
		ok ifTrue: [run start].
		run message: recorder message].
	run message: recorder message.
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperApp >> updateRecordButton [
	| label |
	label := recorder isBusy
		ifTrue: ['...']
		ifFalse: [run isRunning ifTrue: ['Stop'] ifFalse: ['Start']].
	recordButton label = label ifFalse: [recordButton label: label action: [self toggleRecording]].
	recordButton recording: (run isRunning or: [recorder isRecording]).
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperApp >> wantsGrab [
	^ true
]
