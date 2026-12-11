"
The 3D presentation of a SWAXRCodeView: packages are plates and classes are buildings on the view's tiles, one storey per method, coloured as the view colours the method. Rebuilds when the view's revision moves.
"
Class {
	#name : #SWAXRCode,
	#superclass : #SRObject,
	#instVars : [
		'view',
		'edge',
		'plateHeight',
		'maxStoreyHeight',
		'maxHeight',
		'storeyFill',
		'boxesPerMesh',
		'boxes',
		'meshObjects',
		'builtRevision',
		'hitGroups',
		'shownSelection',
		'selectionWire',
		'labelObject'
	],
	#category : #'SqueakXRTools-SWA',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #geometry,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode class >> faces [
	"Normal, shade and corners of the unit cube, without the bottom face."
	^ {
		{0 @ 1 @ 0. 1.0. {0 @ 1 @ 0. 0 @ 1 @ 1. 1 @ 1 @ 1. 1 @ 1 @ 0}}.
		{0 @ 0 @ 1. 0.8. {0 @ 0 @ 1. 1 @ 0 @ 1. 1 @ 1 @ 1. 0 @ 1 @ 1}}.
		{0 @ 0 @ -1. 0.8. {1 @ 0 @ 0. 0 @ 0 @ 0. 0 @ 1 @ 0. 1 @ 1 @ 0}}.
		{1 @ 0 @ 0. 0.65. {1 @ 0 @ 1. 1 @ 0 @ 0. 1 @ 1 @ 0. 1 @ 1 @ 1}}.
		{-1 @ 0 @ 0. 0.65. {0 @ 0 @ 0. 0 @ 0 @ 1. 0 @ 1 @ 1. 0 @ 1 @ 0}}}
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCode class >> on: anXRCodeView [
	^ self new view: anXRCodeView
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:30'
}
SWAXRCode >> addBuildingFor: aClassNode on: aRectangle scale: aNumber storey: aHeight to: aCollection [
	"A layer per method category, as thick as its share of the class, so a method's volume is its share of the class; its methods as flats side by side in it."
	| base layers sizes total bottom |
	base := (self levelOf: aClassNode) * plateHeight.
	layers := view layersOf: aClassNode.
	layers isEmpty ifTrue: [
		^ aCollection add: (self boxFor: aClassNode on: aRectangle scale: aNumber from: base height: aHeight)].
	sizes := layers collect: [:each | view layerSizeOf: each].
	total := sizes inject: 0 into: [:sum :each | sum + each].
	bottom := base.
	layers with: sizes do: [:category :size | | thickness |
		thickness := layers size * aHeight * size / total.
		(view flatsOf: category in: aRectangle) do: [:flat |
			aCollection add: (self boxFor: flat key on: flat value scale: aNumber from: bottom height: thickness)].
		bottom := bottom + thickness].
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:56'
}
SWAXRCode >> addCustomMenuItemsTo: aMenu [
	"The node the ray is on, or else the selected one, the pane's flaps, then the map's Size and Color."
	| node overlay |
	overlay := self overlay.
	node := self menuNode.
	node ifNotNil: [
		aMenu
			addItem: 'Select ', node name
			action: [self inMorphic: [view selectTileNode: node]]
			keepOpen: false;
			addItem: 'Browse ', node name
			action: [self inMorphic: [view selectTileNode: node; browseSelected]]
			keepOpen: false.
		(view shouldLayoutChildrenOf: node) ifTrue: [
			aMenu addItem: 'Zoom in' action: [self inMorphic: [view zoomInto: node]] keepOpen: false]].
	aMenu addItem: 'Go back' action: [self inMorphic: [view zoomOut]] keepOpen: false.
	self addFlapItemsTo: aMenu.
	node ifNotNil: [
		aMenu addSubmenuItemFor: #node filledBy: [:sub | self addItemsOf: (overlay contextMenuFor: node) to: sub]].
	overlay sizeMenuMorph ifNotNil: [:sizeMenu |
		aMenu addSubmenuItemFor: #size filledBy: [:sub | self addItemsOf: sizeMenu to: sub]].
	overlay colorMenuMorph ifNotNil: [:colorMenu |
		aMenu addSubmenuItemFor: #color filledBy: [:sub | self addItemsOf: colorMenu to: sub]].
	aMenu
		addItem: 'Close'
		action: [self inMorphic: [self closeView]]
		keepOpen: false.
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:56'
}
SWAXRCode >> addFlapItemsTo: aMenu [
	| pane |
	pane := self pane ifNil: [^ self].
	aMenu
		addItem: ['Source: ', (pane showsSource ifTrue: ['on'] ifFalse: ['off'])]
		action: [self toggle: #toggleSource of: pane relabelling: aMenu]
		keepOpen: true;
		addItem: ['Marks: ', (pane showsMarks ifTrue: ['on'] ifFalse: ['off'])]
		action: [self toggle: #toggleMarks of: pane relabelling: aMenu]
		keepOpen: true.
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> addItemsOf: aMenuMorph to: anSRMenu [
	"Rows of the XR menu for the items of a Morphic menu; a submenu opens when picked. Invoked as MenuItemMorph>>invokeWithEvent: does, without an event."
	aMenuMorph items do: [:item |
		item subMenu
			ifNotNil: [:sub |
				anSRMenu
					addSubmenuItemFor: item contents asString
					filledBy: [:menu | self addItemsOf: sub to: menu]]
			ifNil: [
				anSRMenu
					addItem: item contents asString
					action: [self inMorphic: [
						item selector ifNotNil: [:selector |
							selector numArgs isZero
								ifTrue: [item target perform: selector]
								ifFalse: [item target perform: selector withArguments: (
									selector numArgs = item arguments size
										ifTrue: [item arguments]
										ifFalse: [item arguments copyWith: nil])]]]]
					keepOpen: false]].
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> aimedNode [
	"The node under a hand's ray on me, nil when no hand points here."
	self world ifNil: [^ nil].
	self world avatarsDo: [:avatar |
		avatar hands do: [:hand |
			(hand cursorTarget == self and: [hand cursorPoint notNil]) ifTrue: [
				(self boxAt: hand cursorPoint) ifNotNil: [:box | ^ box node]]]].
	^ nil
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAXRCode >> backEdgeCentre [
	^ self globalTransform localPointToGlobal: 0 @ 0 @ (self depth / 2) negated
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> boxAt: aGlobalPoint [
	"The box a hit point lies on; storeys come after their plate, so the last match is the one on top."
	| point tolerance |
	point := self globalTransform globalPointToLocal: aGlobalPoint.
	tolerance := 1mm.
	boxes reverseDo: [:box |
		((point x between: box origin x - tolerance and: box corner x + tolerance)
			and: [(point y between: box origin y - tolerance and: box corner y + tolerance)
			and: [point z between: box origin z - tolerance and: box corner z + tolerance]])
				ifTrue: [^ box]].
	^ nil
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCode >> boxFor: aNode on: aRectangle scale: aNumber from: aBase height: aHeight [
	"Inset so neighbouring flats show as separate."
	| ground gap |
	ground := self groundOf: aRectangle scale: aNumber.
	gap := 1mm.
	^ SWAXRCodeBox
		node: aNode
		origin: (ground x + gap) @ aBase @ (ground z + gap)
		extent: ((aRectangle width * aNumber - (2 * gap)) max: 0.5mm) @ (aHeight * storeyFill) @ ((aRectangle height * aNumber - (2 * gap)) max: 0.5mm)
		color: (view colorForNode: aNode)
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> boxes [
	^ boxes
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> boxesPerMesh: anInteger [
	"Indices are 16 bit: 20 vertices a box, so at most 3276 boxes in one mesh."
	boxesPerMesh := anInteger.
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAXRCode >> build [
	SWAMethodInfoCache batchDuring: [
		view ensureLayout.
		boxes := self computeBoxes].
	builtRevision := view revision.
	hitGroups := self computeHitGroups.
	self rebuildMeshes.
	self rebuildLabels.
	self ensureResizers.
	self showSelection.
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> buildingOf: aBox [
	aBox node kind == #class ifTrue: [^ aBox node].
	^ aBox node classNode ifNil: [aBox node]
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> closeView [
	"Back to the Code Map; the pane's container then takes the XR code away."
	(view ownerThatIsA: SWAPane)
		ifNil: [self remove]
		ifNotNil: [:pane | pane switchToCodeView: #codeMap].
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCode >> collisionGeometry [
	^ SWAXRCodeCollision new object: self; yourself
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:09'
}
SWAXRCode >> computeBoxes [
	| scale classTiles storey result |
	scale := self scale.
	classTiles := view tiles select: [:tile | tile key kind == #class].
	storey := self storeyHeightFor: (classTiles collect: [:tile | tile key]).
	result := OrderedCollection new.
	view tiles do: [:tile |
		tile key kind == #class
			ifTrue: [self addBuildingFor: tile key on: tile value scale: scale storey: storey to: result]
			ifFalse: [
				(#(#root #repository #package) includes: tile key kind) ifTrue: [
					result add: (self plateFor: tile key on: tile value scale: scale)]]].
	^ result asArray
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> computeHitGroups [
	"{lower corner. upper corner. boxes} per building and per plate, so a ray is tested against a few hundred bounds and only then against the storeys inside."
	| byBuilding order |
	byBuilding := IdentityDictionary new.
	order := OrderedCollection new.
	boxes do: [:box | | key |
		key := self buildingOf: box.
		(byBuilding at: key ifAbsentPut: [order add: key. OrderedCollection new]) add: box].
	^ order asArray collect: [:key | | group |
		group := byBuilding at: key.
		{group inject: group first origin into: [:lo :box | self min: lo with: box origin].
		 group inject: group first corner into: [:hi :box | self max: hi with: box corner].
		 group asArray}]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:54'
}
SWAXRCode >> depth [
	"Of the floor, toward the viewer."
	^ view extent y * self scale
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> distanceAlong: anOrigin direction: aDirection from: aLowerCorner to: anUpperCorner [
	"Slab test: the entry distance of the ray into the box, or nil."
	| near far |
	near := Float infinity negated.
	far := Float infinity.
	#(#x #y #z) do: [:axis | | origin direction low high |
		origin := anOrigin perform: axis.
		direction := aDirection perform: axis.
		low := aLowerCorner perform: axis.
		high := anUpperCorner perform: axis.
		direction abs < 1.0e-9
			ifTrue: [(origin < low or: [origin > high]) ifTrue: [^ nil]]
			ifFalse: [| t1 t2 |
				t1 := low - origin / direction.
				t2 := high - origin / direction.
				near := near max: (t1 min: t2).
				far := far min: (t1 max: t2)]].
	(near > far or: [far < 0]) ifTrue: [^ nil].
	^ near max: 0
]

{
	#category : #placing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:12'
}
SWAXRCode >> dragTo: aMatrix4x4 [
	"Carried by the hand, turned only about the vertical."
	self
		globalRotation: (self levelRotationFrom: aMatrix4x4 rotationQuaternion);
		globalTranslation: aMatrix4x4 translation.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCode >> edge [
	"The side of the square floor."
	^ edge
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> edge: aLength [
	edge := aLength.
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCode >> ensureResizers [
	self resizers isEmpty ifTrue: [
		#(#bottomLeft #bottomRight) do: [:corner |
			self addChild: (SWAXRCodeResizer new panel: self; corner: corner; yourself)]].
	self snapResizers.
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:09'
}
SWAXRCode >> groundOf: aRectangle scale: aNumber [
	"The plan's y runs down the pane and becomes z, toward the viewer."
	^ (aRectangle left - (view extent x / 2) * aNumber) @ 0 @ (aRectangle top - (view extent y / 2) * aNumber)
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> hitFor: aRay [
	| transform origin direction best bestDistance point |
	hitGroups ifNil: [^ nil].
	transform := self globalTransform.
	origin := transform globalPointToLocal: aRay origin.
	direction := transform globalDirToLocal: aRay forward.
	hitGroups do: [:group |
		(self distanceAlong: origin direction: direction from: group first to: group second) ifNotNil: [:entry |
			(bestDistance isNil or: [entry < bestDistance]) ifTrue: [
				group third do: [:box |
					(self distanceAlong: origin direction: direction from: box origin to: box corner) ifNotNil: [:distance |
						(bestDistance isNil or: [distance < bestDistance]) ifTrue: [
							bestDistance := distance.
							best := box]]]]]].
	best ifNil: [^ nil].
	point := transform localPointToGlobal: origin + (direction * bestDistance).
	^ SRIntersectionResult new
		object: self;
		point: point;
		distance: (point - aRay origin) length;
		yourself
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCode >> hitGroups [
	^ hitGroups
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> inMorphic: aBlock [
	"Menu actions change the view, which belongs to the Morphic process."
	Project current addDeferredUIMessage: aBlock.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCode >> initialize [
	super initialize.
	edge := 1.5 m.
	plateHeight := 1 cm.
	maxStoreyHeight := 2 cm.
	maxHeight := 60 cm.
	storeyFill := 0.8.
	boxesPerMesh := 3000.
	boxes := #().
	meshObjects := #().
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> isApp [
	^ true
]

{
	#category : #placing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:12'
}
SWAXRCode >> isLevel [
	^ (self globalRotation rotateVector: 0 @ 1 @ 0) y > 0.9999
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> levelOf: aNode [
	^ aNode depth - view currentNode depth
]

{
	#category : #placing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:13'
}
SWAXRCode >> levelRotationFrom: aQuaternion [
	"Only the turn about the vertical: the floor always lies flat. A hand pointing straight up or down turns it by its back instead."
	| facing |
	facing := aQuaternion rotateVector: 0 @ 0 @ 1.
	(facing x @ 0 @ facing z) length < 0.001 ifTrue: [facing := (aQuaternion rotateVector: 0 @ 1 @ 0) negated].
	^ Quaternion angle: (facing x arcTan: facing z) radiansToDegrees axis: Vector3 up
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> max: aVector3 with: anotherVector3 [
	^ (aVector3 x max: anotherVector3 x) @ (aVector3 y max: anotherVector3 y) @ (aVector3 z max: anotherVector3 z)
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> menuNode [
	^ self aimedNode ifNil: [view selectedNode]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> meshObjects [
	^ meshObjects
]

{
	#category : #meshes,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:08'
}
SWAXRCode >> meshSourceFor: someBoxes [
	| faces count vertices normals texcoords colors indices v |
	faces := self class faces.
	count := someBoxes size * faces size * 4.
	vertices := SRMeshSourceRaw verticesClass new: count * 3.
	normals := SRMeshSourceRaw normalsClass new: count * 3.
	texcoords := SRMeshSourceRaw texcoordsClass new: count * 2.
	colors := SRMeshSourceRaw colorsClass new: count * 4.
	indices := SRMeshSourceRaw indicesClass new: count // 4 * 6.
	v := 0.
	someBoxes do: [:box |
		faces do: [:face | | rgba |
			rgba := self rgbaOf: box color shade: face second.
			face third doWithIndex: [:corner :k | | i |
				i := v + k - 1.
				vertices
					at: i * 3 + 1 put: (box origin x + (corner x * box extent x)) asFloat;
					at: i * 3 + 2 put: (box origin y + (corner y * box extent y)) asFloat;
					at: i * 3 + 3 put: (box origin z + (corner z * box extent z)) asFloat.
				normals
					at: i * 3 + 1 put: face first x asFloat;
					at: i * 3 + 2 put: face first y asFloat;
					at: i * 3 + 3 put: face first z asFloat.
				1 to: 4 do: [:c | colors at: i * 4 + c put: (rgba at: c)]].
			#(0 1 2 0 2 3) doWithIndex: [:offset :k | indices at: v // 4 * 6 + k put: v + offset].
			v := v + 4]].
	^ SRMeshSourceRaw new
		editDo: [:source | source vertices: vertices; normals: normals; texcoords: texcoords; colors: colors; indices: indices];
		yourself
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> min: aVector3 with: anotherVector3 [
	^ (aVector3 x min: anotherVector3 x) @ (aVector3 y min: anotherVector3 y) @ (aVector3 z min: anotherVector3 z)
]

{
	#category : #selection,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> node: aNode isUnder: anotherNode [
	| each |
	each := aNode.
	[each isNil] whileFalse: [
		each == anotherNode ifTrue: [^ true].
		each := each parent].
	^ false
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> onButtonPress: anEvent [
	"Selected in the view, which the Morphic process owns."
	| node |
	(anEvent pressed and: [anEvent button == #trigger]) ifFalse: [^ self].
	node := (self boxAt: anEvent point) ifNil: [^ self] ifNotNil: [:box | box node].
	Project current addDeferredUIMessage: [view selectTileNode: node].
	anEvent handled: true.
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:54'
}
SWAXRCode >> overlay [
	"The pane's overlay builds the Code Map's menus; a view without a pane gets one of its own."
	^ view overlayMorph ifNil: [SWACodeTreemapOverlay new treemapMorph: view; yourself]
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:56'
}
SWAXRCode >> pane [
	"nil when the view is not in a pane, as in tests."
	^ view ownerThatIsA: SWAPane
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCode >> plateFor: aNode on: aRectangle scale: aNumber [
	| ground |
	ground := self groundOf: aRectangle scale: aNumber.
	^ SWAXRCodeBox
		node: aNode
		origin: ground x @ ((self levelOf: aNode) * plateHeight) @ ground z
		extent: (aRectangle width * aNumber) @ plateHeight @ (aRectangle height * aNumber)
		color: (view colorForNode: aNode)
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> plateHeight [
	^ plateHeight
]

{
	#category : #meshes,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCode >> rebuildLabels [
	labelObject ifNotNil: [:each | each remove].
	labelObject := (SWAXRCodeLabels on: self) meshObject ifNotNil: [:each | self addChild: each].
]

{
	#category : #meshes,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:08'
}
SWAXRCode >> rebuildMeshes [
	meshObjects do: [:each | each remove].
	meshObjects := (1 to: boxes size by: boxesPerMesh) asArray collect: [:start |
		self addChild: (SRMeshObject withMesh: (SRMesh withSource: (self meshSourceFor:
			(boxes copyFrom: start to: (start + boxesPerMesh - 1 min: boxes size)))))].
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> renderOn: aRenderer [
	selectionWire ifNil: [^ self].
	aRenderer withTransform: self globalTransform do: [
		Raylib
			drawCubeWiresPosition: (selectionWire at: 1)
			width: (selectionWire at: 2)
			height: (selectionWire at: 3)
			length: (selectionWire at: 4)
			color: (selectionWire at: 5)].
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAXRCode >> resizeToReach: aGlobalPoint [
	"Scales about the back edge, which stays put, so that the dragged front corner lands at aGlobalPoint."
	| local reach back |
	local := self globalTransform globalPointToLocal: aGlobalPoint.
	reach := (local x abs / (self width / 2)) max: (local z + (self depth / 2)) / self depth.
	reach > 0 ifFalse: [^ self].
	back := self backEdgeCentre.
	self sizeFactor: self sizeFactor * reach.
	self globalTranslation: self globalTranslation + (back - self backEdgeCentre).
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCode >> resizers [
	^ self children select: [:each | each isKindOf: SWAXRCodeResizer]
]

{
	#category : #meshes,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCode >> rgbaOf: aColor shade: aNumber [
	"Shading is baked in: the default shader is unlit, and unlit, the boxes read as flat tiles from above."
	^ {
		(aColor red * aNumber * 255) rounded min: 255.
		(aColor green * aNumber * 255) rounded min: 255.
		(aColor blue * aNumber * 255) rounded min: 255.
		255}
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:09'
}
SWAXRCode >> scale [
	"Metres per pixel of the view: the longer side of the plan spans the edge."
	^ edge / (view extent x max: view extent y)
]

{
	#category : #selection,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> selectedBoxes [
	| selected |
	selected := view selectedNode ifNil: [^ #()].
	^ boxes select: [:box | self node: box node isUnder: selected]
]

{
	#category : #selection,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> selectionBounds [
	"Lower and upper corner of the outline, or nil."
	| centre half |
	selectionWire ifNil: [^ nil].
	centre := (selectionWire at: 1) x @ (selectionWire at: 1) y @ (selectionWire at: 1) z.
	half := (selectionWire at: 2) @ (selectionWire at: 3) @ (selectionWire at: 4) / 2.
	^ {centre - half. centre + half}
]

{
	#category : #selection,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCode >> showSelection [
	"The wire is kept as Raylib structs: rendering only passes them on."
	| selected lo hi centre |
	shownSelection := view selectedNode.
	selected := self selectedBoxes.
	selected isEmpty ifTrue: [^ selectionWire := nil].
	lo := selected inject: selected first origin into: [:min :box | self min: min with: box origin].
	hi := selected inject: selected first corner into: [:max :box | self max: max with: box corner].
	lo := lo - (2mm @ 2mm @ 2mm).
	hi := hi + (2mm @ 2mm @ 2mm).
	centre := lo + hi / 2.
	selectionWire := {
		RlVector3 new x: centre x asFloat; y: centre y asFloat; z: centre z asFloat; yourself.
		(hi x - lo x) asFloat. (hi y - lo y) asFloat. (hi z - lo z) asFloat.
		RlColor new r: 255; g: 255; b: 255; a: 255; yourself}.
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCode >> sizeFactor [
	^ self localScale x
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCode >> sizeFactor: aNumber [
	self localScale: (aNumber min: 5 max: 0.2) asVector3.
]

{
	#category : #resizing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCode >> snapResizers [
	self resizers do: [:each | each snapToCorner].
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:12'
}
SWAXRCode >> step: deltaTime [
	self isLevel ifFalse: [self globalRotation: (self levelRotationFrom: self globalRotation)].
	view revision = builtRevision ifFalse: [^ self build].
	view selectedNode == shownSelection ifFalse: [self showSelection].
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:37'
}
SWAXRCode >> storeyHeightFor: classNodes [
	| most |
	most := classNodes inject: 1 into: [:max :each | max max: (view layersOf: each) size].
	^ maxStoreyHeight min: maxHeight / most
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 16:56'
}
SWAXRCode >> toggle: aSelector of: aPane relabelling: aMenu [
	"The toggle runs in Morphic, after the menu has redrawn its labels: they are redrawn again once it ran."
	self inMorphic: [
		aPane perform: aSelector.
		self world ifNotNil: [:world | world addDeferredFrameMessage: [aMenu labelsChanged]]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> view [
	^ view
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCode >> view: aTreemapMorph [
	view := aTreemapMorph.
]

{
	#category : #picking,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:02'
}
SWAXRCode >> wantsGrab [
	^ true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCode >> width [
	"Of the floor, at size factor 1."
	^ view extent x * self scale
]
