"
A SWAPane without window chrome, each of its flaps (Source, Marks, Data) on its own panel beside the main one, turned toward the viewer.
"
Class {
	#name : #SWAPaneXRContainer,
	#superclass : #SRObject,
	#instVars : [
		'pane',
		'mainPanel',
		'flapPanels',
		'buttonBar',
		'viewerDistance'
	],
	#category : #'SqueakXRTools-SWA',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:28'
}
SWAPaneXRContainer class >> defaultPaneExtentFor: aSWAPane [
	"Wide enough for the buttons on one row, as far as that fits in front of the viewer."
	| perMeter width |
	perMeter := SRMorphPanel defaultPixelsPerMeter.
	width := (aSWAPane headerNaturalWidth max: 1m * perMeter) min: 1.5m * perMeter.
	^ (width @ (width * 2 / 3)) rounded
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer class >> on: aSWAPane [
	^ self new pane: aSWAPane; yourself
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer class >> openOn: aSWAPane [
	"Upright in front of the opener, with the pane toward them."
	| container |
	container := (self on: aSWAPane)
		openInFront;
		yourself.
	container faceViewerAt: container world camera globalTranslation.
	^ container
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SWAPaneXRContainer class >> openWith: aBlock [
	"aBlock opens a SWAPane in a window, as the SWAPane openers do."
	^ (self paneFrom: (SRMorphPanel withoutAddingToWorldDo: aBlock)) ifNotNil: [:pane | self openOn: pane]
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SWAPaneXRContainer class >> paneFrom: aWindow [
	"The SWAPane out of a window that a SWAPane opener built, at the XR default size; the window is deleted."
	| pane |
	(aWindow isKindOf: Morph) ifFalse: [^ nil].
	pane := aWindow findDeepSubmorphThat: [:each | each isKindOf: SWAPane] ifAbsent: [^ nil].
	pane owner removeMorph: pane.
	aWindow delete.
	pane extent: (self defaultPaneExtentFor: pane).
	^ pane
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:57'
}
SWAPaneXRContainer class >> xrMenuOpenAllCodeMap: aMenu [
	<xrMenu: #(world code) label: 'All Squeak' priority: 340>
	"#class rather than #method: with a '*' glob a method-leaf render tiles tens of thousands of nodes."
	^ self openWith: [SWAPane openOnPackageNamed: '*' leafKind: #class]
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:57'
}
SWAPaneXRContainer class >> xrMenuOpenMorphicCodeMap: aMenu [
	<xrMenu: #(world code) label: 'Morphic' priority: 330>
	^ self openWith: [SWAPane openOnPackageNamed: 'Morphic' leafKind: #method]
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:57'
}
SWAPaneXRContainer class >> xrMenuOpenSqueakXRCodeMap: aMenu [
	<xrMenu: #(world code) label: 'SqueakXR' priority: 320>
	^ self openWith: [SWAPane openOnPackageNamed: 'SqueakXR' leafKind: #method]
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:57'
}
SWAPaneXRContainer class >> xrMenuOpenUncommittedChanges: aMenu [
	<xrMenu: #(world code) label: #xrMenuUncommittedChangesLabel priority: 310>
	"Asked again while it is looking, it stops."
	SWAUncommittedChangesSearch toggleThen: [:changes |
		self openWith: [SWAPane openOnUncommittedChanges: changes]]
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:57'
}
SWAPaneXRContainer class >> xrMenuUncommittedChangesLabel [
	^ SWAUncommittedChangesSearch current
		ifNil: ['Changes']
		ifNotNil: [:search | 'Changes: stop looking (', (search status ifNil: ['']), ')']
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> buttonBar [
	^ buttonBar
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> close [
	"SWAPane>>delete uninstalls a live call tally."
	Project current addDeferredUIMessage: [
		self hideFlaps.
		pane ifNotNil: [
			mainPanel removeMorph.
			pane flapHost: nil; delete.
			pane := nil].
		self remove].
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> edgeOfFlap: aKey [
	^ aKey caseOf: {
		[#source] -> [#bottom].
		[#data] -> [#top].
		[#header] -> [#top].
		[#marks] -> [#left]}
]

{
	#category : #viewer,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> faceViewerAt: aPoint [
	viewerDistance := (aPoint - mainPanel globalTranslation) length.
	mainPanel alignTowards: aPoint.
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> fit: aMorph asFlap: aKey [
	"Docked, a flap fills the pane's width or height through its layout; on its own it has no owner to fill."
	(self edgeOfFlap: aKey) == #left
		ifTrue: [
			aMorph vResizing: #rigid.
			aMorph height = pane height ifFalse: [aMorph height: pane height]]
		ifFalse: [
			aMorph hResizing: #rigid.
			aMorph width = pane width ifFalse: [aMorph width: pane width]].
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> fitFlaps [
	flapPanels keysAndValuesDo: [:key :panel |
		panel morph ifNotNil: [:morph | self fit: morph asFlap: key]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> flapPanels [
	^ flapPanels
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> flapsFitPane [
	^ flapPanels keys allSatisfy: [:key | | morph |
		morph := (flapPanels at: key) morph.
		morph isNil or: [(self edgeOfFlap: key) == #left
			ifTrue: [morph height = pane height]
			ifFalse: [morph width = pane width]]]
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> hasFlap: aKey [
	^ (flapPanels at: aKey ifAbsent: [^ false]) morph notNil
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> heightOf: aPanel [
	^ aPanel morph height / aPanel pixelsPerMeter
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> hideFlap: aKey [
	| panel morph |
	panel := flapPanels removeKey: aKey ifAbsent: [^ self].
	morph := panel morph.
	panel removeMorph.
	panel remove.
	morph ifNotNil: [morph delete].
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> hideFlaps [
	flapPanels keys do: [:each | self hideFlap: each].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> initialize [
	super initialize.
	flapPanels := Dictionary new.
	mainPanel := SRMorphPanel new
		grabTarget: self;
		localRotation: (Quaternion angle: 180 axis: Vector3 up);
		yourself.
	buttonBar := self newButtonBar.
	self addChildren: {mainPanel. buttonBar}.
	self name: 'SWA'.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> mainPanel [
	^ mainPanel
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> mount: aMorph [
	| morphicWorld |
	aMorph owner ifNotNil: [^ self].
	morphicWorld := self world ifNotNil: [:world | world morphicWorld].
	morphicWorld ifNil: [^ self].
	SRMorphPanel withoutAddingToWorldDo: [morphicWorld addMorph: aMorph].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 12:41'
}
SWAPaneXRContainer >> newButtonBar [
	^ SRButtonBar new
		grabTarget: self;
		addButton: 'Data' action: [self paneDo: [:each | each toggleData]];
		addButton: 'Close' action: [self close];
		yourself
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> offsetUp: aDistance tiltedBy: degrees [
	^ 0 @ (degrees degreeCos * aDistance) @ (degrees degreeSin * aDistance)
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> onGrabStarted: aHand [
	super onGrabStarted: aHand.
	mainPanel stopAligning.
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> onGrabStopped: aHand [
	"The world camera is the dropping avatar's while its hand acts."
	super onGrabStopped: aHand.
	self world ifNotNil: [:aWorld | self faceViewerAt: aWorld camera globalTranslation].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> onWorldChanged: oldWorld [
	super onWorldChanged: oldWorld.
	pane ifNotNil: [self mount: pane].
	flapPanels do: [:each | each morph ifNotNil: [:morph | self mount: morph]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> pane [
	^ pane
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> pane: aSWAPane [
	pane := aSWAPane.
	pane
		flapHost: self;
		hResizing: #rigid;
		vResizing: #rigid.
	mainPanel morph: pane.
	self mount: pane.
]

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> paneDo: aBlock [
	"Button actions run in the world process; morphs are changed in the UI process."
	Project current addDeferredUIMessage: [pane ifNotNil: aBlock].
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> paneExtent [
	"In metres."
	^ pane extent / mainPanel pixelsPerMeter
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> position: aPanel extent: aPoint onEdge: anEdge [
	"Hinged at the main pane's edge, turned toward the viewer as far as it lies beside or above them."
	| half side angle |
	half := self paneExtent / 2.
	anEdge == #left ifTrue: [
		side := -1.
		angle := self turnFor: mainPanel localPosition x - half x - 1cm - (aPoint x / 2) along: 1 side: side.
		^ aPanel
			localPosition: mainPanel localPosition
				+ ((side * (half x + 1cm + (angle degreeCos * aPoint x / 2))) @ 0 @ (angle degreeSin * aPoint x / 2));
			localRotation: mainPanel localRotation * (Quaternion angle: side negated * angle axis: Vector3 up)].
	side := anEdge == #top ifTrue: [1] ifFalse: [-1].
	angle := self turnFor: mainPanel localPosition y + (side * (half y + 1cm + (aPoint y / 2))) along: 2 side: side.
	aPanel
		localPosition: mainPanel localPosition
			+ (0 @ (side * (half y + 1cm + (angle degreeCos * aPoint y / 2))) @ (angle degreeSin * aPoint y / 2));
		localRotation: mainPanel localRotation * (Quaternion angle: side * angle axis: Vector3 right).
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> positionButtonBar [
	"Above the pane and whatever is stacked on it, tilted with that."
	| half |
	half := self paneExtent / 2.
	self topEdgeDo: [:position :angle |
		buttonBar
			localRotation: (Quaternion angle: angle axis: Vector3 right);
			localPosition: position + ((buttonBar slabWidth / 2 - half x) @ 0 @ 0)
				+ (self offsetUp: 1cm + (buttonBar slabHeight / 2) tiltedBy: angle)].
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> positionFlaps [
	"The header sits above the Data flap, as on the desktop."
	flapPanels keysAndValuesDo: [:key :panel |
		panel morph ifNotNil: [:morph |
			(key == #header and: [self hasFlap: #data])
				ifTrue: [self stack: panel above: (flapPanels at: #data)]
				ifFalse: [self position: panel extent: morph extent / panel pixelsPerMeter onEdge: (self edgeOfFlap: key)]]].
]

{
	#category : #flaps,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:38'
}
SWAPaneXRContainer >> showFlap: aKey morph: aMorph [
	"Laid out first: the panel takes its plane from the extent, and a shrink-wrapped flap still has the default one."
	| panel |
	self hideFlap: aKey.
	self fit: aMorph asFlap: aKey.
	aMorph fullBounds.
	panel := SRMorphPanel new
		grabTarget: self;
		morph: aMorph;
		yourself.
	flapPanels at: aKey put: panel.
	self addChild: panel.
	self mount: aMorph.
	self positionFlaps.
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> stack: aPanel above: aLowerPanel [
	"Continues the plane of aLowerPanel, which is hinged at the pane's top edge."
	self tiltedAbove: aLowerPanel height: (self heightOf: aLowerPanel) do: [:position :angle |
		aPanel
			localRotation: mainPanel localRotation * (Quaternion angle: angle axis: Vector3 right);
			localPosition: position + (self offsetUp: 1cm + ((self heightOf: aPanel) / 2) tiltedBy: angle)].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> step: deltaTime [
	super step: deltaTime.
	pane ifNil: [^ self].
	self flapsFitPane ifFalse: [self paneDo: [:each | self fitFlaps]].
	self positionFlaps.
	self positionButtonBar.
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> tiltedAbove: aPanel height: aHeight do: aBlock [
	"The middle of aPanel's upper edge and its tilt toward the viewer, from the layout of #position:extent:onEdge:."
	| half angle |
	half := self paneExtent / 2.
	angle := self turnFor: mainPanel localPosition y + half y + 1cm + (aHeight / 2) along: 2 side: 1.
	aBlock
		value: mainPanel localPosition + (0 @ (half y + 1cm + (angle degreeCos * aHeight)) @ (angle degreeSin * aHeight))
		value: angle.
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:25'
}
SWAPaneXRContainer >> topEdgeDo: aBlock [
	"Of the topmost panel above the pane: its middle and its tilt."
	| stack |
	stack := #(#data #header) select: [:each | self hasFlap: each] thenCollect: [:each | flapPanels at: each].
	stack isEmpty ifTrue: [^ aBlock value: mainPanel localPosition + (0 @ (self paneExtent y / 2) @ 0) value: 0].
	self tiltedAbove: stack first height: (self heightOf: stack first) do: [:position :angle |
		aBlock
			value: (stack allButFirst
				inject: position
				into: [:edge :each | edge + (self offsetUp: 1cm + (self heightOf: each) tiltedBy: angle)])
			value: angle].
]

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> turnFor: aCenter along: anAxisIndex side: aSide [
	"Degrees, at most 60, by which a flap centred at aCenter on the given axis lies outside the viewer."
	| viewer outside depth |
	viewer := self viewerPoint ifNil: [^ 0].
	outside := (aCenter - (viewer at: anAxisIndex)) * aSide.
	depth := viewer z - mainPanel localPosition z.
	(outside <= 0 or: [depth <= 0]) ifTrue: [^ 0].
	^ (outside / depth) arcTan radiansToDegrees min: 60
]

{
	#category : #viewer,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> viewerPoint [
	"In front of the main pane at the distance of the last drop, so turning the container does not move it."
	viewerDistance ifNil: [^ nil].
	^ mainPanel localPosition
		+ ((self globalTransform globalDirToLocal: mainPanel forward) normalized * viewerDistance)
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:55'
}
SWAPaneXRContainer >> wantsGrab [
	^ true
]
