"
Keeps a Code Map of the working set coloured by an SROpenCodeLocations feed: orange where the session changed a class or method, blue where it only read it. A dataset of the map's own, so the shared SWAMarkSets stay the user's.
"
Class {
	#name : #SROpenCodeLocationsMap,
	#superclass : #Object,
	#instVars : [
		'feed',
		'window',
		'signature',
		'dataset'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap class >> changedColor [
	^ Color orange
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap class >> openOn: aLocationsFeed [
	^ self new setFeed: aLocationsFeed
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap class >> readColor [
	^ Color r: 0.35 g: 0.6 b: 1.0
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocationsMap >> changesOf: someLocations [
	"The session's changes in the shape of a loaded range, without a snapshot: Changes only, Context and Full picture then work on the image. Reads are not changes."
	| kinds marks priorSources |
	kinds := Dictionary new.
	marks := SWAMarkSet new.
	priorSources := Dictionary new.
	someLocations do: [:each |
		each isChanged ifTrue: [
			kinds at: each key put: #modified.
			marks add: each key.
			(self methodOf: each) ifNotNil: [:method |
				(self priorSourceOf: method changedAt: each firstChangeTime)
					ifNil: [kinds at: each key put: #added]
					ifNotNil: [:source | priorSources at: each key put: source]]]].
	^ Dictionary new
		at: #kinds put: kinds;
		at: #marks put: marks;
		at: #priorSources put: priorSources;
		at: #snapshot put: nil;
		yourself
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap >> colorFor: aNode in: anAccessData [
	"Changed wins over read."
	| record |
	record := anAccessData recordFor: (aNode crossRefKey ifNil: [^ nil]).
	record ifNil: [^ nil].
	(record at: #writes) > 0 ifTrue: [^ self class changedColor].
	^ self class readColor
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 12:05'
}
SROpenCodeLocationsMap >> existsInImage: aLocation [
	| name class selector |
	name := (aLocation key copyUpTo: $>) withBlanksTrimmed.
	class := Smalltalk classNamed: (name copyReplaceAll: ' class' with: '').
	class ifNil: [^ false].
	(name endsWith: ' class') ifTrue: [class := class class].
	(aLocation key includesSubstring: '>>') ifFalse: [^ true].
	selector := Symbol lookup: (aLocation key copyAfterLast: $>).
	^ selector notNil and: [class includesSelector: selector]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap >> feed [
	^ feed
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocationsMap >> methodOf: aLocation [
	"Nil for classes, files, and methods no longer in the image."
	| name class selector |
	(aLocation key includesSubstring: '>>') ifFalse: [^ nil].
	name := (aLocation key copyUpTo: $>) withBlanksTrimmed.
	class := Smalltalk classNamed: (name copyReplaceAll: ' class' with: '').
	class ifNil: [^ nil].
	(name endsWith: ' class') ifTrue: [class := class class].
	selector := Symbol lookup: (aLocation key copyAfterLast: $>).
	selector ifNil: [^ nil].
	^ class compiledMethodAt: selector ifAbsent: [nil]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:52'
}
SROpenCodeLocationsMap >> packageGlobFor: somePackageNames [
	^ String streamContents: [:stream |
		somePackageNames asSortedCollection do: [:each | stream nextPutAll: each] separatedBy: [stream nextPutAll: ', ']]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:37'
}
SROpenCodeLocationsMap >> packageNamesFor: someLocations [
	| names |
	names := Set new.
	someLocations do: [:each | | className class package |
		className := (each key copyUpTo: $>) copyReplaceAll: ' class' with: ''.
		class := Smalltalk classNamed: className.
		package := class ifNotNil: [PackageOrganizer default packageOfClass: class].
		package ifNotNil: [names add: package packageName]].
	^ names
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:36'
}
SROpenCodeLocationsMap >> pane [
	^ window allMorphs detect: [:each | each isKindOf: SWAPane] ifNone: [nil]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 11:00'
}
SROpenCodeLocationsMap >> priorSourceOf: aMethod changedAt: milliseconds [
	"The newest version from before the session changed it, nil when there is none. Stamps are local time to the minute, read as UTC, so a version from the minute of the change counts as the session's. Line endings as in the map's nodes, or the diff matches no line."
	| class versions before |
	class := aMethod methodClass.
	versions := ChangeSet
		scanVersionsOf: aMethod
		class: class
		meta: class isMeta
		category: (class organization categoryOfElement: aMethod selector)
		selector: aMethod selector.
	before := milliseconds // 1000 + DateAndTime localOffset asSeconds // 60 * 60.
	versions do: [:each | each timeStamp asUnixTime < before ifTrue: [^ each string asString withSqueakLineEndings]].
	^ nil
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 12:04'
}
SROpenCodeLocationsMap >> refresh [
	"Rebuild only when the locations changed; recolouring flushes the whole map."
	| locations newSignature view access metric |
	locations := self smalltalkLocations.
	newSignature := self signatureOf: locations.
	newSignature = signature ifTrue: [^ self].
	self view ifNil: [^ self].
	signature := newSignature.
	self showPackagesOf: locations.
	view := self view.
	access := SWAOpenCodeAccessData new setName: 'OpenCode session'; yourself.
	locations do: [:each |
		access
			addKey: each key
			kind: each kind
			reads: (each isChanged ifTrue: [0] ifFalse: [each count])
			writes: (each isChanged ifTrue: [each count] ifFalse: [0])
			lastSeconds: each lastTime // 1000].
	dataset ifNotNil: [view forgetDataset: dataset].
	dataset := SWADataset openCodeAccessFrom: access named: 'OpenCode session'.
	metric := SWADatasetMetric new
		dataset: dataset;
		id: #openCodeReadChanged;
		label: 'Orange changed, blue read (OpenCode session)';
		axes: #(#color);
		rollup: #max;
		colorBlock: [:node | self colorFor: node in: access];
		yourself.
	dataset metrics addFirst: metric.
	view addDataset: dataset; selectDataset: dataset.
	view applyColorMetricSymbol: metric modeSymbol.
	self showChangesOf: locations in: view.
	window setLabel: self title.
]

{
	#category : #selecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:25'
}
SROpenCodeLocationsMap >> reveal: aKey [
	self pane runSearch: ''.
	self pane revealMarkKey: aKey.
	^ true
]

{
	#category : #selecting,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 16:25'
}
SROpenCodeLocationsMap >> select: aCodeReference [
	"Select it in the map as a click on its tile would. Answers false when the map does not show it."
	| view keys |
	view := self view ifNil: [^ false].
	aCodeReference kind == #selector ifTrue: [
		keys := view keyIndex keys select: [:each | each endsWith: '>>', aCodeReference selector].
		keys isEmpty ifTrue: [^ false].
		keys size = 1 ifTrue: [^ self reveal: keys anyOne].
		self pane runSearch: aCodeReference selector asString.
		^ true].
	(view keyIndex includesKey: aCodeReference crossRefKey) ifFalse: [^ false].
	^ self reveal: aCodeReference crossRefKey
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:52'
}
SROpenCodeLocationsMap >> setFeed: aLocationsFeed [
	"The session's own packages only; the stored Code Map working set is not used."
	feed := aLocationsFeed.
	window := SWAPane
		openOnPackageNamed: (self packageGlobFor: (self packageNamesFor: self smalltalkLocations))
		leafKind: nil.
	window setProperty: #openCodeLocationsMap toValue: self.
	feed addDependent: self.
	self refresh.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:52'
}
SROpenCodeLocationsMap >> showChangesOf: someLocations in: aView [
	| changes |
	changes := self changesOf: someLocations.
	aView gitRangeState: {self title. nil. nil. changes. changes at: #priorSources. self title}.
	aView showGitChanges: changes.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 12:05'
}
SROpenCodeLocationsMap >> showPackagesOf: someLocations [
	"Exactly the packages the session read or changed, rebuilt also when code it wrote is newer than the tree."
	| root names keys |
	root := self pane ifNotNil: [:pane | pane codeRoot].
	root ifNil: [^ self].
	names := self packageNamesFor: someLocations.
	root packageNames asSet = names ifTrue: [
		keys := Set new.
		root withAllChildrenDo: [:each | each crossRefKey ifNotNil: [:key | keys add: key]].
		(someLocations allSatisfy: [:each | (keys includes: each key) or: [(self existsInImage: each) not]])
			ifTrue: [^ self]].
	root removePackages: '*'.
	root addPackages: (self packageGlobFor: names).
	root name: 'OpenCode session'.
	self pane rebuildCodeMap.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap >> signatureOf: someLocations [
	^ String streamContents: [:stream |
		someLocations do: [:each | stream nextPutAll: each key; print: each isChanged; print: each count; space]]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:52'
}
SROpenCodeLocationsMap >> smalltalkLocations [
	^ (feed rows reject: [:each | each isString]) select: [:each | each kind ~~ #file]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 12:04'
}
SROpenCodeLocationsMap >> title [
	^ 'Code map: ', feed sessionTitleString, ' (orange changed, blue read)'
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 12:05'
}
SROpenCodeLocationsMap >> update: anAspect [
	"A closed map unsubscribes itself, so the feed stops feeding it. Switching the pane to another drawing (class diagram, linear) needs the session data applied to that view too."
	window world ifNil: [^ feed removeDependent: self].
	anAspect == #labels ifFalse: [^ self].
	(window valueOfProperty: #openCodeLocationsView) == self view ifFalse: [signature := nil].
	self refresh.
	window setProperty: #openCodeLocationsView toValue: self view.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:36'
}
SROpenCodeLocationsMap >> view [
	^ self pane ifNotNil: [:pane | pane view]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/3/2026 11:35'
}
SROpenCodeLocationsMap >> window [
	^ window
]
