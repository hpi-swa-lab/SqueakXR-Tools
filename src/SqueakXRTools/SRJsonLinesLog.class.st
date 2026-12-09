"
One JSON object per line, appended with 'time' (ISO, local) and 'unixMs' (host clock), so lines join the OBS recording and the OpenCode chat by time. One instance per file, see class>>named:.
"
Class {
	#name : #SRJsonLinesLog,
	#superclass : #Object,
	#instVars : [
		'file',
		'lock',
		'sink'
	],
	#classVars : [
		'Logs'
	],
	#category : #'SqueakXRTools-ApiUsage',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog class >> directory [
	"Next to api-usage.jsonl."
	^ (OSProcess thisOSProcess environmentAt: 'USERPROFILE'), '\.local\share\squeakxr\'
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog class >> experiment [
	^ self named: 'experiment'
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog class >> named: aString [
	^ (Logs ifNil: [Logs := Dictionary new])
		at: aString
		ifAbsentPut: [self new setFile: self directory, aString, '.jsonl']
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog class >> voiceEvents [
	^ self named: 'voice-events'
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog >> append: aDictionary [
	| now line |
	now := DateAndTime now.
	aDictionary
		at: 'time' put: now printString;
		at: 'unixMs' put: (now - DateAndTime unixEpoch) asMilliSeconds.
	sink ifNotNil: [:block | ^ block value: aDictionary].
	line := STONJSON toString: aDictionary.
	[lock critical: [
		FileDirectory default assureExistenceOfPath: (FileDirectory dirPathFor: file).
		FileStream fileNamed: file do: [:stream |
			stream setToEnd.
			stream nextPutAll: line; nextPut: Character lf]]]
		on: Error do: [:error | Transcript showln: 'Log ', file, ': ', error messageText].
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog >> append: aDictionary source: aSource kind: aKind [
	aDictionary at: 'source' put: aSource; at: 'kind' put: aKind.
	self append: aDictionary.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog >> file [
	^ file
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog >> setFile: aPath [
	file := aPath.
	lock := Mutex new.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:02'
}
SRJsonLinesLog >> sink: aBlockOrNil [
	"Tests divert records here instead of the file."
	sink := aBlockOrNil.
]
