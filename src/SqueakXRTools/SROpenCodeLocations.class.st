"
The files, classes and methods the session shown in one OpenCode terminal has read or changed, as a clickable list. Only what the tool calls name: Smalltalk run through evaluate is recognised for compile: and subclass:, nothing else.
"
Class {
	#name : #SROpenCodeLocations,
	#superclass : #Model,
	#instVars : [
		'terminalId',
		'sessionId',
		'sessionTitle',
		'messages',
		'rows',
		'fetching',
		'sinceFetch',
		'status'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> addCall: aToolName input: anInput at: aTime to: locations [
	"aToolName is 'winsqueak.get_source_code' inside Code Mode, 'winsqueak_get_source_code' as a direct tool."
	| operation namespace class input |
	(anInput isDictionary) ifFalse: [^ self].
	input := anInput.
	operation := #('get_source_code' 'list_methods' 'write_method_code' 'write_class_code' 'evaluate')
		detect: [:each | (aToolName endsWith: each) and: [aToolName size > each size]]
		ifNone: [^ self].
	namespace := aToolName copyFrom: 1 to: aToolName size - operation size - 1.
	class := input at: 'class' ifAbsent: [input at: 'name' ifAbsent: [nil]].
	operation = 'evaluate' ifTrue: [
		^ (input at: 'expression' ifAbsent: [nil]) ifNotNil: [:expression |
			self addEvaluate: expression namespace: namespace at: aTime to: locations]].
	class isString ifFalse: [^ self].
	operation = 'get_source_code' ifTrue: [
		^ self noteMethod: (input at: 'method' ifAbsent: [nil]) in: class changed: false namespace: namespace at: aTime to: locations].
	operation = 'list_methods' ifTrue: [
		^ self note: class kind: #class changed: false namespace: namespace at: aTime to: locations].
	operation = 'write_class_code' ifTrue: [
		^ self note: class kind: #class changed: true namespace: namespace at: aTime to: locations].
	self
		noteMethod: (input at: 'method' ifAbsent: [
			(input at: 'source' ifAbsent: [nil]) ifNotNil: [:source | self selectorOf: source]])
		in: class
		changed: (input at: 'action' ifAbsent: ['']) ~= 'read'
		namespace: namespace
		at: aTime
		to: locations.
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:28'
}
SROpenCodeLocations class >> addEvaluate: anExpression namespace: aNamespace at: aTime to: locations [
	"Only the doits that define code: Foo compile: '...' and subclass: #Foo. A subclass: named in a string, not defined, has no class here."
	| index |
	anExpression isString ifFalse: [^ self].
	index := 1.
	[(index := anExpression findString: ' compile: ''' startingAt: index) > 0] whileTrue: [ | receiver source |
		receiver := self receiverBefore: index in: anExpression.
		source := self stringLiteralIn: anExpression at: index + 10.
		(receiver notNil and: [source notNil]) ifTrue: [
			self noteMethod: (self selectorOf: source) in: receiver changed: true namespace: aNamespace at: aTime to: locations].
		index := index + 10].
	index := 1.
	[(index := anExpression findString: 'subclass: #' startingAt: index) > 0] whileTrue: [ | stream name |
		stream := ReadStream on: anExpression from: index + 11 to: anExpression size.
		name := String streamContents: [:s | [stream atEnd not and: [stream peek isAlphaNumeric]] whileTrue: [s nextPut: stream next]].
		(name notEmpty and: [Smalltalk hasClassNamed: name])
			ifTrue: [self note: name kind: #class changed: true namespace: aNamespace at: aTime to: locations].
		index := index + 11].
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocations class >> addTool: aPart at: aTime to: locations [
	"Code Mode keeps the MCP calls an execute made in state.metadata.toolCalls. A tool part knows when it ran; the message only when it started."
	| name state input time |
	name := aPart at: 'name' ifAbsent: [''].
	state := aPart at: 'state' ifAbsent: [Dictionary new].
	input := state at: 'input' ifAbsent: [Dictionary new].
	input isDictionary ifFalse: [input := Dictionary new].
	time := ((aPart at: 'time' ifAbsent: [nil]) ifNotNil: [:times | times isDictionary ifTrue: [times at: 'ran' ifAbsent: [nil]]]) ifNil: [aTime].
	((state at: 'metadata' ifAbsent: [nil]) ifNotNil: [:metadata | metadata isDictionary ifTrue: [metadata at: 'toolCalls' ifAbsent: [nil]]])
		ifNotNil: [:calls | calls do: [:call | call isDictionary ifTrue: [
			self addCall: (call at: 'tool' ifAbsent: ['']) input: (call at: 'input' ifAbsent: [nil]) at: time to: locations]]].
	(#('read' 'edit' 'write') includes: name) ifTrue: [
		(input at: 'path' ifAbsent: [input at: 'filePath' ifAbsent: [nil]]) ifNotNil: [:path |
			self note: path kind: #file changed: name ~= 'read' namespace: nil at: time to: locations]].
	self addCall: name input: input at: time to: locations.
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> locationsIn: someMessages [
	"someMessages are /api/session/<id>/message entries. Answers SROpenCodeLocations keyed by #key."
	| locations |
	locations := Dictionary new.
	someMessages do: [:message | | time |
		time := ((message at: 'time' ifAbsent: [nil]) ifNil: [0] ifNotNil: [:t | t at: 'created' ifAbsent: [0]]).
		(message at: 'content' ifAbsent: [#()]) do: [:part |
			(part isDictionary and: [(part at: 'type' ifAbsent: [nil]) = 'tool'])
				ifTrue: [self addTool: part at: time to: locations]]].
	^ locations
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> note: aKey kind: aSymbol changed: aBoolean namespace: aNamespace at: aTime to: locations [
	(aKey isString and: [aKey notEmpty]) ifFalse: [^ self].
	(locations at: aKey ifAbsentPut: [SROpenCodeLocation key: aKey kind: aSymbol namespace: aNamespace])
		noteChanged: aBoolean at: aTime.
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> noteMethod: aSelectorOrNil in: aClassName changed: aBoolean namespace: aNamespace at: aTime to: locations [
	(aSelectorOrNil isString and: [aSelectorOrNil notEmpty])
		ifFalse: [^ self note: aClassName kind: #class changed: aBoolean namespace: aNamespace at: aTime to: locations].
	self note: aClassName, '>>', aSelectorOrNil kind: #method changed: aBoolean namespace: aNamespace at: aTime to: locations.
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocations class >> receiverBefore: anIndex in: aString [
	"'Foo' or 'Foo class' directly in front of the keyword when such a class exists, else nil."
	| start tokens receiver |
	start := anIndex.
	[start > 1 and: [(aString at: start - 1) isAlphaNumeric or: [(aString at: start - 1) = $ ]]] whileTrue: [start := start - 1].
	tokens := (aString copyFrom: start to: anIndex - 1) findTokens: ' '.
	tokens isEmpty ifTrue: [^ nil].
	receiver := (tokens size >= 2 and: [tokens last = 'class'])
		ifTrue: [(tokens at: tokens size - 1), ' class']
		ifFalse: [tokens last].
	^ (Smalltalk hasClassNamed: (receiver copyUpTo: $ )) ifTrue: [receiver]
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> selectorOf: aMethodSource [
	^ [(Parser new parseSelector: aMethodSource) ifNotNil: [:selector | selector asString]]
		on: Error do: [:error | nil]
]

{
	#category : #parsing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> stringLiteralIn: aString at: anIndex [
	"anIndex is at the opening quote; doubled quotes inside are unescaped."
	| stream i |
	(anIndex <= aString size and: [(aString at: anIndex) = $']) ifFalse: [^ nil].
	stream := WriteStream on: String new.
	i := anIndex + 1.
	[i <= aString size] whileTrue: [
		(aString at: i) = $'
			ifTrue: [
				(i < aString size and: [(aString at: i + 1) = $']) ifFalse: [^ stream contents].
				stream nextPut: $'.
				i := i + 2]
			ifFalse: [
				stream nextPut: (aString at: i).
				i := i + 1]].
	^ nil
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations class >> terminalId: aString [
	^ self new setTerminalId: aString
]

{
	#category : #toolbuilder,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> buildWith: aBuilder [
	| window list |
	window := aBuilder pluggableWindowSpec new
		model: self;
		label: #windowTitle;
		children: OrderedCollection new;
		yourself.
	list := aBuilder pluggableListSpec new
		model: self;
		list: #labels;
		getIndex: #selectionIndex;
		setIndex: #selectionIndex:;
		frame: (0 @ 0 corner: 1 @ 1);
		yourself.
	window children add: list.
	^ aBuilder build: window
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> fetch [
	| service id recent |
	service := OpenCodeService current.
	id := (OpenCodeService terminalState: terminalId) ifNotNil: [:state | state at: 'sessionID' ifAbsent: [nil]].
	id ifNil: [^ self showRows: #() status: 'no session in this terminal'].
	id = sessionId ifFalse: [
		messages := Dictionary new.
		sessionTitle := [(service session: id) at: 'title'] on: Error do: [:error | id].
		(service allMessagesOf: id) do: [:each | messages at: (each at: 'id') put: each].
		sessionId := id]
	ifTrue: [
		recent := service messagesOf: id newest: 20.
		recent do: [:each | messages at: (each at: 'id') put: each]].
	self showRows: (self rowsFor: (self class locationsIn: messages values)) status: nil.
]

{
	#category : #list,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> labels [
	^ rows collect: [:each | each isString ifTrue: [each] ifFalse: ['   ', each label]]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> refreshSeconds [
	^ 3
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> rows [
	^ rows
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> rowsFor: someLocations [
	"Headings are strings, everything else is clickable."
	| changed read |
	changed := (someLocations select: [:each | each isChanged]) asSortedCollection: [:a :b | a lastTime >= b lastTime].
	read := (someLocations reject: [:each | each isChanged]) asSortedCollection: [:a :b | a lastTime >= b lastTime].
	^ Array streamContents: [:stream |
		changed ifNotEmpty: [stream nextPut: 'Changed (', changed size printString, ')'. stream nextPutAll: changed].
		read ifNotEmpty: [stream nextPut: 'Read (', read size printString, ')'. stream nextPutAll: read]]
]

{
	#category : #list,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> selectionIndex [
	^ 0
]

{
	#category : #list,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> selectionIndex: anIndex [
	"The list keeps no selection, so the same row can be clicked again."
	(anIndex between: 1 and: rows size) ifTrue: [
		(rows at: anIndex) isString ifFalse: [(rows at: anIndex) browse]].
	self changed: #selectionIndex.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> sessionId [
	^ sessionId
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocations >> sessionTitleString [
	^ sessionTitle ifNil: ['']
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> setTerminalId: aString [
	terminalId := aString.
	rows := #().
	fetching := false.
	sinceFetch := 1000.
	status := 'asking OpenCode ...'.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> showRows: anArray status: aStringOrNil [
	Project current addDeferredUIMessage: [
		rows := anArray.
		status := aStringOrNil.
		self changed: #labels; changed: #windowTitle].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> stepBy: aDuration [
	"Called every frame by SROpenCode. HTTP and JSON stay off the render loop and below the MCP evaluations."
	sinceFetch := sinceFetch + aDuration.
	(fetching or: [sinceFetch < self refreshSeconds]) ifTrue: [^ self].
	sinceFetch := 0.
	fetching := true.
	[[self fetch] on: Error do: [:error | status := error messageText. Project current addDeferredUIMessage: [self changed: #windowTitle]].
	fetching := false]
		forkAt: Processor systemBackgroundPriority
		named: 'OpenCode locations'.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> terminalId [
	^ terminalId
]

{
	#category : #toolbuilder,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:27'
}
SROpenCodeLocations >> windowTitle [
	^ status ifNil: ['Code locations: ', (sessionTitle ifNil: [''])]
]
