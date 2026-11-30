"
Preferences for the voice agent of the opencode-gpt-live plugin: the tools it gets besides its own, and what is added to its prompt. Changes are pushed to the plugin, which keeps the last setting across OpenCode restarts.
"
Class {
	#name : #SROpenCodeVoiceAgent,
	#superclass : #Object,
	#classVars : [
		'ExtraTools',
		'Instructions',
		'ReplacePrompt',
		'SqueakEvaluate',
		'SqueakReadTools',
		'SqueakWriteTools'
	],
	#category : #'SqueakXRTools-OpenCode',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #server,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> available [
	^ (self remote at: 'available') collect: [:each | each at: 'id']
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> configuration [
	^ Dictionary new
		at: 'tools' put: self tools;
		at: 'instructions' put: self instructions;
		at: 'replacePrompt' put: self replacePrompt;
		yourself
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> directories [
	"The plugin runs once per directory; the voice call lives in the one its TUI was started in."
	| service |
	SROpenCode startingDirectory ifNotEmpty: [:directory | ^ {directory}].
	service := OpenCodeService current.
	^ (service activeSessions collect: [:each | each at: 'directory']) asSet asArray
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> extraTools [
	<preference: 'OpenCode voice agent: more tools'
		category: 'SqueakXR'
		description: 'More OpenCode tool ids for the voice agent, separated by commas; * is a wildcard, e.g. lively4_*. SROpenCodeVoiceAgent available lists the ids.'
		type: #String>
	^ ExtraTools ifNil: ['']
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> extraTools: aString [
	ExtraTools := aString.
	self push.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> instructions [
	<preference: 'OpenCode voice agent: instructions'
		category: 'SqueakXR'
		description: 'Text added to the voice agent''s prompt from its next turn on, also during a call.'
		type: #String>
	^ Instructions ifNil: ['']
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> instructions: aString [
	Instructions := aString.
	self push.
]

{
	#category : #server,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> push [
	"Called from the preference setters, so a missing server is logged rather than raised."
	[self directories do: [:directory |
		OpenCodeService current
			rpc: 'gptlive'
			method: 'configureVoiceAgent'
			input: self configuration
			directory: directory]]
		on: Error
		do: [:error | Transcript showln: 'OpenCode voice agent setting not sent: ', error messageText].
]

{
	#category : #server,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> remote [
	"The plugin's setting, its built-in prompt and the tools it could give, for comparing with ours."
	^ OpenCodeService current
		rpc: 'gptlive'
		method: 'voiceAgent'
		input: Dictionary new
		directory: self directories first
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> replacePrompt [
	<preference: 'OpenCode voice agent: instructions replace its prompt'
		category: 'SqueakXR'
		description: 'Use the instructions instead of the plugin''s built-in voice agent prompt rather than in addition to it.'
		type: #Boolean>
	^ ReplacePrompt ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> replacePrompt: aBoolean [
	ReplacePrompt := aBoolean.
	self push.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> squeakEvaluate [
	<preference: 'OpenCode voice agent: evaluate in Squeak'
		category: 'SqueakXR'
		description: 'Give the voice agent the Windows image''s evaluate tool. It runs without the main session''s pause to press ESC.'
		type: #Boolean>
	^ SqueakEvaluate ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> squeakEvaluate: aBoolean [
	SqueakEvaluate := aBoolean.
	self push.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> squeakReadTools [
	<preference: 'OpenCode voice agent: read Squeak code'
		category: 'SqueakXR'
		description: 'Give the voice agent the Windows image''s read-only MCP tools (get_source_code, list_*).'
		type: #Boolean>
	^ SqueakReadTools ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> squeakReadTools: aBoolean [
	SqueakReadTools := aBoolean.
	self push.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> squeakWriteTools [
	<preference: 'OpenCode voice agent: write Squeak code'
		category: 'SqueakXR'
		description: 'Give the voice agent the Windows image''s write_class_code and write_method_code tools.'
		type: #Boolean>
	^ SqueakWriteTools ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> squeakWriteTools: aBoolean [
	SqueakWriteTools := aBoolean.
	self push.
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> tools [
	^ self
		toolsRead: self squeakReadTools
		evaluate: self squeakEvaluate
		write: self squeakWriteTools
		extra: self extraTools
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgent class >> toolsRead: readBoolean evaluate: evaluateBoolean write: writeBoolean extra: aString [
	| tools |
	tools := OrderedCollection new.
	readBoolean ifTrue: [tools add: 'winsqueak_get_source_code'; add: 'winsqueak_list_*'].
	evaluateBoolean ifTrue: [tools add: 'winsqueak_evaluate'].
	writeBoolean ifTrue: [tools add: 'winsqueak_write_*'].
	(aString subStrings: ',') do: [:each | each withBlanksTrimmed ifNotEmpty: [:pattern | tools add: pattern]].
	^ tools asArray
]

{
	#category : #configuration,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 15:49'
}
SROpenCodeVoiceAgent class >> useInstructionsFrom: aPath [
	"Prompts live as files in the repository, so each experiment's prompt is versioned. The model gets LF line ends, as from every other source."
	self instructions: (FileStream readOnlyFileNamed: aPath do: [:file | file contents]) withUnixLineEndings.
]
