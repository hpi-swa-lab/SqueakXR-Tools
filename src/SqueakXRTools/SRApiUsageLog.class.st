"
One JSON line per API message of the voice experiments, with token usage, estimated cost and timings. Prices are copied from the OpenAI model pages (see #prices) and go stale.
"
Class {
	#name : #SRApiUsageLog,
	#superclass : #Object,
	#classVars : [
		'Lock',
		'Sink'
	],
	#category : #'SqueakXRTools-ApiUsage',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> append: aDictionary [
	| line |
	aDictionary at: 'time' put: DateAndTime now printString.
	Sink ifNotNil: [:block | ^ block value: aDictionary].
	line := STONJSON toString: aDictionary.
	[self lock critical: [
		FileDirectory default assureExistenceOfPath: (FileDirectory dirPathFor: self file).
		FileStream fileNamed: self file do: [:stream |
			stream setToEnd.
			stream nextPutAll: line; nextPut: Character lf]]]
		on: Error do: [:error | Transcript showln: 'API usage log: ', error messageText].
]

{
	#category : #pricing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> costOfUsage: usage model: aModel [
	"Answers nil when the usage or the model's prices are unknown."
	| rates |
	(usage isKindOf: Dictionary) ifFalse: [^ nil].
	rates := self prices at: aModel ifAbsent: [^ nil].
	(usage at: 'type' ifAbsent: [nil]) = 'duration' ifTrue: [
		^ (rates at: 'perMinute' ifAbsent: [^ nil]) * (usage at: 'seconds' ifAbsent: [0]) / 60.0].
	^ self tokenCostOf: usage rates: rates
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> file [
	^ (OSProcess thisOSProcess environmentAt: 'USERPROFILE'), '\.local\share\squeakxr\api-usage.jsonl'
]

{
	#category : #logging,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> lock [
	^ Lock ifNil: [Lock := Mutex new]
]

{
	#category : #pricing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> prices [
	"USD per million tokens, or per minute of audio; from the OpenAI model pages on 2026-12-08."
	^ Dictionary newFrom: {
		'gpt-realtime-2.1' -> (Dictionary newFrom: {
			'textIn' -> 4. 'cachedTextIn' -> 0.4. 'textOut' -> 24.
			'audioIn' -> 32. 'cachedAudioIn' -> 0.4. 'audioOut' -> 64}).
		'gpt-4o-mini-transcribe' -> (Dictionary newFrom: {
			'textIn' -> 1.25. 'audioIn' -> 1.25. 'textOut' -> 5}).
		'gpt-live-transcribe' -> (Dictionary newFrom: {'perMinute' -> 0.017})}
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> sink: aBlockOrNil [
	"Tests divert records here instead of the file."
	Sink := aBlockOrNil.
]

{
	#category : #pricing,
	#'squeak_changestamp' : 'jl-MCPServer 12/8/2026 10:48'
}
SRApiUsageLog class >> tokenCostOf: usage rates: rates [
	| in out cached textIn audioIn cachedText cachedAudio textOut audioOut rate |
	in := (usage at: 'input_token_details' ifAbsent: [nil]) ifNil: [Dictionary new].
	out := (usage at: 'output_token_details' ifAbsent: [nil]) ifNil: [Dictionary new].
	cached := (in at: 'cached_tokens_details' ifAbsent: [nil]) ifNil: [Dictionary new].
	textIn := in at: 'text_tokens' ifAbsent: [nil].
	audioIn := in at: 'audio_tokens' ifAbsent: [nil].
	(textIn isNil and: [audioIn isNil]) ifTrue: [audioIn := usage at: 'input_tokens' ifAbsent: [0]].
	textIn := textIn ifNil: [0].
	audioIn := audioIn ifNil: [0].
	cachedText := cached at: 'text_tokens' ifAbsent: [0].
	cachedAudio := cached at: 'audio_tokens' ifAbsent: [0].
	textOut := out at: 'text_tokens' ifAbsent: [nil].
	audioOut := out at: 'audio_tokens' ifAbsent: [nil].
	(textOut isNil and: [audioOut isNil]) ifTrue: [textOut := usage at: 'output_tokens' ifAbsent: [0]].
	textOut := textOut ifNil: [0].
	audioOut := audioOut ifNil: [0].
	rate := [:key | rates at: key ifAbsent: [0]].
	^ ((textIn - cachedText) * (rate value: 'textIn'))
		+ (cachedText * (rate value: 'cachedTextIn'))
		+ ((audioIn - cachedAudio) * (rate value: 'audioIn'))
		+ (cachedAudio * (rate value: 'cachedAudioIn'))
		+ (textOut * (rate value: 'textOut'))
		+ (audioOut * (rate value: 'audioOut')) / 1.0e6
]
