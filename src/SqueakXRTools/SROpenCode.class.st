"
An OpenCode terminal with a button bar above it.
"
Class {
	#name : #SROpenCode,
	#superclass : #SRObject,
	#instVars : [
		'panel',
		'buttonBar',
		'sessionList',
		'terminalId',
		'viewer'
	],
	#classVars : [
		'StartingDirectory'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode class >> launchCommandForDirectory: aDirectory terminal: aTerminalId platform: aPlatform [
	"aTerminalId tells the TUI plugin in SqueakXR-Tools/opencode-squeak-plugin where to report its session."
	| quotedDirectory |
	aPlatform = 'Win32' ifTrue: [
		quotedDirectory := aDirectory copyReplaceAll: '''' with: ''''''.
		^ '$env:SQUEAKXR_TERMINAL = ''', aTerminalId, '''; ',
			(aDirectory
				ifEmpty: ['opencode']
				ifNotEmpty: ['Set-Location -LiteralPath ''', quotedDirectory, ''' -ErrorAction Stop; if ($?) { opencode }'])].
	quotedDirectory := aDirectory copyReplaceAll: '''' with: '''"''"'''.
	^ aDirectory
		ifEmpty: ['SQUEAKXR_TERMINAL=', aTerminalId, ' opencode']
		ifNotEmpty: ['cd -- ''', quotedDirectory, ''' && SQUEAKXR_TERMINAL=', aTerminalId, ' opencode']
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 15:00'
}
SROpenCode class >> open [

	SWATermLibrary ensureInstalled ifFalse: [^ nil].
	^ self new
		startOpenCode;
		openInFront;
		faceCamera;
		yourself.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:45'
}
SROpenCode class >> startingDirectory [

	<preference: 'OpenCode starting directory'
		category: 'SqueakXR'
		description: 'Starting directory for new XR OpenCode terminals. Leave empty to use the current working directory.'
		type: #String>
	^ StartingDirectory ifNil: ['']
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:45'
}
SROpenCode class >> startingDirectory: aString [

	StartingDirectory := aString.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/18/2026 11:31'
}
SROpenCode class >> xrMenuOpenOpenCode: aMenu [

	<xrMenu: #(world tools) label: 'OpenCode' priority: 215>
	^ self open
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCode >> buttonBar [
	^ buttonBar
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCode >> codeLocationsFeed [
	"Shared by the list and the map; nil while neither is open, so nothing polls."
	self codeLocationsPanel ifNotNil: [:list | ^ list morph model].
	^ self codeMapPanel ifNotNil: [:map | (map morph valueOfProperty: #openCodeLocationsMap) feed]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCode >> codeLocationsPanel [
	"Found by model: SRMorphPanel names itself after the window label."
	^ self children
		detect: [:each | (each isKindOf: SRMorphPanel) and: [each morph notNil and: [each morph model isKindOf: SROpenCodeLocations]]]
		ifNone: [nil]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:47'
}
SROpenCode >> codeMapPanel [
	"The map is a top-level panel of the world, so it is grabbed and placed on its own; it is found by the terminal its feed reads."
	self world ifNil: [^ nil].
	^ self world children
		detect: [:each | (each isKindOf: SRMorphPanel) and: [each morph notNil and: [
			(each morph valueOfProperty: #openCodeLocationsMap)
				ifNil: [false]
				ifNotNil: [:map | map feed terminalId = terminalId]]]]
		ifNone: [nil]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:15'
}
SROpenCode >> codeReferenceHoverBox [
	^ panel plane children
		detect: [:each | each name = 'code-reference-hover']
		ifNone: [panel plane addChild: (SRCube new
			name: 'code-reference-hover';
			color: (Color r: 0.5 g: 0.85 b: 0.56 alpha: 0.3);
			drawWires: false;
			ignoreCollision: true;
			visible: false;
			yourself)]
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCode >> faceViewerAt: aPoint [
	"The viewer ends up on the main pane''s forward axis once the alignment is done."

	| focus |
	panel alignTowards: aPoint.
	focus := self globalTransform globalPointToLocal: panel focusPoint.
	viewer := focus + ((self globalTransform globalDirToLocal: panel forward) normalized
		* (aPoint - panel focusPoint) length).
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCode >> hinge: anObject at: hingeX width: aWidth height: aY rotation: aQuaternion [
	"Around the edge next to the terminal, so the side stays attached while it turns."

	| side angle |
	side := hingeX sign.
	angle := self sideAngleFor: hingeX + (side * aWidth / 2).
	anObject
		localPosition: panel localPosition
			+ ((hingeX + (side * angle degreeCos * aWidth / 2)) @ aY @ (angle degreeSin * aWidth / 2));
		localRotation: (Quaternion angle: side negated * angle axis: Vector3 up) * aQuaternion.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> initialize [
	super initialize.
	terminalId := UUID new asString.
	panel := SRMorphPanel new
		grabTarget: self;
		localRotation: (Quaternion angle: 180 axis: Vector3 up);
		yourself.
	buttonBar := self newButtonBar.
	sessionList := SROpenCodeSessionList new
		grabTarget: self;
		terminalId: terminalId;
		yourself.
	self addChildren: {panel. buttonBar. sessionList}.
	self name: 'OpenCode'.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> launchOpenCode [
	"Types into the terminal's shell, so the TUI must not be running."
	panel morph writeInput: (self class
		launchCommandForDirectory: self class startingDirectory
		terminal: terminalId
		platform: Smalltalk platformName), String cr.
]

{
	#category : #private,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> mountTerminal [

	| morphicWorld |
	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	self world ifNil: [^ self].
	morphicWorld := self world morphicWorld.
	morphicWorld ifNil: [^ self].
	panel morph owner ifNotNil: [^ self].
	SRMorphPanel withoutAddingToWorldDo: [morphicWorld addMorph: panel morph].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCode >> newButtonBar [
	^ SRButtonBar new
		grabTarget: self;
		addButton: 'Voice mode' action: [self toggleVoiceMode];
		addButton: 'Mute mic' action: [self toggleMicrophoneMute];
		addButton: 'Code locations' action: [self toggleCodeLocations];
		addButton: 'Code map' action: [self toggleCodeMap];
		addButton: 'Quit' action: [self quit];
		yourself
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:25'
}
SROpenCode >> newTerminalMorph [
	^ SWATermMorph new
		activatesCodeReferences: true;
		codeReferenceHandler: [:reference | self openCodeReference: reference];
		yourself
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SROpenCode >> onGrabStarted: aHand [

	super onGrabStarted: aHand.
	panel stopAligning
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCode >> onGrabStopped: aHand [
	"The world camera is the dropping avatar''s while its hand acts."

	super onGrabStopped: aHand.
	self world ifNotNil: [:aWorld | self faceViewerAt: aWorld camera globalTranslation].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> onWorldChanged: oldWorld [

	super onWorldChanged: oldWorld.
	self mountTerminal.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCode >> openCodeLocations [
	"A ToolBuilder window in an SRMorphPanel, so clicks take the usual panel path and never reach the TUI."
	| window feed |
	self codeLocationsPanel ifNotNil: [:existing | ^ existing].
	feed := self codeLocationsFeed ifNil: [SROpenCodeLocations terminalId: terminalId].
	^ SRMorphPanel withoutAddingToWorldDo: [
		window := ToolBuilder open: feed.
		window extent: 600 @ 900.
		self addChild: (SRMorphPanel new
			morph: window;
			localRotation: panel localRotation;
			yourself)]
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:47'
}
SROpenCode >> openCodeMap [
	"Placed once beside the terminal, then left where the user puts it."
	| map mapPanel x width height |
	self codeMapPanel ifNotNil: [:existing | ^ existing].
	(self world isNil or: [panel isNil or: [panel morph isNil]]) ifTrue: [^ nil].
	map := SRMorphPanel withoutAddingToWorldDo: [
		SROpenCodeLocationsMap openOn: (self codeLocationsFeed ifNil: [SROpenCodeLocations terminalId: terminalId])].
	mapPanel := SRMorphPanel new morph: map window; yourself.
	width := map window width / mapPanel pixelsPerMeter.
	height := map window height / mapPanel pixelsPerMeter.
	x := panel morph width / panel pixelsPerMeter / 2 + 1cm.
	self codeLocationsPanel ifNotNil: [:list | x := x + (list morph width / list pixelsPerMeter) + 1cm].
	self world addChild: mapPanel.
	mapPanel
		globalRotation: self globalRotation * panel localRotation;
		globalTranslation: (self globalTransform localPointToGlobal: panel localPosition
			+ ((x + (width / 2)) negated @ (panel morph height / panel pixelsPerMeter / 2 - (height / 2)) @ 0)).
	^ mapPanel
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:47'
}
SROpenCode >> openCodeReference: aCodeReference [
	"With the code map open, a click in the terminal selects there instead of opening a browser. Files are looked for in the session's directory."
	aCodeReference kind == #file ifTrue: [^ aCodeReference browseFileIn: self workingDirectory].
	(self codeMapPanel ifNotNil: [:map | (map morph valueOfProperty: #openCodeLocationsMap) select: aCodeReference]) == true
		ifTrue: [^ self].
	aCodeReference browse.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> panel [

	^ panel
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCode >> positionButtonBar [
	| halfWidth halfHeight |
	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	buttonBar localPosition: panel localPosition
		+ ((buttonBar slabWidth / 2 - halfWidth) @ (halfHeight + (buttonBar slabHeight / 2) + 1cm) @ 0).
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCode >> positionSessionList [

	| halfWidth halfHeight |
	sessionList ifNil: [^ self].
	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	self
		hinge: sessionList
		at: halfWidth + 1cm
		width: sessionList slabWidth
		height: halfHeight - (sessionList slabHeight / 2)
		rotation: Quaternion identity.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 11:46'
}
SROpenCode >> quit [

	panel morph ifNotNil: [:terminal | terminal windowIsClosing].
	self remove.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:44'
}
SROpenCode >> removeClosedSidePanels [
	"SRPasteUpMorph>>removedMorph: only removes panels that are children of the world, so a closed window leaves its empty panel here."
	(self children select: [:each | each isMorphPanel and: [each ~~ panel and: [each morph isNil]]])
		do: [:each | each remove].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCode >> sessionList [
	^ sessionList
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCode >> sideAngleFor: centerX [
	"Turns a side toward the viewer as far as it lies outside the viewer, at most 60 degrees."

	| outside depth |
	viewer ifNil: [^ 0].
	outside := (centerX - viewer x) * centerX sign.
	depth := viewer z - panel localPosition z.
	(outside <= 0 or: [depth <= 0]) ifTrue: [^ 0].
	^ (outside / depth) arcTan radiansToDegrees min: 60
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:18'
}
SROpenCode >> startOpenCode [
	panel morph: self newTerminalMorph.
	self mountTerminal.
	panel morph startShell.
	self launchOpenCode.
	self positionButtonBar.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:28'
}
SROpenCode >> step: deltaTime [
	super step: deltaTime.
	self positionButtonBar.
	self positionSessionList.
	self updateCodeReferenceHover.
	self updateCodeLocations: deltaTime.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> terminalId [
	^ terminalId
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCode >> toggleCodeLocations [
	"Button actions run in the world process; windows are built in the UI process."
	Project current addDeferredUIMessage: [
		self codeLocationsPanel
			ifNil: [self openCodeLocations]
			ifNotNil: [:list | list morph delete]]
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCode >> toggleCodeMap [
	Project current addDeferredUIMessage: [
		self codeMapPanel
			ifNil: [self openCodeMap]
			ifNotNil: [:map | map morph delete]]
]

{
	#category : #actions,
	#'squeak_changestamp' : 'leo 11/18/2026 14:31'
}
SROpenCode >> toggleMicrophoneMute [

	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	panel morph writeInput: (String with: (Character value: 25)).
]

{
	#category : #actions,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> toggleVoiceMode [

	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	panel morph writeInput: (String with: (Character value: 24) with: $v).
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCode >> updateCodeLocations: deltaTime [
	"Keeps the list left of the text; the map is a free-standing panel and is not moved."

	(panel isNil or: [panel morph isNil]) ifTrue: [^ self].
	self removeClosedSidePanels.
	self codeLocationsPanel ifNotNil: [:list |
		list morph ifNotNil: [:window | | width height |
			width := window width / list pixelsPerMeter.
			height := window height / list pixelsPerMeter.
			self
				hinge: list
				at: (panel morph width / panel pixelsPerMeter / 2 + 1cm) negated
				width: width
				height: panel morph height / panel pixelsPerMeter / 2 - (height / 2)
				rotation: panel localRotation]].
	self codeLocationsFeed ifNotNil: [:feed | feed stepBy: deltaTime].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:15'
}
SROpenCode >> updateCodeReferenceHover [
	"The box is a child of the plane, in its unit square, so panel moves and resizes carry it along."
	| morph span box cell |
	panel ifNil: [^ self].
	morph := panel morph.
	(morph respondsTo: #codeReferenceSpanAt:) ifFalse: [^ self].
	span := morph codeReferenceSpanAt: panel hoverPoint.
	box := self codeReferenceHoverBox.
	span ifNil: [^ box visible: false].
	cell := morph cellExtent.
	box
		localPosition: (span second - 1 + span third * cell x / 2 / morph width - 0.5)
			@ 0
			@ (span first + 0.5 * cell y / morph height - 0.5);
		scale: (span third - span second + 1 * cell x / morph width) @ 3mm @ (cell y / morph height);
		visible: true.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> wantsGrab [

	^ true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:47'
}
SROpenCode >> workingDirectory [
	"The directory of the session the TUI shows, as its plugin reports it."
	^ ((OpenCodeService terminalState: terminalId) ifNotNil: [:state | state at: 'directory' ifAbsent: [nil]])
		ifNil: [FileDirectory default]
		ifNotNil: [:path | (FileDirectory default directoryExists: path)
			ifTrue: [FileDirectory on: path]
			ifFalse: [FileDirectory default]]
]
