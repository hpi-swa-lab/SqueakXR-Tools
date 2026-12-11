Class {
	#name : #SWAPaneXRContainerTest,
	#superclass : #TestCase,
	#instVars : [
		'pane',
		'container'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:33'
}
SWAPaneXRContainerTest >> mainPanelParts [
	| parts |
	parts := OrderedCollection new.
	container mainPanel allDo: [:each | parts add: each].
	^ parts
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:21'
}
SWAPaneXRContainerTest >> openStandaloneSource [
	pane switchToCodeView: #xrCode.
	container step: 0.
	(container flapPanels includesKey: #source) ifFalse: [pane toggleSource].
	container step: 0.
	^ container flapPanels at: #source
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> setUp [
	| root map overlay |
	root := SWACodeRootNode new name: 'SWAGame'; addPackages: 'SWAGame'; yourself.
	map := SWACodeTreemapMorph on: root.
	map extent: 1000 @ 600.
	overlay := SWACodeTreemapOverlay new treemapMorph: map; extent: map extent; yourself.
	map overlayMorph: overlay; addMorph: overlay.
	pane := (SWAPane on: map) extent: 1200 @ 800; yourself.
	container := SWAPaneXRContainer on: pane.
	container instVarNamed: 'viewerDistance' put: 1m.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> tearDown [
	container hideFlaps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:21'
}
SWAPaneXRContainerTest >> testAResizedStandaloneSourceKeepsItsSize [
	| source |
	source := self openStandaloneSource.
	source morph extent: 1300 @ 900.
	container step: 0; step: 0.
	self assert: 1300 @ 900 equals: source morph extent.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainerTest >> testButtonBarSitsOnTop [
	pane openData.
	container positionFlaps; positionButtonBar.
	self assert: container buttonBar localPosition y > (container flapPanels at: #header) localPosition y.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainerTest >> testClosingDocksTheHeaderBack [
	container hideFlaps.
	pane flapHost: nil.
	self assert: (pane instVarNamed: 'headerRow') owner == pane.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:55'
}
SWAPaneXRContainerTest >> testClosingTheXRCodeFromItsMenuGoesBackToTheCodeMap [
	pane switchToCodeView: #xrCode.
	container step: 0.
	container xrCode closeView.
	container step: 0.
	self assert: #codeMap equals: pane codeViewKey.
	self assert: container xrCode isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:28'
}
SWAPaneXRContainerTest >> testDefaultExtentFitsTheButtonsWithinReason [
	| extent perMeter |
	extent := SWAPaneXRContainer defaultPaneExtentFor: pane.
	perMeter := SRMorphPanel defaultPixelsPerMeter.
	self assert: extent x >= (1m * perMeter).
	self assert: extent x <= (1.5m * perMeter).
	self assert: (extent x >= pane headerNaturalWidth or: [extent x = (1.5m * perMeter) rounded]).
	self assert: extent y equals: (extent x * 2 / 3) rounded
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:38'
}
SWAPaneXRContainerTest >> testFlapPanelsStartAtTheLaidOutSize [
	pane openSource.
	#(#header #source) do: [:key | | panel plane |
		panel := container flapPanels at: key.
		plane := panel instVarNamed: 'plane'.
		self assert: panel morph fullBounds extent equals: panel morph extent.
		self assert: panel morph height equals: (plane scale z * panel pixelsPerMeter) rounded]
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> testFlapsFaceTheViewer [
	pane openSource; openMarks; openData.
	container positionFlaps.
	#(#source #marks #data) do: [:key | | panel |
		panel := container flapPanels at: key.
		self assert: ((container viewerPoint - panel localPosition) normalized dot: panel forward) > 0.99].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> testFlapsLieOnTheirEdges [
	pane openSource; openMarks; openData.
	container positionFlaps.
	self assert: (container flapPanels at: #source) localPosition y < 0.
	self assert: (container flapPanels at: #data) localPosition y > 0.
	self assert: (container flapPanels at: #marks) localPosition x < 0.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> testFlapsTakeThePaneSize [
	pane openSource; openMarks.
	self assert: (container flapPanels at: #source) morph width equals: pane width.
	self assert: (container flapPanels at: #marks) morph height equals: pane height.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainerTest >> testHeaderIsItsOwnFlap [
	| header |
	header := (container flapPanels at: #header) morph.
	self assert: (pane instVarNamed: 'headerRow') owner == header.
	self assert: header width equals: pane width.
	self deny: (pane submorphs includes: (pane instVarNamed: 'headerRow')).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainerTest >> testHeaderStacksAboveData [
	| header |
	container positionFlaps.
	header := container flapPanels at: #header.
	self assert: header localPosition y > 0.
	pane openData.
	container positionFlaps.
	self assert: header localPosition y > (container flapPanels at: #data) localPosition y.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> testHideFlapRemovesItsPanel [
	| panel |
	pane openSource.
	panel := container flapPanels at: #source.
	container hideFlap: #source.
	self deny: (container flapPanels includesKey: #source).
	self assert: panel parent isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 12:41'
}
SWAPaneXRContainerTest >> testHostedPaneHasNoTabsOrFullScreenButton [
	self assert: (pane instVarNamed: 'fullButton') isNil.
	self assert: (pane instVarNamed: 'dataTab') isNil.
	pane openSource.
	self assert: (pane instVarNamed: 'sourceCollapseTab') isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 12:41'
}
SWAPaneXRContainerTest >> testMarksAndSourceTabsStayOnTheBorderAndToggle [
	| sourceTab |
	sourceTab := pane instVarNamed: 'sourceTab'.
	self assert: sourceTab owner == pane.
	self assert: (pane instVarNamed: 'marksTab') owner == pane.
	pane toggleSource.
	self assert: (container flapPanels includesKey: #source).
	self assert: sourceTab owner == pane.
	pane toggleSource.
	self deny: (container flapPanels includesKey: #source).
	self assert: (pane instVarNamed: 'sourceTab') owner == pane
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:46'
}
SWAPaneXRContainerTest >> testMenusOpenOutsideTheHostedPane [
	"The buttons are on a panel of their own; a menu inside the pane would open away from them."
	self assert: pane dialogHost == (pane world ifNil: [pane]).
	pane flapHost: nil.
	self assert: pane dialogHost == pane
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAPaneXRContainerTest >> testOtherCodeViewsTakeXRCodeAway [
	pane switchToCodeView: #xrCode.
	container step: 0.
	pane switchToCodeView: #codeMap.
	container step: 0.
	self assert: container xrCode isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:11'
}
SWAPaneXRContainerTest >> testSourceDocksAgainWithoutXRCode [
	| source |
	pane switchToCodeView: #xrCode.
	container step: 0.
	(container flapPanels includesKey: #source) ifFalse: [pane toggleSource].
	container step: 0.
	pane switchToCodeView: #codeMap.
	container step: 0.
	(container flapPanels includesKey: #source) ifFalse: [pane toggleSource].
	container step: 0.
	source := container flapPanels at: #source.
	self assert: source grabTarget == container.
	self assert: pane width equals: source morph width.
	self assert: #bottom equals: (container edgeOfFlap: #source).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:11'
}
SWAPaneXRContainerTest >> testSourceIsAFrameOfItsOwnBesideXRCode [
	| source flat |
	pane switchToCodeView: #xrCode.
	container step: 0.
	(container flapPanels includesKey: #source) ifFalse: [pane toggleSource].
	container step: 0.
	source := container flapPanels at: #source.
	self assert: source grabTarget == source.
	self assert: SWAPaneXRContainer standaloneSourceExtent equals: source morph extent.
	flat := [:point | (point - container viewerPoint) x @ 0 @ (point - container viewerPoint) z].
	self assert: (flat value: source localPosition) length < (flat value: container xrCode localPosition) length.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:56'
}
SWAPaneXRContainerTest >> testSwitchingViewsHidesFlaps [
	pane openSource.
	pane switchToCodeView: #classDiagram.
	self deny: (container flapPanels includesKey: #source).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainerTest >> testSwitchingViewsKeepsTheHeaderFlap [
	pane switchToCodeView: #classDiagram.
	self assert: (pane instVarNamed: 'headerRow') owner == (container flapPanels at: #header) morph.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:21'
}
SWAPaneXRContainerTest >> testTheDetailsPaneHasASplitterOfItsOwn [
	| source column before |
	source := self openStandaloneSource.
	column := (pane instVarNamed: 'detailsPane') owner.
	before := column width.
	pane growDetailsPaneBy: 50.
	self assert: before + 50 equals: column width.
	self assert: 2 equals: ((pane instVarNamed: 'sourceRow') submorphs count: [:each | each isKindOf: SWASplitter]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:33'
}
SWAPaneXRContainerTest >> testTheFloorPlanCanBeShownWithXRCode [
	pane switchToCodeView: #xrCode.
	container step: 0.
	pane view showsFloorPlan: true.
	container step: 0.
	self assert: container mainPanel visible.
	self assert: (self mainPanelParts noneSatisfy: [:each | each ignoreCollision]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:21'
}
SWAPaneXRContainerTest >> testTheFoldsFollowTheSplitters [
	| source edges middle |
	source := self openStandaloneSource.
	edges := pane sourceFoldEdges.
	self assert: (edges allSatisfy: [:each | each notNil]).
	middle := source sections second.
	self assert: (middle texcoords left closeTo: edges first - source morph left / source morph width).
	self assert: (middle texcoords right closeTo: edges second - source morph left / source morph width).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:22'
}
SWAPaneXRContainerTest >> testTheStandaloneSourceFoldsItsOuterPanesTowardTheViewer [
	| source sections middle |
	source := self openStandaloneSource.
	self assert: 3 equals: source sections size.
	sections := source sections.
	middle := sections second.
	{sections first. sections third} do: [:outer |
		self assert: ((outer globalTranslation - middle globalTranslation) dot: source forward) > 0].
	self assert: ((middle globalRotation rotateVector: 0 @ 1 @ 0) - source forward) length < 0.0001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:11'
}
SWAPaneXRContainerTest >> testTheStandaloneSourceStaysWhereItIsPut [
	| source |
	pane switchToCodeView: #xrCode.
	container step: 0.
	(container flapPanels includesKey: #source) ifFalse: [pane toggleSource].
	container step: 0.
	source := container flapPanels at: #source.
	source localPosition: -1 @ 2 @ 3.
	container step: 0; step: 0.
	self assert: source == (container flapPanels at: #source).
	self assert: source localPosition = (-1 @ 2 @ 3).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:57'
}
SWAPaneXRContainerTest >> testTheXRCodeMenuHasSourceAndMarks [
	| menu labels |
	pane switchToCodeView: #xrCode.
	container step: 0.
	labels := [menu := SRMenu new.
		container xrCode addCustomMenuItemsTo: menu.
		(menu instVarNamed: 'items') collect: [:each | each first isString ifTrue: [each first] ifFalse: [each first value]]].
	self assert: (#('Source: off' 'Marks: off') allSatisfy: [:each | labels value includes: each]).
	pane toggleSource; toggleMarks.
	container step: 0.
	self assert: (#('Source: on' 'Marks: on') allSatisfy: [:each | labels value includes: each]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAPaneXRContainerTest >> testTheXRCodeStaysWhereItIsPut [
	| code |
	pane switchToCodeView: #xrCode.
	container step: 0.
	code := container xrCode.
	code localPosition: 2 @ 0.5 @ -3.
	container step: 0.
	self assert: container xrCode == code.
	self assert: code localPosition = (2 @ 0.5 @ -3).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:33'
}
SWAPaneXRContainerTest >> testXRCodeHidesTheFloorPlan [
	pane switchToCodeView: #xrCode.
	container step: 0.
	self deny: container mainPanel visible.
	self assert: (self mainPanelParts allSatisfy: [:each | each ignoreCollision]).
	self assert: container xrCode notNil.
	pane switchToCodeView: #codeMap.
	container step: 0.
	self assert: container mainPanel visible.
	self assert: (self mainPanelParts noneSatisfy: [:each | each ignoreCollision]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAPaneXRContainerTest >> testXRCodeLiesInFrontOfAndBelowThePane [
	| xrCode panel |
	pane switchToCodeView: #xrCode.
	container step: 0.
	xrCode := container xrCode.
	panel := container mainPanel.
	self assert: xrCode notNil.
	self assert: xrCode view == pane view.
	self assert: xrCode localPosition y < (panel localPosition y - (container paneExtent y / 2)).
	self assert: ((xrCode localPosition - container viewerPoint) x @ 0 @ (xrCode localPosition - container viewerPoint) z) length
		< ((panel localPosition - container viewerPoint) x @ 0 @ (panel localPosition - container viewerPoint) z) length.
	self assert: xrCode boxes notEmpty.
]
