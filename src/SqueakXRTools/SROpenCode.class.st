"
An OpenCode terminal with a button bar above it.
"
Class {
	#name : #SROpenCode,
	#superclass : #SRObject,
	#instVars : [
		'panel',
		'buttonBar',
		'sessionList',
		'terminalId'
	],
	#classVars : [
		'StartingDirectory'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #private,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode class >> launchCommandForDirectory: aDirectory terminal: aTerminalId platform: aPlatform [
	"aTerminalId tells the TUI plugin in SqueakXR-Tools/opencode-squeak-plugin where to report its session."
	| quotedDirectory |
	aPlatform = 'Win32' ifTrue: [
		quotedDirectory := aDirectory copyReplaceAll: '''' with: ''''''.
		^ '$env:SQUEAKXR_TERMINAL = ''', aTerminalId, '''; ',
			(aDirectory
				ifEmpty: ['opencode']
				ifNotEmpty: ['Set-Location -LiteralPath ''', quotedDirectory, ''' -ErrorAction Stop; if ($?) { opencode }'])].
	quotedDirectory := aDirectory copyReplaceAll: '''' with: '''"''"'''.
	^ aDirectory
		ifEmpty: ['SQUEAKXR_TERMINAL=', aTerminalId, ' opencode']
		ifNotEmpty: ['cd -- ''', quotedDirectory, ''' && SQUEAKXR_TERMINAL=', aTerminalId, ' opencode']
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 15:00'
}
SROpenCode class >> open [

	SWATermLibrary ensureInstalled ifFalse: [^ nil].
	^ self new
		startOpenCode;
		openInFront;
		faceCamera;
		yourself.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:45'
}
SROpenCode class >> startingDirectory [

	<preference: 'OpenCode starting directory'
		category: 'SqueakXR'
		description: 'Starting directory for new XR OpenCode terminals. Leave empty to use the current working directory.'
		type: #String>
	^ StartingDirectory ifNil: ['']
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:45'
}
SROpenCode class >> startingDirectory: aString [

	StartingDirectory := aString.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/18/2026 11:31'
}
SROpenCode class >> xrMenuOpenOpenCode: aMenu [

	<xrMenu: #(world tools) label: 'OpenCode' priority: 215>
	^ self open
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCode >> buttonBar [
	^ buttonBar
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> initialize [
	super initialize.
	terminalId := UUID new asString.
	panel := SRMorphPanel new
		grabTarget: self;
		localRotation: (Quaternion angle: 180 axis: Vector3 up);
		yourself.
	buttonBar := self newButtonBar.
	sessionList := SROpenCodeSessionList new
		grabTarget: self;
		terminalId: terminalId;
		yourself.
	self addChildren: {panel. buttonBar. sessionList}.
	self name: 'OpenCode'.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> launchOpenCode [
	"Types into the terminal's shell, so the TUI must not be running."
	panel morph writeInput: (self class
		launchCommandForDirectory: self class startingDirectory
		terminal: terminalId
		platform: Smalltalk platformName), String cr.
]

{
	#category : #private,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> mountTerminal [

	| morphicWorld |
	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	self world ifNil: [^ self].
	morphicWorld := self world morphicWorld.
	morphicWorld ifNil: [^ self].
	panel morph owner ifNotNil: [^ self].
	SRMorphPanel withoutAddingToWorldDo: [morphicWorld addMorph: panel morph].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 11:46'
}
SROpenCode >> newButtonBar [
	^ SRButtonBar new
		grabTarget: self;
		addButton: 'Voice mode' action: [self toggleVoiceMode];
		addButton: 'Mute mic' action: [self toggleMicrophoneMute];
		addButton: 'Quit' action: [self quit];
		yourself
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SROpenCode >> onGrabStarted: aHand [

	super onGrabStarted: aHand.
	panel stopAligning
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SROpenCode >> onGrabStopped: aHand [

	super onGrabStopped: aHand.
	panel alignToCamera
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> onWorldChanged: oldWorld [

	super onWorldChanged: oldWorld.
	self mountTerminal.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> panel [

	^ panel
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:26'
}
SROpenCode >> positionButtonBar [
	| halfWidth halfHeight |
	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	buttonBar localPosition: panel localPosition
		+ ((buttonBar slabWidth / 2 - halfWidth) @ (halfHeight + (buttonBar slabHeight / 2) + 1cm) @ 0).
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCode >> positionSessionList [
	| halfWidth halfHeight |
	sessionList ifNil: [^ self].
	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	halfWidth := panel morph width / panel pixelsPerMeter / 2.
	halfHeight := panel morph height / panel pixelsPerMeter / 2.
	sessionList localPosition: panel localPosition
		+ ((halfWidth + 1cm + (sessionList slabWidth / 2)) @ (halfHeight - (sessionList slabHeight / 2)) @ 0).
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 11:46'
}
SROpenCode >> quit [

	panel morph ifNotNil: [:terminal | terminal windowIsClosing].
	self remove.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCode >> sessionList [
	^ sessionList
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> startOpenCode [
	panel morph: SWATermMorph new.
	self mountTerminal.
	panel morph startShell.
	self launchOpenCode.
	self positionButtonBar.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:43'
}
SROpenCode >> step: deltaTime [
	super step: deltaTime.
	self positionButtonBar.
	self positionSessionList.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 11/27/2026 15:58'
}
SROpenCode >> terminalId [
	^ terminalId
]

{
	#category : #actions,
	#'squeak_changestamp' : 'leo 11/18/2026 14:31'
}
SROpenCode >> toggleMicrophoneMute [

	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	panel morph writeInput: (String with: (Character value: 25)).
]

{
	#category : #actions,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> toggleVoiceMode [

	panel ifNil: [^ self].
	panel morph ifNil: [^ self].
	panel morph writeInput: (String with: (Character value: 24) with: $v).
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/16/2026 14:51'
}
SROpenCode >> wantsGrab [

	^ true
]
