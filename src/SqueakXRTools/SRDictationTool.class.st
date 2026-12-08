"
Experiment: dictate into the keyboard focus. Aimed at empty space, hold the trigger to record and release to type; squeeze while holding cancels; a short tap deletes the last dictated word. Armed from world > tools > Dictation tool.
"
Class {
	#name : #SRDictationTool,
	#superclass : #SRTool,
	#category : #'SqueakXRTools-PushToTranscribe',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:42'
}
SRDictationTool class >> xrMenuDictationTool: aMenu target: anObject item: anItem [
	<xrMenu: #(world tools) label: 'Dictation tool' priority: 217>
	"Arms the hand that picked the row; picking again with a hand that holds it disarms."
	| hand |
	hand := anItem ifNotNil: [anItem hands detect: [:each | true] ifNone: [nil]].
	hand ifNil: [^ self].
	(hand tool isKindOf: self)
		ifTrue: [hand tool: nil]
		ifFalse: [hand tool: self new].
]

{
	#category : #preview,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationTool >> newPreviewObject [
	^ SRDictationToolPreview new
]

{
	#category : #preview,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 16:41'
}
SRDictationTool >> previewColor [
	^ Color orange
]
