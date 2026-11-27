"
The sessions the shared OpenCode service is running. It asks the service in a background process, so a slow or missing service never holds up a frame.
"
Class {
	#name : #SROpenCodeSessionList,
	#superclass : #SRObject,
	#instVars : [
		'lines',
		'slabSize',
		'sinceRefresh',
		'fetching',
		'terminalId'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #collision,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> collisionGeometry [
	^ SRCollisionBox new
		center: self globalTranslation;
		halfExtents: self globalScale * slabSize / 2;
		rotation: self globalRotation;
		object: self.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> fetch [
	"Answers a block that shows the result, to be run between frames."
	| service active state session |
	service := OpenCodeService current.
	active := service activeSessions.
	state := terminalId ifNotNil: [OpenCodeService terminalState: terminalId].
	session := state ifNotNil: [
		(state at: 'sessionID' ifAbsent: [nil]) ifNotNil: [:id |
			active
				detect: [:each | (each at: 'id') = id]
				ifNone: [service session: id]]].
	^ [self showTerminal: state session: session active: active]
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> initialize [
	super initialize.
	slabSize := 40cm @ 0 @ 5mm.
	sinceRefresh := 0.
	fetching := false.
	self showLines: #('Active sessions' 'asking OpenCode ...') headings: #(1).
]

{
	#category : #displaying,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> lineFor: aSession here: aBoolean [
	| title |
	title := aSession at: 'title'.
	title isEmpty ifTrue: [title := aSession at: 'id'].
	^ (aBoolean ifTrue: ['* '] ifFalse: ['  ']),
		((aSession at: 'status') = 'running'
			ifTrue: ['> ', title]
			ifFalse: [(aSession at: 'status'), ' ', title])
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> lines [
	^ lines
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> refresh [
	"HTTP waits on the network, so the user background priority does not starve the MCP evaluations."
	sinceRefresh := 0.
	fetching := true.
	[| update |
	update := [self fetch] on: Error do: [:error | [self showError: error]].
	self world
		ifNil: [fetching := false]
		ifNotNil: [:world | world addDeferredFrameMessage: [fetching := false. update value]]]
			forkAt: Processor userBackgroundPriority
			named: 'OpenCode sessions'.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> refreshSeconds [
	^ 3
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> renderOn: aSRRenderer [
	| transform |
	transform := self globalTransform * (Matrix4x4 withScale: slabSize).
	aSRRenderer
		renderPlainCubeTransformed: transform withColor: (Color r: 0.05 g: 0.05 b: 0.1);
		renderWireCubeTransformed: transform withColor: (Color r: 0.3 g: 0.3 b: 0.5).
]

{
	#category : #displaying,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> showError: anError [
	self showLines: {'Active sessions'. 'OpenCode not reachable'. anError messageText asString} headings: #(1).
]

{
	#category : #displaying,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> showLines: aCollection headings: someIndices [
	| y |
	self children copy do: [:each | each remove].
	lines := aCollection asArray.
	slabSize y: lines size * 2.5cm + 1.5cm.
	y := slabSize y / 2 - 1cm.
	lines doWithIndex: [:line :i |
		self addChild: (SRTextField new
			text: (line truncateTo: 30);
			color: ((someIndices includes: i) ifTrue: [Color r: 0.6 g: 0.7 b: 1] ifFalse: [Color white]);
			scale: 1.5cm asVector3;
			rotation: SRTextField uprightRotation;
			position: slabSize x / -2 + 1cm @ y @ (slabSize z / 2 + 1mm);
			yourself).
		y := y - 2.5cm].
]

{
	#category : #displaying,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> showTerminal: aTerminalState session: aSession active: someSessions [
	"aTerminalState is nil when no TUI reports for this terminal, aSession when it shows none."
	| here |
	here := aSession ifNotNil: [aSession at: 'id'].
	self
		showLines: {
			'This terminal'.
			aTerminalState
				ifNil: ['  no TUI reporting']
				ifNotNil: [aSession
					ifNil: ['  no session (', ((aTerminalState at: 'route') ifNil: ['?']), ')']
					ifNotNil: [self lineFor: aSession here: false]].
			'Active sessions'},
			(someSessions isEmpty
				ifTrue: [#('  none')]
				ifFalse: [someSessions collect: [:each | self lineFor: each here: (each at: 'id') = here]])
		headings: #(1 3).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> slabHeight [
	^ slabSize y
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> slabWidth [
	^ slabSize x
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> step: deltaTime [
	super step: deltaTime.
	sinceRefresh := sinceRefresh + deltaTime.
	(fetching not and: [sinceRefresh >= self refreshSeconds]) ifTrue: [self refresh].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionList >> terminalId [
	^ terminalId
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCodeSessionList >> terminalId: aString [
	terminalId := aString.
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCodeSessionList >> wantsGrab [
	^ true
]
