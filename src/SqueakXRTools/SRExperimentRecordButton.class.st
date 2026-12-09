"
Experiment-only: red while the run records. SRMenuItem takes its colours from the class, so one button cannot differ without its own renderOn:.
"
Class {
	#name : #SRExperimentRecordButton,
	#superclass : #SRButtonBarButton,
	#instVars : [
		'recording'
	],
	#category : #'SqueakXRTools-Experiment',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #layout,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRecordButton >> naturalWidth [
	"Fixed, so the other buttons stay put while the label changes."
	^ 12cm
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRecordButton >> recording: aBoolean [
	recording := aBoolean.
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRecordButton >> renderOn: aSRRenderer [
	| highlighted fill transform |
	highlighted := self hovered.
	textField color: (highlighted
		ifTrue: [self class textColorHighlight]
		ifFalse: [self class textColorNormal]).
	fill := recording == true
		ifTrue: [highlighted ifTrue: [Color r: 0.95 g: 0.3 b: 0.3] ifFalse: [Color r: 0.8 g: 0.1 b: 0.1]]
		ifFalse: [highlighted ifTrue: [self class fillColorHighlight] ifFalse: [self class fillColorNormal]].
	transform := self globalTransform * (Matrix4x4 withScale: size).
	aSRRenderer
		renderPlainCubeTransformed: transform withColor: fill;
		renderWireCubeTransformed: transform withColor: (highlighted
			ifTrue: [self class wireColorHighlight]
			ifFalse: [self class wireColorNormal]).
]
