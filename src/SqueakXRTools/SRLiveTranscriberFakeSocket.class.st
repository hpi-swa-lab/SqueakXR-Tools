Class {
	#name : #SRLiveTranscriberFakeSocket,
	#superclass : #Object,
	#instVars : [
		'sent',
		'closed'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #websocket,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberFakeSocket >> close [
	closed := true.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberFakeSocket >> closed [
	^ closed
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberFakeSocket >> initialize [
	super initialize.
	sent := OrderedCollection new.
	closed := false.
]

{
	#category : #websocket,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberFakeSocket >> send: aString [
	sent add: (STONJSON fromString: aString).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 17:46'
}
SRLiveTranscriberFakeSocket >> sentTypes [
	^ (sent collect: [:each | each at: 'type']) asArray
]
