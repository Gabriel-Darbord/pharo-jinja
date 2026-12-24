"
I cut the text of a conversation at the end of its last message, so that a model goes on with that message. A template can change a message, and writes something after it. So I put a mark at the end of the message before the template runs, and look for the mark in the text.
"
Class {
	#name : 'JinjaContinuation',
	#superclass : 'Object',
	#instVars : [
		'messages',
		'field',
		'final'
	],
	#category : 'Jinja-ChatTemplates-Conversations',
	#package : 'Jinja-ChatTemplates',
	#tag : 'Conversations'
}

{ #category : 'instance creation' }
JinjaContinuation class >> of: messages field: aString source: aSource [
	"Mark the end of the last message. The source is the one of the template."

	^ self new setMessages: messages field: aString source: aSource
]

{ #category : 'private' }
JinjaContinuation >> checkFieldsIn: aSource [

	(self fields anySatisfy: [ :each | aSource includesSubstring: each ]) ifFalse: [
		self fail: 'continue_final_message is set to "' , field , '" but this is not an accepted field in the chat_template' ]
]

{ #category : 'evaluating' }
JinjaContinuation >> cut: aString [
	"Answer the text up to the end of the last message, where the model goes on."

	| tag index text |
	tag := self mark allButLast.
	index := aString findLastOccurrenceOfString: tag startingAt: 1.
	(index > 0 and: [ aString includesSubstring: (JinjaText strip: final) ]) ifFalse: [
			self fail:
				'continue_final_message is set but the final message does not appear in the chat after applying the chat template! This can happen if the chat template deletes portions of the final message.' ].
	text := aString first: index - 1.
	(aString at: index + tag size ifAbsent: [ nil ]) = Character space ifTrue: [ ^ text ].
	^ JinjaText
		  strip: text
		  of: nil
		  left: false
		  right: true
]

{ #category : 'private' }
JinjaContinuation >> fail: aString [

	^ JinjaValueError signal: aString
]

{ #category : 'accessing' }
JinjaContinuation >> fields [
	"Answer the fields of the last message to mark. Its reasoning is there under several names."

	| names |
	names := JinjaConversation reasoningFields.
	(names includes: field) ifFalse: [ ^ { field } ].
	^ names select: [ :each | (messages last at: each ifAbsent: [ nil ]) = final ]
]

{ #category : 'accessing' }
JinjaContinuation >> mark [
	"What stands at the end of the last message while the template runs."

	^ 'CONTINUE_FINAL_MESSAGE_TAG '
]

{ #category : 'private' }
JinjaContinuation >> markFinal [

	| block |
	final jinjaType isText ifTrue: [ ^ self fields do: [ :each | messages last at: each put: final , self mark ] ].
	block := final jinjaType isJsonArray ifTrue: [
			         final reversed
				         detect: [ :each | each jinjaType isMapping and: [ each includesKey: 'text' ] ]
				         ifNone: [
				         self fail: 'continue_final_message is set but we could not find any text to continue in the final message!' ] ].
	block ifNil: [ JinjaTypeError signal: 'continue_final_message needs a text in the final message' ].
	final := block at: 'text'.
	block at: 'text' put: final , self mark
]

{ #category : 'accessing' }
JinjaContinuation >> messages [

	^ messages
]

{ #category : 'private' }
JinjaContinuation >> readFinal [

	messages ifEmpty: [ self fail: 'continue_final_message is set but the conversation is empty!' ].
	final := messages last at: field ifAbsent: [ nil ].
	final ifNil: [ self fail: 'continue_final_message is set but the final message has no "' , field , '" to continue!' ]
]

{ #category : 'initialization' }
JinjaContinuation >> setMessages: aCollection field: aString source: aSource [

	messages := aCollection.
	field := aString.
	self
		readFinal;
		checkFieldsIn: aSource;
		markFinal
]
