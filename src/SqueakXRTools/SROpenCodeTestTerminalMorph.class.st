"
A terminal input recorder.
"
Class {
	#name : #SROpenCodeTestTerminalMorph,
	#superclass : #Morph,
	#instVars : [
		'lastInput',
		'closed'
	],
	#category : #'SqueakXRTools-Tests-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 11:46'
}
SROpenCodeTestTerminalMorph >> isClosed [

	^ closed == true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:46'
}
SROpenCodeTestTerminalMorph >> lastInput [

	^ lastInput
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 11:46'
}
SROpenCodeTestTerminalMorph >> windowIsClosing [

	closed := true.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:46'
}
SROpenCodeTestTerminalMorph >> writeInput: aString [

	lastInput := aString.
]
