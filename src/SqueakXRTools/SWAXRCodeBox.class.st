"
One box of a SWAXRCode: a plate, or one storey of a building. Origin is the lower corner, in metres in the SWAXRCode's frame.
"
Class {
	#name : #SWAXRCodeBox,
	#superclass : #Object,
	#instVars : [
		'node',
		'origin',
		'extent',
		'color'
	],
	#category : #'SqueakXRTools-SWA',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox class >> node: aNode origin: aVector3 extent: anotherVector3 color: aColor [
	^ self new setNode: aNode origin: aVector3 extent: anotherVector3 color: aColor
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> color [
	^ color
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> corner [
	^ origin + extent
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> extent [
	^ extent
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> node [
	^ node
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> origin [
	^ origin
]

{
	#category : #printing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> printOn: aStream [
	aStream nextPutAll: 'box '; print: node; nextPutAll: ' at '; print: origin; nextPutAll: ' extent '; print: extent.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 13:07'
}
SWAXRCodeBox >> setNode: aNode origin: aVector3 extent: anotherVector3 color: aColor [
	node := aNode.
	origin := aVector3.
	extent := anotherVector3.
	color := aColor.
]
