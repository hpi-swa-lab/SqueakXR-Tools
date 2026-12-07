Class {
	#name : #SRRealtimeAgentApp,
	#superclass : #SRObject,
	#instVars : [
		'agent',
		'panel',
		'buttonBar'
	],
	#category : #'SqueakXRTools-Realtime'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp class >> open [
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp class >> xrMenuOpenRealtimeAgent: aMenu [
	<xrMenu: #(world tools) label: 'Realtime Agent' priority: 216>
	^ self open
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> agent [
	^ agent
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> call [
	agent isConnected ifTrue: [^ self].
	[agent connect] forkAt: Processor userBackgroundPriority named: 'Realtime agent connect'.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> close [
	agent disconnect.
	panel morph ifNotNil: [:morph | morph delete].
	self remove.
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> initialize [
	super initialize.
	agent := SRRealtimeAgent new.
	panel := SRMorphPanel new
		grabTarget: self;
		localRotation: (Quaternion angle: 180 axis: Vector3 up);
		yourself.
	buttonBar := SRButtonBar new
		grabTarget: self;
		addButton: 'Call' action: [self call];
		addButton: 'Hang up' action: [agent disconnect];
		addButton: 'Interrupt' action: [agent interrupt];
		addButton: 'Mute mic' action: [agent toggleMute];
		addButton: 'Echo guard' action: [agent toggleEchoGuard];
		addButton: 'Close' action: [self close];
		yourself.
	self addChildren: {panel. buttonBar}.
	self name: 'Realtime Agent'.
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> mountView [
	| morphicWorld |
	panel morph ifNil: [^ self].
	panel morph owner ifNotNil: [^ self].
	morphicWorld := (self world ifNil: [^ self]) morphicWorld ifNil: [^ self].
	SRMorphPanel withoutAddingToWorldDo: [morphicWorld addMorph: panel morph].
]

{
	#category : #events,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> onWorldChanged: oldWorld [
	"Leaving the world ends the call: the microphone would keep streaming."
	super onWorldChanged: oldWorld.
	self world ifNil: [^ agent disconnect].
	self mountView.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> panel [
	^ panel
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> positionButtonBar [
	| halfWidth halfHeight |
	panel morph ifNil: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	buttonBar localPosition: panel localPosition
		+ ((buttonBar slabWidth / 2 - halfWidth) @ (halfHeight + (buttonBar slabHeight / 2) + 1cm) @ 0).
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> startView [
	panel morph: (SRRealtimeAgentMorph on: agent).
	self mountView.
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> step: deltaTime [
	super step: deltaTime.
	self positionButtonBar.
	panel morph ifNotNil: [:morph | morph refresh].
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 13:47'
}
SRRealtimeAgentApp >> wantsGrab [
	^ true
]
