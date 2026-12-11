"
The names on a SWAXRCode: class names on the roofs, categories on the left side of their layer, methods on the front of the flats that face the viewer, each only where it is readable. All strings share one texture, drawn as one mesh of quads.
"
Class {
	#name : #SWAXRCodeLabels,
	#superclass : #Object,
	#instVars : [
		'xrCode',
		'font',
		'labels',
		'atlas'
	],
	#category : #'SqueakXRTools-SWA',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels class >> atlasExtent [
	"8 MB of Form; when full, the smallest labels are left out."
	^ 2048 @ 1024
]

{
	#category : #shaders,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels class >> codeLabel [
	<shaderSource: #codeLabel>
	"Letters only: the atlas holds white text on black, the black is discarded, the vertex colour paints the rest."
	^ {
		#frag -> '
#version 450

layout(location = 0) in vec2 fragTexCoord;
layout(location = 1) in vec4 fragColor;

layout(binding = 0) uniform sampler2D texture0;

layout(location = 0) out vec4 finalColor;

void main()
{
	float ink = texture(texture0, fragTexCoord).g;
	if (ink < 0.5) discard;
	finalColor = vec4(fragColor.rgb, 1.0);
}'
	} as: Dictionary
]

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels class >> maximumTextHeight [
	^ 3cm
]

{
	#category : #defaults,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels class >> minimumTextHeight [
	^ 5mm
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels class >> on: anXRCode [
	^ self new setXRCode: anXRCode
]

{
	#category : #collecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> add: aString on: aColor centre: aCentre right: aRightUnit up: anUpUnit normal: aNormal width: aWidth height: aHeight to: aCollection [
	"aColor is the face's, for the text to stand out against."
	| height pixels halfWidth halfHeight |
	height := (self textHeightFor: aString width: aWidth height: aHeight) ifNil: [^ self].
	pixels := self pixelExtentOf: aString.
	halfHeight := height / 2.
	halfWidth := height * pixels x / pixels y / 2.
	aCollection add: {
		aString.
		aCentre - (aRightUnit * halfWidth) + (anUpUnit * halfHeight).
		aCentre + (aRightUnit * halfWidth) + (anUpUnit * halfHeight).
		aCentre - (aRightUnit * halfWidth) - (anUpUnit * halfHeight).
		aNormal.
		nil.
		aColor}.
]

{
	#category : #atlas,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> atlasSource [
	| source |
	source := SRTextureSourceForm width: self class atlasExtent x height: self class atlasExtent y fill: Color black.
	source editDo: [:each |
		labels do: [:label |
			each drawString: label first at: (label at: 6) origin + (4 @ 2) color: Color white on: Color black font: font]].
	^ source
]

{
	#category : #collecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> collect [
	"Roofs first, so a full atlas drops method names rather than class names."
	| roofs sides fronts |
	roofs := OrderedCollection new.
	sides := OrderedCollection new.
	fronts := OrderedCollection new.
	xrCode hitGroups do: [:group | | building |
		building := xrCode buildingOf: group third first.
		building kind == #class ifTrue: [
			self roofOf: building boxes: group third from: group first to: group second to: roofs.
			self layersOf: group third from: group first to: group second sides: sides fronts: fronts]].
	labels := roofs , sides , fronts.
]

