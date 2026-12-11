"
Rays hit the storeys and plates of a SWAXRCode; bodies walk through it.
"
Class {
	#name : #SWAXRCodeCollision,
	#superclass : #SRCollisionGeometry,
	#category : #'SqueakXRTools-SWA',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #drawing,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:27'
}
SWAXRCodeCollision >> drawGizmoOn: aGizmoPainter colored: aColor [
	"A highlight of all of it would cover the floor."
]

{
	#category : #collision,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCodeCollision >> intersectsBoxCenter: aCentre halfExtents: aHalfExtents [
	^ false
]

{
	#category : #collision,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 14:20'
}
SWAXRCodeCollision >> rayIntersection: aRay [
	^ object hitFor: aRay
]
