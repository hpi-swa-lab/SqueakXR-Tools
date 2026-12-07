Class {
	#name : #SROpenCodeLocationsTest,
	#superclass : #TestCase,
	#category : #'SqueakXRTools-Tests-OpenCode'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> call: aTool input: someAssociations [
	^ Dictionary new
		at: 'tool' put: aTool;
		at: 'input' put: (Dictionary newFrom: someAssociations);
		yourself
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> locationsFor: someCalls [
	| locations |
	locations := SROpenCodeLocations locationsIn: {self messageWithTool: 'execute' input: Dictionary new calls: someCalls}.
	^ Dictionary newFrom: (locations values collect: [:each | each key -> each isChanged])
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> messageWithTool: aName input: anInput calls: someCalls [
	^ Dictionary new
		at: 'time' put: (Dictionary new at: 'created' put: 1; yourself);
		at: 'content' put: {Dictionary new
			at: 'type' put: 'tool';
			at: 'name' put: aName;
			at: 'state' put: (Dictionary new
				at: 'input' put: anInput;
				at: 'metadata' put: (Dictionary new at: 'toolCalls' put: someCalls; yourself);
				yourself);
			yourself};
		yourself
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 11:00'
}
SROpenCodeLocationsTest >> testChangesDiffAgainstTheVersionBeforeTheSession [
	"The prior source has the line endings of the map's nodes, or the diff matches no line."
	| map new changed changes now |
	map := SROpenCodeLocationsMap new.
	now := DateAndTime now asUnixTime * 1000.
	new := (SROpenCodeLocation key: 'SROpenCodeLocationsMap>>changesOf:' kind: #method namespace: 'winsqueak')
		noteChanged: true at: 0;
		yourself.
	changed := (SROpenCodeLocation key: 'SROpenCodeLocation>>noteChanged:at:' kind: #method namespace: 'winsqueak')
		noteChanged: true at: now + 120000;
		yourself.
	changes := map changesOf: {new. changed}.
	self assert: #added equals: ((changes at: #kinds) at: new key).
	self deny: ((changes at: #priorSources) includesKey: new key).
	self assert: #modified equals: ((changes at: #kinds) at: changed key).
	self
		assert: (SWAMethodInfoCache sourceOf: SROpenCodeLocation >> #noteChanged:at:) asString
		equals: ((changes at: #priorSources) at: changed key).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> testCodeModeReadsAreReads [
	self
		assert: (Dictionary newFrom: {'SRGun class>>bulletSpeed' -> false. 'SRGun' -> false})
		equals: (self locationsFor: {
			self call: 'winsqueak.get_source_code' input: {'class' -> 'SRGun class'. 'method' -> 'bulletSpeed'}.
			self call: 'winsqueak.list_methods' input: {'class' -> 'SRGun'}})
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> testEvaluateCompileIsAChange [
	self
		assert: (Dictionary newFrom: {'SWATermMorph>>cellExtent' -> true. 'SROpenCode class>>open' -> true})
		equals: (self locationsFor: {
			self call: 'winsqueak.evaluate' input: {'expression' -> 'SWATermMorph compile: ''cellExtent ^ 1'' classified: ''x''. SROpenCode class compile: ''open ^ nil'''}})
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> testFileToolsAndDeduplication [
	| locations |
	locations := SROpenCodeLocations locationsIn: {
		self messageWithTool: 'read' input: (Dictionary newFrom: {'path' -> 'C:\a\tui.ts'}) calls: #().
		self messageWithTool: 'edit' input: (Dictionary newFrom: {'path' -> 'C:\a\tui.ts'}) calls: #()}.
	self assert: 1 equals: locations size.
	self assert: (locations at: 'C:\a\tui.ts') isChanged.
	self assert: 2 equals: (locations at: 'C:\a\tui.ts') count.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/7/2026 11:36'
}
SROpenCodeLocationsTest >> testMapHoldsItsPaneOutsideAnyWindow [
	"So the pane can go onto an XR container of its own."
	| map |
	map := SRMorphPanel withoutAddingToWorldDo: [SROpenCodeLocationsMap openOn: (SROpenCodeLocations terminalId: 'test')].
	[self assert: (map pane isKindOf: SWAPane).
	self assert: map pane owner isNil.
	self assert: map == (map pane valueOfProperty: #openCodeLocationsMap)]
		ensure: [
			map feed removeDependent: map.
			map pane delete]
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:52'
}
SROpenCodeLocationsTest >> testMapPackagesAreThoseOfTheLocations [
	| map locations |
	map := SROpenCodeLocationsMap new.
	locations := {
		SROpenCodeLocation key: 'SWATermCodeReference>>browse' kind: #method namespace: 'winsqueak'.
		SROpenCodeLocation key: 'SROpenCode class>>open' kind: #method namespace: 'winsqueak'.
		SROpenCodeLocation key: 'SWAPane' kind: #class namespace: 'winsqueak'.
		SROpenCodeLocation key: 'NoSuchClassHere>>foo' kind: #method namespace: 'winsqueak'}.
	self
		assert: (Set withAll: #('SqueakTerminal' 'SqueakXRTools' 'SWA-Base'))
		equals: (map packageNamesFor: locations).
	self assert: 'SWA-Base, SqueakTerminal' equals: (map packageGlobFor: #('SqueakTerminal' 'SWA-Base')).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocationsTest >> testToolPartTimeIsWhenItRan [
	| message locations |
	message := self messageWithTool: 'execute' input: Dictionary new calls: {self call: 'winsqueak.write_method_code' input: {'class' -> 'SWATermMorph'. 'method' -> 'cellExtent'}}.
	(message at: 'content') first at: 'time' put: (Dictionary new at: 'ran' put: 5000; yourself).
	locations := SROpenCodeLocations locationsIn: {message}.
	self assert: 5000 equals: (locations at: 'SWATermMorph>>cellExtent') firstChangeTime.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> testUnknownClassesInEvaluateAreIgnored [
	self
		assert: Dictionary new
		equals: (self locationsFor: {
			self call: 'winsqueak.evaluate' input: {'expression' -> 'Foo compile: ''bar''. Object subclass: #NoSuchClassHere'}})
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:29'
}
SROpenCodeLocationsTest >> testWriteMethodCodeTakesSelectorFromSource [
	self
		assert: (Dictionary newFrom: {'SRGun>>fire:with:' -> true})
		equals: (self locationsFor: {
			self call: 'winsqueak.write_method_code' input: {'class' -> 'SRGun'. 'action' -> 'add'. 'source' -> 'fire: aBoolean with: x ^ 1'}})
]
