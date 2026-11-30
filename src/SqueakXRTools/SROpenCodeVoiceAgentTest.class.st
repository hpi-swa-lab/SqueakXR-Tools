Class {
	#name : #SROpenCodeVoiceAgentTest,
	#superclass : #TestCase,
	#category : #'SqueakXRTools-Tests-OpenCode'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgentTest >> testEachToggleAddsItsWindowsImageTools [
	self
		assert: #('winsqueak_get_source_code' 'winsqueak_list_*')
		equals: (SROpenCodeVoiceAgent toolsRead: true evaluate: false write: false extra: '').
	self
		assert: #('winsqueak_evaluate')
		equals: (SROpenCodeVoiceAgent toolsRead: false evaluate: true write: false extra: '').
	self
		assert: #('winsqueak_write_*')
		equals: (SROpenCodeVoiceAgent toolsRead: false evaluate: false write: true extra: '').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgentTest >> testExtraToolsAreSplitAtCommasAndTrimmed [
	self
		assert: #('lively4_*' 'read')
		equals: (SROpenCodeVoiceAgent toolsRead: false evaluate: false write: false extra: ' lively4_* , read,, ').
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/30/2026 13:23'
}
SROpenCodeVoiceAgentTest >> testNothingSelectedGivesNoTools [
	self assert: #() equals: (SROpenCodeVoiceAgent toolsRead: false evaluate: false write: false extra: '').
]
