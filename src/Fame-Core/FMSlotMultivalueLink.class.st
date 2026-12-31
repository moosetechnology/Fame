"
Description
--------------------

I am a class meant to be used as an internal of a FMMany slot.

I'll be wrapped by the slot and manage the content of the many slot.
I update the opposite side of the relation each time an element enters or leaves me. The messages starting with `unsafe` do not.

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
FMSlotMultivalueLink >> addFirst: anElement [

	slot add: anElement to: owner.
	(FMShouldCheckForDuplicatedEntitiesInMultivalueLinks value and: [ self includes: anElement ]) ifFalse: [ super addFirst: anElement ].
	^ anElement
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
FMSlotMultivalueLink >> at: anIndex put: anElement [
	"An element can be twice in me for a moment, for example during #swap:with:. I update the opposite side only when an element enters or leaves me."

	| oldElement |
	oldElement := self at: anIndex.
	(self includes: anElement) ifFalse: [ slot add: anElement to: owner ].
	super at: anIndex put: anElement.
	self updateOppositeOfRemoved: oldElement.
	^ anElement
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

{ #category : 'copying' }
FMSlotMultivalueLink >> copy [
	"My copies are simple collections. If they were links of the same owner, changing them would change the model."

	^ self asOrderedCollection
]

{ #category : 'copying' }
FMSlotMultivalueLink >> copyFrom: startIndex to: endIndex [

	^ self asOrderedCollection copyFrom: startIndex to: endIndex
]

{ #category : 'private' }
FMSlotMultivalueLink >> insert: anElement before: spot [
	"All the additions at a position end up here. If I contain the element already, updating the opposite side can remove it from me. In that case, the elements after it move by one place."

	| previousSpot |
	previousSpot := firstIndex + (self indexOf: anElement) - 1.
	slot add: anElement to: owner.
	(self includes: anElement) ifTrue: [ ^ anElement ].
	^ super insert: anElement before: ((previousSpot between: firstIndex and: spot - 1) ifTrue: [ spot - 1 ] ifFalse: [ spot ])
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

{ #category : 'removing' }
FMSlotMultivalueLink >> removeAllSuchThat: aBlock [

	| removedElements |
	removedElements := (self select: aBlock) asIdentitySet.
	super removeAllSuchThat: [ :element | removedElements includes: element ].
	removedElements do: [ :element | slot remove: element from: owner ]
]

{ #category : 'removing' }
FMSlotMultivalueLink >> removeAt: anIndex [

	| element |
	element := super removeAt: anIndex.
	self updateOppositeOfRemoved: element.
	^ element
]

{ #category : 'removing' }
FMSlotMultivalueLink >> removeFirst [

	| element |
	element := super removeFirst.
	self updateOppositeOfRemoved: element.
	^ element
]

{ #category : 'removing' }
FMSlotMultivalueLink >> removeLast [

	| element |
	element := super removeLast.
	self updateOppositeOfRemoved: element.
	^ element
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

{ #category : 'private' }
FMSlotMultivalueLink >> updateOppositeOfRemoved: anElement [
	"I can contain an element twice when the check of the duplicates is disabled. The relation ends only when the last one is removed."

	(self includes: anElement) ifFalse: [ slot remove: anElement from: owner ]
]

{ #category : 'accessing' }
FMSlotMultivalueLink >> value: aCollection [

	^ self
		  removeAll;
		  addAll: aCollection
]
