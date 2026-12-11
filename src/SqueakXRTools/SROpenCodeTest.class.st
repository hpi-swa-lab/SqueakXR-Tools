"
Tests for the OpenCode panel.
"
Class {
	#name : #SROpenCodeTest,
	#superclass : #TestCase,
	#instVars : [
		'openCodePanel'
	],
	#category : #'SqueakXRTools-Tests-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:47'
}
SROpenCodeTest >> facingOf: anObject toward: aPoint [
	"Both faces of a side panel are readable, so either normal counts."

	^ (anObject forward dot: (aPoint - anObject globalTranslation) normalized) abs
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> press: aLabel [
	(openCodePanel buttonBar buttons detect: [:each | each label = aLabel])
		handleInput: (SRInputEventButton new
			button: #trigger;
			pressed: true;
			yourself).
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCodeTest >> setUp [

	super setUp.
	openCodePanel := SROpenCode new.
	openCodePanel panel morph: (SROpenCodeTestTerminalMorph new extent: 800 @ 600).
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCodeTest >> tearDown [

	openCodePanel ifNotNil: [openCodePanel panel removeMorph].
	super tearDown.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testAReferenceInTheFoldedSidebarIsMarkedOnTheFold [

	| term esc line box cell |
	term := SWATermMorph new activatesCodeReferences: true; yourself.
	esc := String with: Character escape.
	line := (String new: 80 withAll: $ ), esc, '[44m', ('  SRPlane>>texcoords' forceTo: 40 paddingWith: $ ), esc, '[0m'.
	1 to: term terminal rows - 1 do: [:row | term feed: line, (String with: Character cr with: Character lf)].
	term feed: line.
	openCodePanel panel morph: term.
	openCodePanel instVarNamed: 'viewerDistance' put: 1m.
	openCodePanel foldTerminal: 0.1.
	cell := term cellExtent.
	openCodePanel panel instVarNamed: 'lastHoverPoint' put: (85 * cell x) @ (5.5 * cell y).
	(term valueOfProperty: #codeReferenceHover) resolveAt: 85 @ 5 bytes: (term displayedRowBytes: 5).
	openCodePanel updateCodeReferenceHover.
	box := openCodePanel codeReferenceHoverBox.
	self assert: box visible.
	self assert: box parent == openCodePanel panel sections last.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testAResizedPanelTurnsAboutItsOwnMiddle [
	"A resize moves the terminal inside the app, far from the app''s origin; turning about that origin would swing it away."

	| camera before |
	camera := 0 @ 1.6m @ 0.
	openCodePanel globalTranslation: 0 @ 1.6m @ -1.5m.
	openCodePanel panel localPosition: 1.9m @ 0 @ 0.
	before := openCodePanel panel focusPoint.
	openCodePanel faceViewerAt: camera.
	[openCodePanel panel alignmentTween isStepping] whileTrue: [openCodePanel panel alignmentTween step: 0.1].
	self assert: (openCodePanel panel focusPoint - before) length < 1mm.
	self assert: ((openCodePanel panel forward dot: (camera - openCodePanel panel focusPoint) normalized) > 0.9999).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testASideTheViewerStandsInFrontOfStaysFlat [

	openCodePanel instVarNamed: 'viewerDistance' put: 1m.
	self assert: 0 equals: (openCodePanel sideAngleFor: 0.5m side: -1).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:52'
}
SROpenCodeTest >> testAddingToAWorldMountsTheTerminalMorph [

	| testWorld terminalMorph |
	testWorld := SRWorld new project: SRDummyMorphicProject new; yourself.
	terminalMorph := openCodePanel panel morph.
	[
		testWorld addChild: openCodePanel.
		self assert: terminalMorph owner identical: testWorld morphicWorld.
		self assert: (testWorld children select: [:each | each isMorphPanel]) isEmpty]
		ensure: [testWorld removeChild: openCodePanel].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:38'
}
SROpenCodeTest >> testAligningTurnsTheMainPaneOfTheTerminalToTheCamera [
	"Not the middle of the panel: with a sidebar the reader looks at the left."

	| camera term focus |
	camera := 0 @ 1.6m @ 0.
	term := SWATermMorphTest new feedSidebarFrom: 60.
	openCodePanel panel morph: term.
	openCodePanel globalTranslation: 0.5m @ 1.6m @ -2m.
	openCodePanel panel alignTowards: camera.
	[openCodePanel panel alignmentTween isStepping] whileTrue: [openCodePanel panel alignmentTween step: 0.1].
	focus := openCodePanel panel focusPoint.
	self assert: (focus - openCodePanel panel globalTranslation) length > 10cm.
	self assert: ((openCodePanel panel forward dot: (camera - focus) normalized) > 0.9999).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:40'
}
SROpenCodeTest >> testAligningTurnsTheWholeAppSoThePanelFacesTheCamera [

	| camera panelRotation |
	camera := 0 @ 1.6m @ 0.
	panelRotation := openCodePanel panel localRotation.
	openCodePanel
		globalTranslation: 1m @ 3.5m @ -2m;
		globalRotation: (Quaternion angle: 30 axis: Vector3 forward).
	openCodePanel panel alignTowards: camera.
	[openCodePanel panel alignmentTween isStepping] whileTrue: [openCodePanel panel alignmentTween step: 0.1].
	self assert: ((openCodePanel panel forward dot: (camera - openCodePanel panel globalTranslation) normalized) closeTo: 1).
	self assert: openCodePanel panel localRotation equals: panelRotation
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> testButtonBarFollowsPanelTranslation [
	| originalPosition |
	openCodePanel positionButtonBar.
	originalPosition := openCodePanel buttonBar localPosition.
	openCodePanel panel localPosition: 10cm @ 20cm @ 0.
	openCodePanel step: 0.
	self assert: (openCodePanel buttonBar localPosition - originalPosition - (10cm @ 20cm @ 0)) length < 0.00001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeTest >> testButtonBarHasVoiceAndMuteButtons [
	self assert: (openCodePanel buttonBar buttons collect: [:each | each label]) asArray equals: #('Voice mode' 'Mute mic' 'Code locations' 'Code map' 'Quit').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> testButtonBarSitsAboveTheTerminalAtItsLeftEdge [
	| bar halfWidth halfHeight |
	openCodePanel panel morph extent: 1000 @ 700.
	openCodePanel panel followMorphExtent.
	openCodePanel step: 0.
	bar := openCodePanel buttonBar.
	halfWidth := openCodePanel panel morph width / openCodePanel panel pixelsPerMeter / 2.
	halfHeight := openCodePanel panel morph height / openCodePanel panel pixelsPerMeter / 2.
	self assert: bar localPosition y - (bar slabHeight / 2) > halfHeight.
	self assert: (bar localPosition x - (bar slabWidth / 2) + halfWidth) abs < 0.00001.
	self assert: bar localPosition z equals: 0.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> testButtonsGrabTheContainer [
	openCodePanel buttonBar buttons do: [:each |
		self assert: each grabTarget identical: openCodePanel].
	self assert: openCodePanel buttonBar grabTarget identical: openCodePanel.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeTest >> testCodeViewsAreClosedByDefault [
	self assert: openCodePanel codeLocationsPanel isNil.
	self assert: openCodePanel codeMapPanel isNil.
	self assert: openCodePanel codeLocationsFeed isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:48'
}
SROpenCodeTest >> testDroppingTurnsTheSideListTowardTheViewer [

	| camera flat turned |
	camera := 0 @ 1.6m @ 0.
	openCodePanel globalTranslation: 0 @ 1.6m @ -1.5m.
	openCodePanel positionSessionList.
	flat := self facingOf: openCodePanel sessionList toward: camera.
	openCodePanel faceViewerAt: camera.
	[openCodePanel panel alignmentTween isStepping] whileTrue: [openCodePanel panel alignmentTween step: 0.1].
	openCodePanel positionSessionList.
	turned := self facingOf: openCodePanel sessionList toward: camera.
	self assert: turned > flat.
	self assert: turned > 0.99.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeTest >> testEachTerminalHasItsOwnIdAndItsListKnowsIt [
	self deny: openCodePanel terminalId equals: SROpenCode new terminalId.
	self assert: openCodePanel sessionList terminalId equals: openCodePanel terminalId.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeTest >> testEmptyDirectoryKeepsTheShellWorkingDirectory [
	self assert: (SROpenCode launchCommandForDirectory: '' terminal: 'T1' platform: 'Win32') equals: '$env:SQUEAKXR_TERMINAL = ''T1''; opencode'.
	self assert: (SROpenCode launchCommandForDirectory: '' terminal: 'T1' platform: 'unix') equals: 'SQUEAKXR_TERMINAL=T1 opencode'.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:30'
}
SROpenCodeTest >> testGrabbingAFoldedPaneGrabsTheWholeApp [

	openCodePanel panel morph: (SWATermMorphTest new feedSidebarFrom: 80).
	openCodePanel foldTerminal: 0.1.
	self assert: 2 equals: openCodePanel panel sections size.
	openCodePanel panel sections do: [:each |
		self assert: each grabTarget == openCodePanel].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:36'
}
SROpenCodeTest >> testGrabbingTheAppStopsAligning [

	openCodePanel globalRotation: (Quaternion angle: 30 axis: Vector3 forward).
	openCodePanel panel alignTowards: 0 @ 1.6m @ 0.
	openCodePanel panel grabTarget startGrabbing: nil.
	self deny: openCodePanel panel alignmentTween isStepping
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 14:15'
}
SROpenCodeTest >> testMuteToggleWritesControlYAndNeverEndsTheCall [

	openCodePanel toggleMicrophoneMute.
	self assert: openCodePanel panel morph lastInput asByteArray equals: #[25].
	self deny: (openCodePanel panel morph lastInput includes: (Character value: 24))
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:43'
}
SROpenCodeTest >> testNearCameraHeightTheWholeAppFacesTheCameraAxis [

	| panelRotation |
	panelRotation := openCodePanel panel localRotation.
	openCodePanel
		globalTranslation: 1m @ 50cm @ -2m;
		globalRotation: (Quaternion angle: 30 axis: Vector3 forward).
	openCodePanel panel alignTowards: 0 @ 0 @ 0.
	[openCodePanel panel alignmentTween isStepping] whileTrue: [openCodePanel panel alignmentTween step: 0.1].
	self assert: (openCodePanel panel up - Vector3 up) length < 0.001.
	self assert: (openCodePanel panel forward - (-1 @ 0 @ 2) normalized) length < 0.001.
	self assert: openCodePanel panel localRotation equals: panelRotation
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> testOnlyTheTerminalPanelIsTurnedAround [
	openCodePanel positionButtonBar.
	self assert: (openCodePanel panel forward dot: openCodePanel forward) < -0.999.
	self assert: (openCodePanel buttonBar forward dot: openCodePanel forward) > 0.999.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeTest >> testPressingAButtonKeepsTheBar [
	self press: 'Voice mode'.
	self assert: openCodePanel buttonBar parent identical: openCodePanel.
	self assert: openCodePanel buttonBar buttons size equals: 5.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> testPressingMuteWritesControlY [
	self press: 'Mute mic'.
	self assert: openCodePanel panel morph lastInput asByteArray equals: #[25].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCodeTest >> testPressingVoiceModeWritesControlXThenV [
	self press: 'Voice mode'.
	self assert: openCodePanel panel morph lastInput asByteArray equals: #[24 118].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 11:46'
}
SROpenCodeTest >> testQuitClosesTheTerminalAndRemovesTheApp [

	| container |
	container := SRObject new.
	container addChild: openCodePanel.
	self press: 'Quit'.
	self assert: openCodePanel panel morph isClosed.
	self deny: (container children includes: openCodePanel).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCodeTest >> testRenderedLinkSpansWrappedRows [
	| links |
	links := STONJSON fromString: '{"links":[{"id":7,"url":"notes/a-long-name.md","regions":[{"row":3,"x":10,"w":6},{"row":4,"x":10,"w":8}]}]}'.
	self assert: 'notes/a-long-name.md' equals: (openCodePanel linkAt: 12 @ 3 in: links) text.
	self assert: 'notes/a-long-name.md' equals: (openCodePanel linkAt: 17 @ 4 in: links) text.
	self assert: 11 equals: (openCodePanel linkAt: 17 @ 4 in: links) first.
	self assert: nil equals: (openCodePanel linkAt: 16 @ 3 in: links).
	self assert: nil equals: (openCodePanel linkAt: 12 @ 5 in: links).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCodeTest >> testRenderedLinkTargets [
	self assert: #file equals: (openCodePanel referenceForLinkTarget: 'notes/index.md') kind.
	self assert: 'C:/x/a b.md' equals: (openCodePanel referenceForLinkTarget: 'file:///C:/x/a%20b.md') text.
	self assert: '/home/x.md' equals: (openCodePanel referenceForLinkTarget: 'file:///home/x.md') text.
	self assert: nil equals: (openCodePanel referenceForLinkTarget: 'https://opencode.ai').
	self assert: nil equals: (openCodePanel referenceForLinkTarget: 'mailto:a@b.c').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 15:10'
}
SROpenCodeTest >> testResizeHandlesKeepTheirOwnGrabTargets [

	openCodePanel panel resizers do: [:each |
		self assert: each grabTarget identical: each].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCodeTest >> testResumeButtonShowsOnlyWhileTheSessionIsGone [
	openCodePanel updateResumeButton.
	self deny: (openCodePanel children includes: openCodePanel resumeBar).
	openCodePanel panel morph detachAfterSnapshot.
	openCodePanel updateResumeButton.
	self assert: (openCodePanel children includes: openCodePanel resumeBar).
	self assert: openCodePanel resumeBar localPosition x equals: openCodePanel panel localPosition x.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCodeTest >> testResumingReopensTheLastSessionInItsDirectory [
	| path |
	path := OpenCodeService terminalStatePathFor: openCodePanel terminalId.
	FileDirectory default assureExistenceOfPath: (FileDirectory dirPathFor: path).
	[FileStream forceNewFileNamed: path do: [:file |
		file nextPutAll: '{"sessionID":"ses_1","directory":', (STONJSON toString: FileDirectory default fullName), ',"updated":0}'].
	openCodePanel panel morph detachAfterSnapshot.
	openCodePanel resume.
	self deny: openCodePanel panel morph isDetached.
	self assert: (openCodePanel panel morph lastInput includesSubstring: 'opencode --session ''ses_1''').
	self assert: (openCodePanel panel morph lastInput includesSubstring: FileDirectory default fullName).
	self deny: (openCodePanel children includes: openCodePanel resumeBar)]
		ensure: [FileDirectory default deleteFileNamed: path].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:44'
}
SROpenCodeTest >> testSessionListGrabsTheContainer [
	self assert: openCodePanel sessionList grabTarget identical: openCodePanel.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:44'
}
SROpenCodeTest >> testSessionListSitsRightOfTheTerminalAtItsTop [
	| list halfWidth halfHeight |
	openCodePanel panel morph extent: 1000 @ 700.
	openCodePanel panel followMorphExtent.
	openCodePanel step: 0.
	list := openCodePanel sessionList.
	halfWidth := openCodePanel panel morph width / openCodePanel panel pixelsPerMeter / 2.
	halfHeight := openCodePanel panel morph height / openCodePanel panel pixelsPerMeter / 2.
	self assert: list localPosition x - (list slabWidth / 2) > halfWidth.
	self assert: (list localPosition y + (list slabHeight / 2) - halfHeight) abs < 0.00001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testSidesTurnAlikeAndAtMostSixtyDegrees [

	openCodePanel instVarNamed: 'viewerDistance' put: 1m.
	self assert: ((openCodePanel sideAngleFor: 0.5m side: 1) closeTo: (openCodePanel sideAngleFor: -0.5m side: -1)).
	self assert: ((openCodePanel sideAngleFor: 0.5m side: 1) closeTo: 0.5 arcTan radiansToDegrees).
	self assert: 60 equals: (openCodePanel sideAngleFor: 10m side: 1).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:52'
}
SROpenCodeTest >> testStatusWithoutAWorldIsIgnored [
	openCodePanel showStatus: 'Opened notes.md'.
	self assert: (openCodePanel children noneSatisfy: [:each | each name = 'link-status']).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:25'
}
SROpenCodeTest >> testTerminalActivatesCodeReferences [
	| terminal |
	terminal := openCodePanel newTerminalMorph.
	[self assert: terminal activatesCodeReferences.
	self assert: (terminal valueOfProperty: #codeReferenceHover) notNil.
	self assert: (terminal valueOfProperty: #codeReferenceHandler) notNil]
		ensure: [terminal delete].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:04'
}
SROpenCodeTest >> testTerminalAsksForRenderedLinks [
	| terminal |
	terminal := openCodePanel newTerminalMorph.
	[self assert: (terminal valueOfProperty: #codeReferenceFinder) notNil]
		ensure: [terminal delete].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 15:10'
}
SROpenCodeTest >> testTerminalSurfaceGrabsTheContainer [

	| surface |
	surface := openCodePanel panel children detect: [:each | each isKindOf: SRPlane].
	self assert: surface grabTarget identical: openCodePanel.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testTheSessionListContinuesTheFoldedSidebar [

	| side list |
	openCodePanel panel morph: (SWATermMorphTest new feedSidebarFrom: 80).
	openCodePanel instVarNamed: 'viewerDistance' put: 1m.
	openCodePanel foldTerminal: 0.1.
	openCodePanel positionSessionList.
	side := openCodePanel panel sections last.
	list := openCodePanel sessionList.
	self assert: ((list forward dot: side normal) abs closeTo: 1).
	self assert: (list globalTranslation - side globalTranslation) length
		> (side scale x / 2 + (list slabWidth / 2)).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testTheSidesFollowAResizedPanel [

	openCodePanel instVarNamed: 'viewerDistance' put: 1m.
	openCodePanel panel localPosition: 1.9m @ 0 @ 0.
	self assert: ((openCodePanel sideAngleFor: 2.4m side: 1) closeTo: 0.5 arcTan radiansToDegrees).
	self assert: ((openCodePanel sideAngleFor: 1.4m side: -1) closeTo: 0.5 arcTan radiansToDegrees).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:26'
}
SROpenCodeTest >> testTheTerminalSidebarFoldsTowardTheViewer [

	| side |
	openCodePanel panel morph: (SWATermMorphTest new feedSidebarFrom: 80).
	openCodePanel instVarNamed: 'viewerDistance' put: 1m.
	openCodePanel foldTerminal: 0.1.
	self assert: 2 equals: openCodePanel panel sections size.
	side := openCodePanel panel sections last.
	self assert: (side normal dot: openCodePanel panel plane normal) < 0.99.
	openCodePanel panel morph: (Morph new extent: 400 @ 300).
	openCodePanel instVarNamed: 'paneCheckIn' put: 0.
	openCodePanel foldTerminal: 0.1.
	self assert: openCodePanel panel sections isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCodeTest >> testUnixResumeNamesTheSession [
	self assert: (SROpenCode launchCommandForDirectory: '' terminal: 'T1' session: 'ses_1' platform: 'unix')
		equals: 'SQUEAKXR_TERMINAL=T1 opencode --session ''ses_1'''.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeTest >> testUnixStartingDirectoryIsQuotedLiterally [
	self assert: (SROpenCode launchCommandForDirectory: '/home/O''Brien/My Project' terminal: 'T1' platform: 'unix')
		equals: 'cd -- ''/home/O''"''"''Brien/My Project'' && SQUEAKXR_TERMINAL=T1 opencode'.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:44'
}
SROpenCodeTest >> testUsesComposition [
	self assert: SROpenCode superclass equals: SRObject.
	self assert: openCodePanel panel class equals: SRMorphPanel.
	self assert: (openCodePanel children includes: openCodePanel panel).
	self assert: (openCodePanel children includes: openCodePanel buttonBar).
	self assert: (openCodePanel children includes: openCodePanel sessionList).
	self assert: openCodePanel panel grabTarget identical: openCodePanel.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCodeTest >> testVoiceToggleWritesControlXThenV [

	openCodePanel toggleVoiceMode.
	self assert: openCodePanel panel morph lastInput asByteArray equals: #[24 118].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 10:35'
}
SROpenCodeTest >> testWindowsResumeNamesTheSession [
	self assert: (SROpenCode launchCommandForDirectory: 'C:\work' terminal: 'T1' session: 'ses_1' platform: 'Win32')
		equals: '$env:SQUEAKXR_TERMINAL = ''T1''; Set-Location -LiteralPath ''C:\work'' -ErrorAction Stop; if ($?) { opencode --session ''ses_1'' }'.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeTest >> testWindowsStartingDirectoryIsQuotedLiterally [
	self assert: (SROpenCode launchCommandForDirectory: 'C:\Users\O''Brien\My Project' terminal: 'T1' platform: 'Win32')
		equals: '$env:SQUEAKXR_TERMINAL = ''T1''; Set-Location -LiteralPath ''C:\Users\O''''Brien\My Project'' -ErrorAction Stop; if ($?) { opencode }'.
]
