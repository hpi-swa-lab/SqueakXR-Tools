"
A handle on a front corner of a SWAXRCode. Dragging it scales the XR code about its back edge, which SWAPaneXRContainer keeps at the pane; nothing is rebuilt.
"
Class {
	#name : #SWAXRCodeResizer,
	#superclass : #SRResizer,
	#instVars : [
		'grabOffset'
	],
	#category : #'SqueakXRTools-SWA',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #dragging,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> cornerPosition [
	^ panel globalTransform localPointToGlobal: (self localPositionForSign: self cornerSign)
]

{
	#category : #dragging,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> dragTo: aMatrix4x4 [
	"The offset between the hand and the corner is taken at the first move, so the corner follows the hand without a jump."
	dragging ifFalse: [^ super dragTo: aMatrix4x4].
	grabOffset ifNil: [grabOffset := aMatrix4x4 translation - self cornerPosition].
	panel resizeToReach: aMatrix4x4 translation - grabOffset.
	panel snapResizers.
]

{
	#category : #dragging,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> finishResize [
	self snapToCorner.
]

{
	#category : #geometry,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> handleOffset [
	"Outside the floor, so the handle never covers a building."
	| sign half |
	sign := self cornerSign.
	half := self class handleSize / 2.
	^ (sign x * half) @ 0 @ (sign y negated * half)
]

{
	#category : #geometry,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> localPositionForSign: aPoint [
	^ (aPoint x * panel width / 2) @ 0 @ (aPoint y negated * panel depth / 2)
]

{
	#category : #dragging,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> onGrabStarted: aHand [
	dragging := true.
	grabOffset := nil.
]

{
	#category : #dragging,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> onGrabStopped: aHand [
	grabOffset := nil.
	super onGrabStopped: aHand.
]

{
	#category : #geometry,
	#'squeak_changestamp' : 'jl-MCPServer 12/11/2026 15:00'
}
SWAXRCodeResizer >> snapToCorner [
	"Divided by the XR code's size, so the handle keeps its size in the world."
	panel ifNil: [^ self].
	self
		scale: self class handleSize asVector3 / panel sizeFactor;
		position: (self localPositionForSign: self cornerSign) + (self handleOffset / panel sizeFactor).
]
