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
		'viewerDistance',
		'paneEdge',
		'paneCheckIn',
		'resumeBar'
	],
	#classVars : [
		'StartingDirectory'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode class >> launchCommandForDirectory: aDirectory terminal: aTerminalId platform: aPlatform [
	^ self launchCommandForDirectory: aDirectory terminal: aTerminalId session: nil platform: aPlatform
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode class >> launchCommandForDirectory: aDirectory terminal: aTerminalId session: aSessionId platform: aPlatform [
	"aTerminalId tells the TUI plugin in SqueakXR-Tools/opencode-squeak-plugin where to report its session."
	| quote opencode |
	quote := aPlatform = 'Win32'
		ifTrue: [[:string | '''', (string copyReplaceAll: '''' with: ''''''), '''']]
		ifFalse: [[:string | '''', (string copyReplaceAll: '''' with: '''"''"'''), '''']].
	opencode := aSessionId
		ifNil: ['opencode']
		ifNotNil: ['opencode --session ', (quote value: aSessionId)].
	aPlatform = 'Win32' ifTrue: [
		^ '$env:SQUEAKXR_TERMINAL = ', (quote value: aTerminalId), '; ',
			(aDirectory
				ifEmpty: [opencode]
				ifNotEmpty: ['Set-Location -LiteralPath ', (quote value: aDirectory), ' -ErrorAction Stop; if ($?) { ', opencode, ' }'])].
	^ aDirectory
		ifEmpty: ['SQUEAKXR_TERMINAL=', aTerminalId, ' ', opencode]
		ifNotEmpty: ['cd -- ', (quote value: aDirectory), ' && SQUEAKXR_TERMINAL=', aTerminalId, ' ', opencode]
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:21'
}
SROpenCode class >> open [
	"Turned like a dropped app: upright, with the main pane toward the opener."

	| app |
	SWATermLibrary ensureInstalled ifFalse: [^ nil].
	app := self new
		startOpenCode;
		openInFront;
		yourself.
	app faceViewerAt: app world camera globalTranslation.
	^ app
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SROpenCode >> codeLocationsFeed [
	"Shared by the list and the map; nil while neither is open, so nothing polls."
	self codeLocationsPanel ifNotNil: [:list | ^ list morph model].
	^ self codeMap ifNotNil: [:map | map feed]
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SROpenCode >> codeMap [
	^ self codeMapPanel ifNotNil: [:container | container pane valueOfProperty: #openCodeLocationsMap]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SROpenCode >> codeMapPanel [
	"The map is a container of its own in the world, so it is grabbed and placed on its own; it is found by the terminal its feed reads."
	self world ifNil: [^ nil].
	^ self world children
		detect: [:each | (each isKindOf: SWAPaneXRContainer) and: [each pane notNil and: [
			(each pane valueOfProperty: #openCodeLocationsMap)
				ifNil: [false]
				ifNotNil: [:map | map feed terminalId = terminalId]]]]
		ifNone: [nil]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SROpenCode >> codeReferenceHoverBox [
	"Hangs from the plane or section showing the reference, so a fold turns it along."

	(panel sections copyWith: panel plane) do: [:each |
		(each children detect: [:child | child name = 'code-reference-hover'] ifNone: [nil])
			ifNotNil: [:found | ^ found]].
	^ panel plane addChild: (SRCube new
		name: 'code-reference-hover';
		color: (Color r: 0.5 g: 0.85 b: 0.56 alpha: 0.3);
		drawWires: false;
		ignoreCollision: true;
		visible: false;
		yourself)
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCode >> faceViewerAt: aPoint [

	viewerDistance := (aPoint - panel focusPoint) length.
	panel alignTowards: aPoint.
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCode >> focusLocal [
	"The main pane''s middle from the last pane check; asking the terminal reads its cells."

	| morph right |
	morph := panel morph.
	right := paneEdge ifNil: [morph right].
	^ self globalTransform globalPointToLocal:
		(panel globalPointForMorphPoint: (morph left + right / 2) @ morph center y)
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCode >> foldTerminal: deltaTime [
	"Finding the panes reads the terminal''s cells, so it runs twice a second, not every frame."

	| folded center |
	(panel isNil or: [panel morph isNil]) ifTrue: [^ self].
	paneCheckIn := (paneCheckIn ifNil: [0]) - deltaTime.
	paneCheckIn <= 0 ifTrue: [ | panes |
		paneCheckIn := 0.5.
		panes := panel morph paneBounds.
		paneEdge := panes size > 1 ifTrue: [panes second left]].
	paneEdge ifNil: [^ panel unfold].
	folded := paneEdge + panel morph right / 2 @ panel morph center y.
	center := self globalTransform globalPointToLocal: (panel globalPointForMorphPoint: folded).
	panel foldAt: paneEdge angle: (self sideAngleFor: center x side: (center x - self focusLocal x) sign).
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:58'
}
SROpenCode >> foldedEdgeOn: side do: aBlock [
	"Answers the folded pane''s outer edge, relative to the panel and at its middle height, and its angle."

	| section center direction outer |
	panel sections size = 2 ifFalse: [^ self].
	section := panel sections last.
	center := self globalTransform globalPointToLocal: section globalTranslation.
	(center x - panel localPosition x) * side > 0 ifFalse: [^ self].
	direction := (self globalTransform globalDirToLocal:
		(section globalTransform localDirToGlobal: 1 @ 0 @ 0)) normalized.
	direction x * side < 0 ifTrue: [direction := direction negated].
	outer := center + (direction * (section scale x / 2)) - panel localPosition.
	aBlock
		value: outer x @ 0 @ outer z
		value: (direction z / direction x abs) arcTan radiansToDegrees
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCode >> hinge: anObject at: hingeX width: aWidth height: aY rotation: aQuaternion [
	"Around the edge next to the terminal, so the side stays attached while it turns. With the terminal folded on this side, it continues the fold."

	| side angle start |
	side := hingeX sign.
	start := hingeX @ 0 @ 0.
	angle := self sideAngleFor: panel localPosition x + hingeX + (side * aWidth / 2) side: side.
	self foldedEdgeOn: side do: [:edge :foldAngle |
		angle := foldAngle.
		start := edge + ((side * angle degreeCos * 1cm) @ 0 @ (angle degreeSin * 1cm))].
	anObject
		localPosition: panel localPosition + start
			+ ((side * angle degreeCos * aWidth / 2) @ aY @ (angle degreeSin * aWidth / 2));
		localRotation: aQuaternion * (Quaternion angle: side negated * angle axis: Vector3 up).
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> launchOpenCode [
	self launchOpenCodeIn: self class startingDirectory session: nil.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> launchOpenCodeIn: aDirectory session: aSessionId [
	"Types into the terminal's shell, so the TUI must not be running."
	panel morph writeInput: (self class
		launchCommandForDirectory: aDirectory
		terminal: terminalId
		session: aSessionId
		platform: Smalltalk platformName), String cr.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCode >> linkAt: aCell in: aLinksDictionary [
	"aCell is 0-based col@row, as are the regions; a link wrapped across rows has one region per row."
	(aLinksDictionary at: 'links' ifAbsent: [#()]) do: [:link |
		(link at: 'regions' ifAbsent: [#()]) do: [:region | | x |
			x := region at: 'x'.
			((region at: 'row') = aCell y and: [aCell x between: x and: x + (region at: 'w') - 1]) ifTrue: [
				^ (self referenceForLinkTarget: (link at: 'url' ifAbsent: [''])) ifNotNil: [:reference |
					reference from: x + 1 to: x + (region at: 'w')]]]].
	^ nil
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
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> needsResume [
	^ panel morph isNil or: [panel morph isDetached or: [panel morph pty isNil]]
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SROpenCode >> newButtonBar [
	| bar |
	bar := SRButtonBar new
		grabTarget: self;
		yourself.
	bar addButton: 'Voice mode' action: [self toggleVoiceMode].
	bar addButton: 'Mute mic' action: [self toggleMicrophoneMute].
	Smalltalk at: #SRPushToTranscribeButton ifPresent: [:class |
		bar addChild: (class new openCode: self; yourself).
		bar layoutButtons].
	bar addButton: 'Code locations' action: [self toggleCodeLocations].
	bar addButton: 'Code map' action: [self toggleCodeMap].
	bar addButton: 'Quit' action: [self quit].
	^ bar
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCode >> newTerminalMorph [
	^ SWATermMorph new
		activatesCodeReferences: true;
		codeReferenceHandler: [:reference | self openCodeReference: reference];
		codeReferenceFinder: [:morph :cell | self renderedLinkIn: morph at: cell];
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SROpenCode >> openCodeMap [
	"Placed once beside the terminal, then left where the user puts it."
	| map container extent x |
	self codeMapPanel ifNotNil: [:existing | ^ existing].
	(self world isNil or: [panel isNil or: [panel morph isNil]]) ifTrue: [^ nil].
	map := SRMorphPanel withoutAddingToWorldDo: [
		SROpenCodeLocationsMap openOn: (self codeLocationsFeed ifNil: [SROpenCodeLocations terminalId: terminalId])].
	container := SWAPaneXRContainer on: map pane.
	container name: map title.
	extent := container paneExtent.
	x := panel morph width / panel pixelsPerMeter / 2 + 1cm.
	self codeLocationsPanel ifNotNil: [:list | x := x + (list morph width / list pixelsPerMeter) + 1cm].
	self world addChild: container.
	container globalTranslation: (self globalTransform localPointToGlobal: panel localPosition
		+ ((x + (extent x / 2)) negated @ (panel morph height / panel pixelsPerMeter / 2 - (extent y / 2)) @ 0)).
	container faceViewerAt: self world camera globalTranslation.
	^ container
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:52'
}
SROpenCode >> openCodeReference: aCodeReference [
	"With the code map open, a click in the terminal selects there instead of opening a browser. Files are looked for in the session's directory."
	aCodeReference kind == #file ifTrue: [
		self showStatus: 'Looking for ', aCodeReference text.
		^ aCodeReference browseFileIn: self workingDirectory reporting: [:message | self showStatus: message]].
	(self codeMap ifNotNil: [:map | map select: aCodeReference]) == true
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
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:52'
}
SROpenCode >> positionStatusBar: aBar [
	| halfWidth halfHeight |
	(panel isNil or: [panel morph isNil]) ifTrue: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	aBar localPosition: panel localPosition
		+ ((aBar slabWidth / 2 - halfWidth) @ (halfHeight + buttonBar slabHeight + (aBar slabHeight / 2) + 2cm) @ 0).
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
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCode >> referenceForLinkTarget: aString [
	"Web links stay with the TUI, which opens them in the browser."
	| path |
	path := aString unescapePercents.
	(path beginsWith: 'file://') ifTrue: [
		path := path allButFirst: 7.
		((path beginsWith: '/') and: [path size > 2 and: [(path at: 3) = $:]]) ifTrue: [path := path allButFirst]].
	((path includesSubstring: '://') or: [(path beginsWith: 'mailto:') or: [path isEmpty]]) ifTrue: [^ nil].
	^ SWATermCodeReference new setKind: #file className: nil isMeta: false selector: nil text: path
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
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCode >> renderedLinkIn: aTermMorph at: aCell [
	"Regions describe the live screen, not scrollback, and only for the size the TUI drew."
	| links |
	aTermMorph isScrolledBack ifTrue: [^ nil].
	links := OpenCodeService terminalLinks: terminalId.
	links ifNil: [^ nil].
	((links at: 'cols' ifAbsent: [nil]) = aTermMorph terminal cols
		and: [(links at: 'rows' ifAbsent: [nil]) = aTermMorph terminal rows]) ifFalse: [^ nil].
	^ self linkAt: aCell in: links
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> resume [
	"The shell and the TUI die with the VM. The plugin's last report names the session and its directory."
	| state |
	state := (OpenCodeService lastTerminalState: terminalId) ifNil: [Dictionary new].
	panel morph ifNil: [
		panel morph: self newTerminalMorph.
		self mountTerminal].
	panel morph isDetached
		ifTrue: [panel morph reattach]
		ifFalse: [panel morph startShell].
	self
		launchOpenCodeIn: (self resumeDirectoryFrom: state)
		session: (state at: 'sessionID' ifAbsent: [nil]).
	self updateResumeButton.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> resumeBar [
	^ resumeBar ifNil: [resumeBar := SRButtonBar new
		grabTarget: self;
		addButton: 'Resume' action: [self resume];
		yourself]
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> resumeDirectoryFrom: aTerminalState [
	"A session resumed in another directory would be a new session under the same id."
	^ (aTerminalState at: 'directory' ifAbsent: [nil])
		ifNil: [self class startingDirectory]
		ifNotNil: [:path | (FileDirectory default directoryExists: path)
			ifTrue: [path]
			ifFalse: [self class startingDirectory]]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCode >> sessionList [
	^ sessionList
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:52'
}
SROpenCode >> showStatus: aString [
	"Stays until the next status replaces it or a click dismisses it. Changes the scene between frames, as clicks and searches report from other processes."
	self world ifNil: [^ self].
	self world addDeferredFrameMessage: [| bar |
		(self children select: [:each | each name = 'link-status']) do: [:each | each remove].
		bar := SRButtonBar new
			name: 'link-status';
			grabTarget: self;
			yourself.
		bar addButton: aString action: [bar remove].
		self addChild: bar.
		self positionStatusBar: bar]
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCode >> sideAngleFor: centerX side: side [
	"Turns a side toward the viewer as far as it lies outside the viewer, at most 60 degrees."

	| viewer outside depth |
	viewer := self viewerPoint ifNil: [^ 0].
	outside := (centerX - viewer x) * side.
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> step: deltaTime [
	super step: deltaTime.
	self positionButtonBar.
	self positionSessionList.
	self updateResumeButton.
	self foldTerminal: deltaTime.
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
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:43'
}
SROpenCode >> toggleCodeLocations [
	"Button actions run in the world process; windows are built in the UI process. The panel goes with the window, not at the next step: a stepping error leaves it showing the window's last image."
	Project current addDeferredUIMessage: [
		self codeLocationsPanel
			ifNil: [self openCodeLocations]
			ifNotNil: [:list |
				list morph delete.
				list remove]]
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SROpenCode >> toggleCodeMap [
	Project current addDeferredUIMessage: [
		self codeMapPanel
			ifNil: [self openCodeMap]
			ifNotNil: [:container | container close]]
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
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SROpenCode >> updateCodeReferenceHover [

	| morph span box cell rect center target |
	panel ifNil: [^ self].
	morph := panel morph.
	(morph respondsTo: #codeReferenceSpanAt:) ifFalse: [^ self].
	span := morph codeReferenceSpanAt: panel hoverPoint.
	box := self codeReferenceHoverBox.
	span ifNil: [^ box visible: false].
	cell := morph cellExtent.
	rect := (span second - 1 * cell x) @ (span first * cell y)
		extent: (span third - span second + 1 * cell x) @ cell y.
	center := rect origin + rect corner / 2 / morph extent.
	target := panel planeAtTextureCoordinate: center.
	box parent == target ifFalse: [
		box remove.
		target addChild: box].
	box
		localPosition: (target localPointAtTextureCoordinate: center);
		scale: (rect width / morph width / target texcoords width) @ 3mm @ (rect height / morph height / target texcoords height);
		visible: true.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCode >> updateResumeButton [
	| wanted |
	wanted := self needsResume.
	wanted = (self children includes: self resumeBar) ifFalse: [
		wanted
			ifTrue: [self addChild: resumeBar]
			ifFalse: [resumeBar remove]].
	wanted ifTrue: [resumeBar localPosition: panel localPosition + (0 @ 0 @ 1cm)].
]

{
	#category : #'side panels',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCode >> viewerPoint [
	"In front of the main pane, at the distance of the last drop, so a resize does not leave it behind."

	(viewerDistance isNil or: [panel morph isNil]) ifTrue: [^ nil].
	^ self focusLocal
		+ ((self globalTransform globalDirToLocal: panel forward) normalized * viewerDistance)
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
