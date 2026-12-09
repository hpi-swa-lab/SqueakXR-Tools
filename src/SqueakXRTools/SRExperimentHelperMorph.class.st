"
Title, wall clock, elapsed time and state of an SRExperimentRun.
"
Class {
	#name : #SRExperimentHelperMorph,
	#superclass : #Morph,
	#instVars : [
		'run',
		'title',
		'clock',
		'elapsed',
		'status',
		'shownVersion',
		'messageLine'
	],
	#category : #'SqueakXRTools-Experiment',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #formatting,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperMorph class >> clockString: aDateAndTime [
	^ String streamContents: [:stream |
		aDateAndTime printHMSOn: stream.
		stream
			nextPut: $.;
			nextPutAll: ((aDateAndTime nanoSecond // 1000000) printPaddedWith: $0 to: 3)]
]

{
	#category : #formatting,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperMorph class >> elapsedString: milliseconds [
	| seconds |
	seconds := milliseconds // 1000.
	^ ((seconds // 60) printPaddedWith: $0 to: 2), ':', ((seconds \\ 60) printPaddedWith: $0 to: 2)
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperMorph class >> on: aRun [
	^ self new setRun: aRun
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperMorph >> refresh [
	"The clock changes every frame, so the panel repaints every frame while it is open."
	| text |
	clock contents: (self class clockString: DateAndTime now).
	text := self class elapsedString: run elapsedMs.
	elapsed contents = text ifFalse: [elapsed contents: text].
	shownVersion = run version ifFalse: [
		shownVersion := run version.
		title contents: run name, '  ', run condition.
		status contents: self statusText.
		messageLine contents: (run message truncateWithElipsisTo: 70)].
]

{
	#category : #'initialize-release',
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentHelperMorph >> setRun: aRun [
	run := aRun.
	self
		color: (Color r: 0.11 g: 0.12 b: 0.15);
		extent: 560 @ 280.
	title := StringMorph contents: '' font: (TextStyle default fontOfPointSize: 18).
	clock := StringMorph contents: '' font: (TextStyle default fontOfPointSize: 48).
	elapsed := StringMorph contents: '' font: (TextStyle default fontOfPointSize: 36).
	status := StringMorph contents: '' font: (TextStyle default fontOfPointSize: 18).
	messageLine := StringMorph contents: '' font: (TextStyle default fontOfPointSize: 14).
	{title. clock. elapsed. status. messageLine} do: [:each |
		each color: Color white.
		self addMorph: each].
	messageLine color: (Color gray: 0.7).
	title position: self position + (16 @ 12).
	clock position: self position + (16 @ 48).
	elapsed position: self position + (16 @ 130).
	status position: self position + (16 @ 200).
	messageLine position: self position + (16 @ 240).
	self refresh.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:04'
}
SRExperimentHelperMorph >> statusText [
	run state == #ready ifTrue: [^ 'Ready'].
	run isRunning ifTrue: [^ 'Running, part ', run phase printString].
	^ 'Stopped: ', run outcome
]
