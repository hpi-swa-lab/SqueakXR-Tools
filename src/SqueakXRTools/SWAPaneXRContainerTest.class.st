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
