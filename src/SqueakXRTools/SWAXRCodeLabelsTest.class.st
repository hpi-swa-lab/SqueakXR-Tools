Class {
	#name : #SWAXRCodeLabelsTest,
	#superclass : #TestCase,
	#instVars : [
		'xrCode',
		'labels'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> heightOf: aLabel [
	^ ((aLabel at: 2) - (aLabel at: 4)) length
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> setUp [
	| view |
	super setUp.
	view := SWAXRCodeView on: (SWACodeRootNode new name: 'two'; addPackages: 'SWA-Widgets, SWA-Graphviz'; yourself).
	view extent: 800 @ 600.
	xrCode := SWAXRCode on: view.
	xrCode build.
	labels := SWAXRCodeLabels on: xrCode.
	labels collect.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testEveryLabelIsReadable [
	labels labels do: [:each |
		self assert: (self heightOf: each) >= (SWAXRCodeLabels minimumTextHeight - 0.0001).
		self assert: (self heightOf: each) <= (SWAXRCodeLabels maximumTextHeight + 0.0001)].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testLabelsStayOnTheirBuilding [
	labels labels do: [:each |
		self assert: (xrCode hitGroups anySatisfy: [:group | | lo hi |
			lo := group first - (2mm @ 2mm @ 2mm).
			hi := group second + (2mm @ 2mm @ 2mm).
			{each at: 2. each at: 3. each at: 4} allSatisfy: [:corner |
				(corner x between: lo x and: hi x) and: [corner z between: lo z and: hi z]]])].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testMethodNamesSitOnTheFrontOfTheirFlat [
	| fronts |
	fronts := labels labels select: [:each | (each at: 5) z = 1].
	self assert: fronts notEmpty.
	fronts do: [:each | | flat |
		flat := xrCode boxes detect: [:box | box node name = each first and: [((each at: 2) z - box corner z) abs < 1mm]].
		self assert: (self widthOf: each) <= (flat corner x - flat origin x).
		self assert: (self heightOf: each) <= (flat corner y - flat origin y)].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testOneQuadPerLabel [
	| source |
	labels pack.
	source := labels meshSource.
	self assert: labels labels size * 4 * 3 equals: source vertices size.
	self assert: labels labels size * 6 equals: source indices size.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testPackingKeepsTheOrderAndDropsOnlyTheTail [
	| collected |
	collected := labels labels collect: [:each | each first].
	labels pack.
	self assert: (collected first: labels labels size) asArray equals: (labels labels collect: [:each | each first]) asArray.
	labels labels do: [:each | self assert: ((0 @ 0 extent: SWAXRCodeLabels atlasExtent) containsRect: (each at: 6))].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testRoofsCarryTheClassNames [
	| roofs classNames |
	roofs := labels labels select: [:each | (each at: 5) y = 1].
	classNames := (xrCode hitGroups collect: [:group | xrCode buildingOf: group third first]) select: [:each | each kind == #class] thenCollect: [:each | each name].
	self assert: roofs notEmpty.
	roofs do: [:each | self assert: (classNames includes: each first)].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabelsTest >> testTextContrastsWithItsFace [
	labels pack.
	labels labels do: [:each | | ink |
		ink := labels inkFor: (each at: 7).
		self assert: ((ink luminance - (each at: 7) luminance) abs) > 0.3].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabelsTest >> testTheAtlasHasNoBackgroundBoxes [
	"Only text is white: the shader discards the rest, so no rectangle shows around a name."
	| form |
	labels pack.
	form := labels atlasSource form.
	labels labels do: [:each | | rect |
		rect := each at: 6.
		self assert: (form colorAt: rect origin) green < 0.5.
		self assert: (form colorAt: rect corner - 1) green < 0.5].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> testTheXRCodeCarriesItsLabels [
	self assert: (xrCode children anySatisfy: [:each | (each isKindOf: SRMeshObject) and: [each material texture notNil]]).
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:40'
}
SWAXRCodeLabelsTest >> widthOf: aLabel [
	^ ((aLabel at: 3) - (aLabel at: 2)) length
]
