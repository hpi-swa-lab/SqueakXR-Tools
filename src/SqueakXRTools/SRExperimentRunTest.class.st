Class {
	#name : #SRExperimentRunTest,
	#superclass : #TestCase,
	#instVars : [
		'run',
		'logged'
	],
	#category : #'SqueakXRTools-Tests'
}

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> setUp [
	logged := OrderedCollection new.
	SRJsonLinesLog experiment sink: [:record | logged add: record].
	run := SRExperimentRun new name: 'trial1'; condition: 'D'; yourself.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> tearDown [
	SRJsonLinesLog experiment sink: nil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> testARunLogsStartPhaseAndStop [
	run start; nextPhase; finish.
	self assert: #('start' 'phase' 'stop') equals: (logged collect: [:each | each at: 'kind']) asArray.
	self assert: #(1 2 2) equals: (logged collect: [:each | each at: 'phase']) asArray.
	self assert: 'finished' equals: (logged last at: 'outcome').
	self assert: (logged allSatisfy: [:each |
		(each at: 'run') = 'trial1' and: [(each at: 'condition') = 'D' and: [(each at: 'unixMs') isInteger]]]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> testClockShowsMilliseconds [
	self
		assert: '09:05:03.042'
		equals: (SRExperimentHelperMorph clockString: (DateAndTime year: 2026 month: 12 day: 9 hour: 9 minute: 5 second: 3 nanoSecond: 42000000 offset: 1 hours)).
	self assert: '12:34' equals: (SRExperimentHelperMorph elapsedString: 754999).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> testElapsedStopsWithTheRun [
	run start; finish.
	self assert: run elapsedMs equals: run elapsedMs.
	self assert: (logged last at: 'elapsedMs') equals: run elapsedMs.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> testOnlyARunningRunChanges [
	run nextPhase; finish.
	self assert: logged isEmpty.
	self assert: #ready equals: run state.
	run start; timeUp; finish.
	self assert: 'time-limit' equals: run outcome.
	self assert: 2 equals: logged size.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:05'
}
SRExperimentRunTest >> testTheHelperIsInTheToolsMenu [
	self assert: ((SRMenuRegistry current registry) anySatisfy: [:each |
		each label = 'Experiment Helper' and: [each path = #(world tools)]]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRunTest >> testTheMessageShowsOnThePanel [
	| morph |
	morph := SRExperimentHelperMorph on: run.
	run message: 'recording; run directory X'.
	morph refresh.
	self assert: (morph submorphs anySatisfy: [:each | each contents = 'recording; run directory X']).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/9/2026 14:16'
}
SRExperimentRunTest >> testTheScriptGetsQuotedArgumentsAndItsOutputFile [
	| command |
	command := SRExperimentRecorder commandFor: #('start' '-Name' 'trial 3 "D"').
	self assert: (command includesSubstring: SRExperimentRecorder script).
	self assert: (command includesSubstring: '"start" "-Name" "trial 3 D"').
	self assert: (command endsWith: '> "', SRExperimentRecorder outputFile, '" 2>&1').
]