{
	#category : #atlas,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> inkFor: aColor [
	^ aColor luminance > 0.55
		ifTrue: [Color black]
		ifFalse: [Color white]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels >> labels [
	"{string. top left. top right. bottom left. normal. atlas rectangle}, in the XR code's frame."
	^ labels
]

{
	#category : #collecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> layersOf: someBoxes from: aLowerCorner to: anUpperCorner sides: sideLabels fronts: frontLabels [
	"Categories on the left side, methods on the front of the flats that reach it."
	((someBoxes select: [:box | box node kind == #method]) groupBy: [:box | box node parent])
		keysAndValuesDo: [:category :flats | | bottom top |
			bottom := (flats detectMin: [:box | box origin y]) origin y.
			top := (flats detectMax: [:box | box corner y]) corner y.
			self
				add: category name
				on: (flats detectMin: [:box | box origin x]) color
				centre: (aLowerCorner x - 0.5mm) @ (bottom + top / 2) @ (aLowerCorner z + anUpperCorner z / 2)
				right: 0 @ 0 @ 1
				up: 0 @ 1 @ 0
				normal: -1 @ 0 @ 0
				width: anUpperCorner z - aLowerCorner z
				height: top - bottom
				to: sideLabels.
			(flats select: [:box | box corner z >= (anUpperCorner z - 1.5mm)]) do: [:box |
				self
					add: box node name
					on: box color
					centre: (box origin x + box corner x / 2) @ (box origin y + box corner y / 2) @ (box corner z + 0.5mm)
					right: 1 @ 0 @ 0
					up: 0 @ 1 @ 0
					normal: 0 @ 0 @ 1
					width: box corner x - box origin x
					height: box corner y - box origin y
					to: frontLabels]].
]

{
	#category : #building,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> meshObject [
	"nil when no name is readable anywhere."
	| object |
	self collect; pack.
	labels isEmpty ifTrue: [^ nil].
	object := SRMeshObject withMesh: (SRMesh withSource: self meshSource).
	object material
		shader: SRShader codeLabel;
		texture: (SRTexture withSource: self atlasSource).
	^ object
]

{
	#category : #atlas,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> meshSource [
	| extent count vertices normals texcoords colors indices |
	extent := self class atlasExtent.
	count := labels size * 4.
	vertices := SRMeshSourceRaw verticesClass new: count * 3.
	normals := SRMeshSourceRaw normalsClass new: count * 3.
	texcoords := SRMeshSourceRaw texcoordsClass new: count * 2.
	colors := SRMeshSourceRaw colorsClass new: count * 4.
	indices := SRMeshSourceRaw indicesClass new: labels size * 6.
	labels doWithIndex: [:label :n | | first corners rect uvs ink |
		first := n - 1 * 4.
		corners := {label at: 2. label at: 3. (label at: 3) + (label at: 4) - (label at: 2). label at: 4}.
		rect := label at: 6.
		uvs := {rect topLeft. rect topRight. rect bottomRight. rect bottomLeft}.
		ink := self inkFor: (label at: 7).
		corners doWithIndex: [:corner :k | | i |
			i := first + k - 1.
			vertices
				at: i * 3 + 1 put: corner x asFloat;
				at: i * 3 + 2 put: corner y asFloat;
				at: i * 3 + 3 put: corner z asFloat.
			normals
				at: i * 3 + 1 put: (label at: 5) x asFloat;
				at: i * 3 + 2 put: (label at: 5) y asFloat;
				at: i * 3 + 3 put: (label at: 5) z asFloat.
			texcoords
				at: i * 2 + 1 put: ((uvs at: k) x / extent x) asFloat;
				at: i * 2 + 2 put: ((uvs at: k) y / extent y) asFloat.
			colors
				at: i * 4 + 1 put: (ink red * 255) rounded;
				at: i * 4 + 2 put: (ink green * 255) rounded;
				at: i * 4 + 3 put: (ink blue * 255) rounded;
				at: i * 4 + 4 put: 255].
		#(0 1 2 0 2 3) doWithIndex: [:offset :k | indices at: n - 1 * 6 + k put: first + offset]].
	^ SRMeshSourceRaw new
		editDo: [:source | source vertices: vertices; normals: normals; texcoords: texcoords; colors: colors; indices: indices];
		yourself
]

{
	#category : #atlas,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels >> pack [
	"Rows of equal height, in order; a label that does not fit any more is left out."
	| extent x y packed |
	extent := self class atlasExtent.
	x := 0.
	y := 0.
	packed := OrderedCollection new.
	labels do: [:label | | pixels |
		pixels := self pixelExtentOf: label first.
		pixels x <= extent x ifTrue: [
			x + pixels x > extent x ifTrue: [
				x := 0.
				y := y + pixels y].
			y + pixels y <= extent y ifTrue: [
				packed add: (label copy at: 6 put: (x @ y extent: pixels); yourself).
				x := x + pixels x]]].
	labels := packed.
]

{
	#category : #measuring,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels >> pixelExtentOf: aString [
	^ ((font widthOfString: aString) + 8) @ (font height + 4)
]

{
	#category : #collecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:05'
}
SWAXRCodeLabels >> roofOf: aClassNode boxes: someBoxes from: aLowerCorner to: anUpperCorner to: aCollection [
	self
		add: aClassNode name
		on: (someBoxes detectMax: [:box | box corner y]) color
		centre: (aLowerCorner x + anUpperCorner x / 2) @ (anUpperCorner y + 0.5mm) @ (aLowerCorner z + anUpperCorner z / 2)
		right: 1 @ 0 @ 0
		up: 0 @ 0 @ -1
		normal: 0 @ 1 @ 0
		width: anUpperCorner x - aLowerCorner x
		height: anUpperCorner z - aLowerCorner z
		to: aCollection.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels >> setXRCode: anXRCode [
	xrCode := anXRCode.
	font := (TextStyle named: 'BitstreamVeraSans') fontOfSize: 18.
	labels := OrderedCollection new.
]

{
	#category : #measuring,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:39'
}
SWAXRCodeLabels >> textHeightFor: aString width: aWidth height: aHeight [
	"The tallest text that fits the face, or nil when it would be too small to read."
	| pixels height |
	pixels := self pixelExtentOf: aString.
	height := ((aHeight * 0.8) min: (aWidth * 0.95 * pixels y / pixels x)) min: self class maximumTextHeight.
	^ height >= self class minimumTextHeight ifTrue: [height]
]
