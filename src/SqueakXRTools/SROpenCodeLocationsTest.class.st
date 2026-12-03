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
