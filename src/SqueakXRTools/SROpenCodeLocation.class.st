"
A file, class or method that an OpenCode session read or changed, as recorded in its tool calls.
"
Class {
	#name : #SROpenCodeLocation,
	#superclass : #Object,
	#instVars : [
		'key',
		'kind',
		'isChanged',
		'count',
		'lastTime',
		'namespace',
		'firstChangeTime'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation class >> key: aString kind: aSymbol namespace: aNamespace [
	^ self new setKey: aString kind: aSymbol namespace: aNamespace
]

{
	#category : #browsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> browse [
	"A selector without a class lists its implementors, like a click in the terminal."
	kind == #file ifTrue: [^ self openFile].
	(SWATermCodeReference resolve: key inCode: true)
		ifNil: [Transcript showln: 'OpenCode location not in this image: ', key]
		ifNotNil: [:reference | reference browse].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> count [
	^ count
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocation >> firstChangeTime [
	"Milliseconds since 1970, nil when the session only read it."
	^ firstChangeTime
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> isChanged [
	^ isChanged
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> key [
	^ key
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> kind [
	^ kind
]

{
	#category : #printing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> label [
	| name |
	name := kind == #file
		ifTrue: [(key copyAfterLast: $\) ifEmpty: [key copyAfterLast: $/]]
		ifFalse: [key].
	name ifEmpty: [name := key].
	^ String streamContents: [:stream |
		stream nextPutAll: name.
		count > 1 ifTrue: [stream nextPutAll: ' (', count printString, ')'].
		(namespace isNil or: [namespace = 'winsqueak']) ifFalse: [stream nextPutAll: ' [', namespace, ']']]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> lastTime [
	^ lastTime
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocation >> noteChanged: aBoolean at: aTime [
	isChanged := isChanged or: [aBoolean].
	aBoolean ifTrue: [firstChangeTime := firstChangeTime ifNil: [aTime] ifNotNil: [:time | time min: aTime]].
	count := count + 1.
	lastTime := lastTime max: aTime.
]

{
	#category : #browsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> openFile [
	| contents |
	contents := [FileStream readOnlyFileNamed: key do: [:file | file next: 300000]]
		on: Error do: [:error | ^ Transcript showln: 'OpenCode location unreadable: ', key, ' ', error messageText].
	(Workspace new contents: contents) openLabel: key.
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:26'
}
SROpenCodeLocation >> setKey: aString kind: aSymbol namespace: aNamespace [
	key := aString.
	kind := aSymbol.
	namespace := aNamespace.
	isChanged := false.
	count := 0.
	lastTime := 0.
]
