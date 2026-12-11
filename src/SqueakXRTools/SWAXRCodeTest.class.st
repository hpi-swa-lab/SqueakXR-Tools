Class {
	#name : #SWAXRCodeTest,
	#superclass : #TestCase,
	#instVars : [
		'view',
		'xrCode'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> aBuildingWithMethods [
	^ (self classTiles detect: [:tile | (view layersOf: tile key) size > 1]) key
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> boxesOf: aClassNode [
	^ xrCode boxes select: [:box | box node classNode == aClassNode]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:10'
}
SWAXRCodeTest >> classTiles [
	^ view tiles select: [:tile | tile key kind == #class]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> does: aBox overlap: anotherBox [
	^ (aBox origin x < anotherBox corner x and: [anotherBox origin x < aBox corner x])
		and: [aBox origin z < anotherBox corner z and: [anotherBox origin z < aBox corner z]]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:55'
}
SWAXRCodeTest >> menuLabelsFor: anSRMenu [
	^ (anSRMenu instVarNamed: 'items') collect: [:each | each first isString ifTrue: [each first] ifFalse: [each first value]]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> plateUnder: aClassNode [
	^ xrCode boxes detect: [:box | box node == aClassNode parent]
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> setUp [
	super setUp.
	view := SWAXRCodeView on: (SWACodeRootNode new name: 'SWA-Widgets'; addPackages: 'SWA-Widgets'; yourself).
	view extent: 800 @ 600.
	xrCode := SWAXRCode on: view.
	xrCode build.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:13'
}
SWAXRCodeTest >> testADragKeepsItLevel [
	| matrix facing |
	matrix := ((Quaternion angle: 40 axis: Vector3 up) * (Quaternion angle: 30 axis: Vector3 right)) asMatrix4x4.
	matrix translation: 1 @ 2 @ 3.
	xrCode dragTo: matrix.
	self assert: xrCode isLevel.
	self assert: (xrCode globalTranslation - (1 @ 2 @ 3)) length < 0.001.
	facing := xrCode globalRotation rotateVector: 0 @ 0 @ 1.
	self assert: (facing - ((matrix rotationQuaternion rotateVector: 0 @ 0 @ 1) * (1 @ 0 @ 1)) normalized) length < 0.001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> testAMeshHasTwentyVerticesPerBox [
	| source |
	source := xrCode meshSourceFor: (xrCode boxes first: 3).
	self assert: 3 * 20 * 3 equals: source vertices size.
	self assert: (source indices inject: 0 into: [:max :each | max max: each]) equals: 3 * 20 - 1.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> testARayBesideItHitsNothing [
	self assert: (xrCode collisionGeometry rayIntersection: (SRRay origin: 10 @ 2 @ 10 forward: 0 @ -1 @ 0)) isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testARayDownOntoABuildingHitsItsTopStorey [
	| top centre hit |
	top := (self boxesOf: self aBuildingWithMethods) last.
	centre := self topCentreOf: top.
	hit := xrCode collisionGeometry rayIntersection: (SRRay origin: centre x @ 2 @ centre z forward: 0 @ -1 @ 0).
	self assert: hit object == xrCode.
	self assert: (hit point y closeTo: top corner y).
	self assert: (xrCode boxAt: hit point) == top.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:03'
}
SWAXRCodeTest >> testAResizeHoldsStillWhileTheHandDoes [
	| resizer target factor |
	xrCode ensureResizers.
	resizer := xrCode resizers detect: [:each | each corner == #bottomLeft].
	resizer onGrabStarted: nil.
	resizer dragTo: (Matrix4x4 withOffset: resizer cornerPosition).
	target := resizer cornerPosition - (5cm @ 0 @ -5cm).
	resizer dragTo: (Matrix4x4 withOffset: target).
	factor := xrCode sizeFactor.
	5 timesRepeat: [resizer dragTo: (Matrix4x4 withOffset: target)].
	self assert: (xrCode sizeFactor closeTo: factor).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:13'
}
SWAXRCodeTest >> testAStepLevelsATiltedXRCode [
	xrCode globalRotation: (Quaternion angle: 25 axis: Vector3 right).
	self deny: xrCode isLevel.
	xrCode step: 0.
	self assert: xrCode isLevel.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testATriggerPressOnAStoreyIsHandled [
	| event |
	event := SRInputEventButton new
		button: #trigger;
		pressed: true;
		point: (self topCentreOf: (self boxesOf: self aBuildingWithMethods) last);
		yourself.
	xrCode onButtonPress: event.
	self assert: event handled.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> testBoxesTakeTheViewsColours [
	view colorMode: #loc.
	xrCode build.
	xrCode boxes do: [:box | self assert: (view colorForNode: box node) equals: box color].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:38'
}
SWAXRCodeTest >> testBuildingsStandOnTheirPackagePlate [
	self classTiles do: [:tile | | plate lowest |
		plate := self plateUnder: tile key.
		lowest := (self boxesOf: tile key) detectMin: [:box | box origin y].
		self assert: (plate corner y closeTo: lowest origin y).
		self assert: (lowest origin x between: plate origin x and: plate corner x).
		self assert: (lowest origin z between: plate origin z and: plate corner z)].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:03'
}
SWAXRCodeTest >> testDraggingAFrontCornerScalesAboutTheBackEdge [
	| back resizer corner |
	back := xrCode backEdgeCentre.
	xrCode ensureResizers.
	resizer := xrCode resizers detect: [:each | each corner == #bottomRight].
	corner := resizer cornerPosition.
	resizer onGrabStarted: nil.
	resizer dragTo: (Matrix4x4 withOffset: corner).
	resizer dragTo: (Matrix4x4 withOffset: corner + (10cm @ 0 @ 10cm)).
	self assert: xrCode sizeFactor > 1.
	self assert: (xrCode backEdgeCentre - back) length < 0.001.
	self assert: ((resizer cornerPosition - (corner + (10cm @ 0 @ 10cm))) x abs < 0.001
		or: [(resizer cornerPosition - (corner + (10cm @ 0 @ 10cm))) z abs < 0.001]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testEveryMethodIsAFlat [
	self classTiles do: [:tile | | expected |
		expected := (view layersOf: tile key) inject: Set new into: [:set :each | set addAll: (view flatNodesOf: each); yourself].
		expected isEmpty ifTrue: [expected := Set with: tile key].
		self assert: expected equals: ((self boxesOf: tile key) collect: [:box | box node]) asSet].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testFlatsOfALayerDoNotOverlap [
	(view layersOf: self aBuildingWithMethods) do: [:category | | flats |
		flats := xrCode boxes select: [:box | box node parent == category].
		flats do: [:a | flats do: [:b | a == b ifFalse: [self deny: (self does: a overlap: b)]]]].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> testFollowsTheViewWhenItChanges [
	| before |
	before := xrCode boxes.
	xrCode step: 0.
	self assert: before == xrCode boxes.
	view colorMode: #loc.
	xrCode step: 0.
	self deny: before == xrCode boxes.
	xrCode boxes do: [:box | self assert: (view colorForNode: box node) equals: box color].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAXRCodeTest >> testHandlesKeepTheirSizeInTheWorld [
	xrCode ensureResizers.
	xrCode sizeFactor: 2.
	xrCode snapResizers.
	xrCode resizers do: [:each |
		self assert: (each globalScale x closeTo: SWAXRCodeResizer handleSize)].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> testItLiesFlatAroundItsOrigin [
	| halfX halfZ root |
	halfX := xrCode edge / 2 + 0.001.
	halfZ := xrCode edge * 600 / 800 / 2 + 0.001.
	xrCode boxes do: [:box |
		self assert: (box origin x between: halfX negated and: halfX).
		self assert: (box corner x between: halfX negated and: halfX).
		self assert: (box origin z between: halfZ negated and: halfZ).
		self assert: (box corner z between: halfZ negated and: halfZ).
		self assert: box origin y >= 0].
	root := xrCode boxes detect: [:box | box node kind == #root].
	self assert: (root extent x closeTo: xrCode edge).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:30'
}
SWAXRCodeTest >> testLayersAreAsThickAsTheirShareOfTheClass [
	| building layers heights sizes |
	building := self aBuildingWithMethods.
	layers := view layersOf: building.
	heights := layers collect: [:category |
		((self boxesOf: building) detect: [:box | box node parent == category]) extent y].
	sizes := layers collect: [:category | view layerSizeOf: category].
	2 to: layers size do: [:i |
		self assert: (((heights at: i) / heights first) closeTo: (sizes at: i) / sizes first)].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testLayersRiseInCategoryOrder [
	| building layerBottoms |
	building := self aBuildingWithMethods.
	layerBottoms := (view layersOf: building) collect: [:category |
		((self boxesOf: building) select: [:box | box node parent == category]) collect: [:box | box origin y]].
	layerBottoms do: [:bottoms | self assert: bottoms asSet size equals: 1].
	layerBottoms overlappingPairsDo: [:below :above | self assert: above first > below first].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:55'
}
SWAXRCodeTest >> testMorphicMenuItemsBecomeRows [
	| node morphic menu |
	node := self aBuildingWithMethods.
	morphic := xrCode overlay contextMenuFor: node.
	menu := SRMenu new.
	xrCode addItemsOf: morphic to: menu.
	self
		assert: (morphic items collect: [:each | each subMenu ifNil: [each contents asString] ifNotNil: [SRMenu submenuLabelFor: each contents asString]]) asArray
		equals: (self menuLabelsFor: menu) asArray.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeTest >> testNoSelectionNoOutline [
	view selectTileNode: nil.
	xrCode step: 0.
	self assert: xrCode selectionBounds isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeTest >> testOneMeshObjectPerBatchOfBoxes [
	xrCode boxesPerMesh: 10.
	xrCode build.
	self assert: (xrCode boxes size / 10) ceiling equals: xrCode meshObjects size.
	self assert: (xrCode meshObjects allSatisfy: [:each | each parent == xrCode]).
	xrCode meshObjects do: [:each |
		self assert: each mesh source indices size equals: each mesh source vertices size // 12 * 6].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testPackagesStandApart [
	| plates |
	view := SWAXRCodeView on: (SWACodeRootNode new name: 'two'; addPackages: 'SWA-Widgets, SWA-Graphviz'; yourself).
	view extent: 800 @ 600.
	xrCode := SWAXRCode on: view.
	xrCode build.
	plates := xrCode boxes select: [:box | box node kind == #package].
	self assert: 2 equals: plates size.
	self deny: (self does: plates first overlap: plates second).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testSelectingACategoryOutlinesItsLayer [
	| building category layer bounds |
	building := self aBuildingWithMethods.
	category := (view layersOf: building) first.
	layer := (self boxesOf: building) select: [:box | box node parent == category].
	view selectTileNode: category.
	xrCode step: 0.
	bounds := xrCode selectionBounds.
	self assert: (bounds second y between: layer first corner y and: layer first corner y + 3mm).
	self assert: bounds second y < ((self boxesOf: building) detectMax: [:box | box corner y]) corner y.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testSelectingAClassOutlinesItsBuilding [
	| boxes bounds |
	boxes := self boxesOf: self aBuildingWithMethods.
	view selectTileNode: self aBuildingWithMethods.
	xrCode step: 0.
	bounds := xrCode selectionBounds.
	self assert: bounds first y <= (boxes detectMin: [:box | box origin y]) origin y.
	self assert: bounds second y >= (boxes detectMax: [:box | box corner y]) corner y.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> testSelectingAMethodOutlinesItsFlat [
	| flat bounds |
	flat := (self boxesOf: self aBuildingWithMethods) first.
	view selectTileNode: flat node.
	xrCode step: 0.
	bounds := xrCode selectionBounds.
	self assert: (bounds first y between: flat origin y - 3mm and: flat origin y).
	self assert: (bounds second x between: flat corner x and: flat corner x + 3mm).
	self assert: (bounds second z between: flat corner z and: flat corner z + 3mm).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:55'
}
SWAXRCodeTest >> testTheMenuOffersTheSelectedNodeAndTheMapsMenus [
	| method menu labels |
	method := (self boxesOf: self aBuildingWithMethods) first node.
	view selectTileNode: method.
	menu := SRMenu new.
	xrCode addCustomMenuItemsTo: menu.
	labels := self menuLabelsFor: menu.
	self assert: (labels includes: 'Select ', method name).
	self assert: (labels includes: 'Browse ', method name).
	#(#node #size #color) do: [:each | self assert: (labels includes: (SRMenu submenuLabelFor: each))].
	self assert: (labels includes: 'Close').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAXRCodeTest >> testTheSizeFactorIsBounded [
	xrCode sizeFactor: 100.
	self assert: 5 equals: xrCode sizeFactor.
	xrCode sizeFactor: 0.
	self assert: (xrCode sizeFactor closeTo: 0.2).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:55'
}
SWAXRCodeTest >> testTheXRCodeIsTheAppOfItsParts [
	self assert: xrCode isApp.
	xrCode children do: [:each | self assert: each app == xrCode].
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCodeTest >> topCentreOf: aBox [
	^ (aBox origin x + aBox corner x / 2) @ aBox corner y @ (aBox origin z + aBox corner z / 2)
]
