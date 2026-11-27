Class {
	#name : #SROpenCodeSessionListTest,
	#superclass : #TestCase,
	#instVars : [
		'list'
	],
	#category : #'SqueakXRTools-Tests-OpenCode'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:44'
}
SROpenCodeSessionListTest >> session: anId status: aStatus title: aTitle [
	^ Dictionary new
		at: 'id' put: anId;
		at: 'status' put: aStatus;
		at: 'title' put: aTitle;
		at: 'directory' put: '';
		yourself
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:44'
}
SROpenCodeSessionListTest >> setUp [
	super setUp.
	list := SROpenCodeSessionList new.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> terminalOn: aRoute session: anId [
	^ Dictionary new
		at: 'route' put: aRoute;
		at: 'sessionID' put: anId;
		yourself
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testATerminalOutsideASessionShowsItsRoute [
	list showTerminal: (self terminalOn: 'home' session: nil) session: nil active: #().
	self assert: list lines second equals: '  no session (home)'.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testAnIdleTerminalSessionIsShownThough [
	list
		showTerminal: (self terminalOn: 'session' session: 'ses_1')
		session: (self session: 'ses_1' status: 'idle' title: 'Waiting for me')
		active: #().
	self assert: list lines equals: #('This terminal' '  idle Waiting for me' 'Active sessions' '  none').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:44'
}
SROpenCodeSessionListTest >> testAnUnreachableServiceIsShown [
	list showError: (Error new messageText: 'connection refused').
	self assert: list lines second equals: 'OpenCode not reachable'.
	self assert: list lines third equals: 'connection refused'.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testAnUntitledSessionShowsItsId [
	list showTerminal: nil session: nil active: {self session: 'ses_1' status: 'running' title: ''}.
	self assert: list lines last equals: '  > ses_1'.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testOneLinePerActiveSession [
	list
		showTerminal: nil
		session: nil
		active: {
			self session: 'ses_1' status: 'running' title: 'First'.
			self session: 'ses_2' status: 'retry' title: 'Second'}.
	self assert: (list lines allButFirst: 2) equals: #('Active sessions' '  > First' '  retry Second').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testTheSlabGrowsWithTheLines [
	| height |
	list showTerminal: nil session: nil active: #().
	height := list slabHeight.
	list showTerminal: nil session: nil active: {self session: 'a' status: 'running' title: 'A'. self session: 'b' status: 'running' title: 'B'}.
	self assert: list slabHeight > height.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testTheTerminalSessionIsMarkedAmongTheActive [
	| mine |
	mine := self session: 'ses_2' status: 'running' title: 'Mine'.
	list
		showTerminal: (self terminalOn: 'session' session: 'ses_2')
		session: mine
		active: {self session: 'ses_1' status: 'running' title: 'Other'. mine}.
	self assert: list lines equals: #('This terminal' '  > Mine' 'Active sessions' '  > Other' '* > Mine').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:59'
}
SROpenCodeSessionListTest >> testWithoutTheTuiPluginNothingReports [
	list showTerminal: nil session: nil active: #().
	self assert: list lines second equals: '  no TUI reporting'.
]
