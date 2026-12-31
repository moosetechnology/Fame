"
Description
--------------------

I am a class meant to be used as an internal of a FMMany slot.

I'll be wrapped by the slot and manage the content of the many slot.

All new links share one empty internal array, because many links of a model stay empty. A link allocates its own array at the first addition.
An array that grew has unused places at its end. `FMSlotMultivalueLink>>#compact` frees them, which is useful once a model is imported.
"
Class {
	#name : 'FMSlotMultivalueLink',
	#superclass : 'OrderedCollection',
	#instVars : [
		'owner',
		'slot'
	],
	#category : 'Fame-Core-Utilities',
	#package : 'Fame-Core',
	#tag : 'Utilities'
}

{ #category : 'private' }
FMSlotMultivalueLink class >> emptyArray [
	"Many links of a model stay empty, so they all share this array to save memory. This is safe because an array of size 0 cannot be written to: the collection allocates its own array at the first addition."

	^ #(  )
]

{ #category : 'instance creation' }
FMSlotMultivalueLink class >> new [

	^ self basicNew setCollection: self emptyArray
]

{ #category : 'instance creation' }
FMSlotMultivalueLink class >> on: anObject slot: aFMRelationSlot [

	^ self new owner: anObject slot: aFMRelationSlot

]

{ #category : 'adding' }
FMSlotMultivalueLink >> addLast: anElement [

	slot add: anElement to: owner.
	self unsafeAdd: anElement.
	^ anElement
]

{ #category : 'converting' }
FMSlotMultivalueLink >> asOrderedCollection [

	^ OrderedCollection newFrom: self
]

{ #category : 'accessing' }
FMSlotMultivalueLink >> byName: name [

	^ self byName: name ifAbsent: [ self errorNotFound: name ]
]

{ #category : 'accessing' }
FMSlotMultivalueLink >> byName: name ifAbsent: exceptionBlock [

	^ self
		  detect: [ :each | each name asString = name asString ]
		  ifNone: exceptionBlock
]

{ #category : 'accessing' }
FMSlotMultivalueLink >> byName: name ifPresent: aBlock ifAbsent: exceptionBlock [

	^ self
		  detect: [ :each | each name asString = name asString ]
		  ifFound: aBlock
		  ifNone: exceptionBlock
]

{ #category : 'private' }
FMSlotMultivalueLink >> compact [
	"Free the space that my array reserved to grow. If I am empty, I share the empty array again."

	self isEmpty ifTrue: [ ^ self setCollection: self class emptyArray ].
	lastIndex = array size ifFalse: [ super compact ]
]

{ #category : 'private' }
FMSlotMultivalueLink >> owner: anObject slot: aFMRelationSlot [

	owner := anObject.
	slot := aFMRelationSlot
]

{ #category : 'removing' }
FMSlotMultivalueLink >> remove: anElement ifAbsent: exceptionBlock [

	super remove: anElement ifAbsent: [ ^ exceptionBlock value ].
	slot remove: anElement from: owner.
	^ anElement
]

{ #category : 'removing' }
FMSlotMultivalueLink >> removeAll [
	"The collection is reversed to make a copy, to avoid trying to remove while iterating,
	and to remove items from last to first, which is faster."

	self reversed do: [ :anElement | self remove: anElement ]
]

{ #category : 'private' }
FMSlotMultivalueLink >> species [

	^ OrderedCollection
]

{ #category : 'adding' }
FMSlotMultivalueLink >> uncheckUnsafeAdd: element [
	"Calls the implementation in OrderedCollection."

	super addLast: element
]

{ #category : 'private' }
FMSlotMultivalueLink >> unsafeAdd: element [
	"The cost of this #includes can be pretty high so there is a way to disable it when we know there will be no duplicates. Check the class comment of the dynamic variable."

	FMShouldCheckForDuplicatedEntitiesInMultivalueLinks value
		ifTrue: [ (self includes: element) ifFalse: [ self uncheckUnsafeAdd: element ] ]
		ifFalse: [ self uncheckUnsafeAdd: element ]
]

{ #category : 'private' }
FMSlotMultivalueLink >> unsafeRemove: element [

	super remove: element ifAbsent: nil
]

{ #category : 'accessing' }
FMSlotMultivalueLink >> value: aCollection [

	^ self
		  removeAll;
		  addAll: aCollection
]
