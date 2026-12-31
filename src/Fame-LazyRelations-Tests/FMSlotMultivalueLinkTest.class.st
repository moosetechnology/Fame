"
I test the internal collection of the FMMany slots, in particular that links sharing the empty internal array stay independent.
"
Class {
	#name : 'FMSlotMultivalueLinkTest',
	#superclass : 'TestCase',
	#category : 'Fame-LazyRelations-Tests-Core',
	#package : 'Fame-LazyRelations-Tests',
	#tag : 'Core'
}

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testAddAfterCompact [

	| hero talismans lastTalisman |
	hero := RPGLazyHero new.
	talismans := (1 to: 5) collect: [ :index | RPGLazyTalisman new ].
	hero talismans addAll: talismans.
	hero talismans compact.

	lastTalisman := RPGLazyTalisman new.
	hero talismans add: lastTalisman.
	self assert: hero talismans asArray equals: talismans asArray , { lastTalisman }.
	self assert: lastTalisman owner identicalTo: hero
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testAddAfterRemoveAll [

	| hero firstTalisman secondTalisman |
	hero := RPGLazyHero new.
	firstTalisman := RPGLazyTalisman new.
	secondTalisman := RPGLazyTalisman new.
	hero talismans add: firstTalisman.
	hero talismans removeAll.
	self assertEmpty: hero talismans.
	self assert: firstTalisman owner isNil.

	hero talismans add: secondTalisman.
	self assert: hero talismans asArray equals: { secondTalisman }.
	self assert: secondTalisman owner identicalTo: hero
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testAddBeforeIndexOnEmptyLink [

	| hero otherHero talisman |
	hero := RPGLazyHero new.
	otherHero := RPGLazyHero new.
	talisman := RPGLazyTalisman new.
	hero talismans add: talisman beforeIndex: 1.
	self assert: hero talismans asArray equals: { talisman }.
	self assertEmpty: otherHero talismans
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testAddDoesNotChangeOtherEmptyLinks [

	| hero otherHero talisman otherTalisman |
	hero := RPGLazyHero new.
	otherHero := RPGLazyHero new.
	talisman := RPGLazyTalisman new.
	otherTalisman := RPGLazyTalisman new.
	hero talismans add: talisman.
	self assertEmpty: otherHero talismans.

	"The second addition would overwrite the first one if both links wrote to the same array."
	otherHero talismans add: otherTalisman.
	self assert: hero talismans asArray equals: { talisman }.
	self assert: otherHero talismans asArray equals: { otherTalisman }.
	self assertEmpty: hero kills.
	self assertEmpty: RPGLazyHero new talismans
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testAddFirstOnEmptyLink [

	| hero otherHero firstTalisman secondTalisman |
	hero := RPGLazyHero new.
	otherHero := RPGLazyHero new.
	firstTalisman := RPGLazyTalisman new.
	secondTalisman := RPGLazyTalisman new.
	hero talismans
		addFirst: secondTalisman;
		addFirst: firstTalisman.
	self assert: hero talismans asArray equals: {
		firstTalisman.
		secondTalisman }.
	self assertEmpty: otherHero talismans
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testAddUpdatesInverseSide [

	| hero dragon talisman |
	hero := RPGLazyHero new.
	dragon := RPGLazyDragon new.
	talisman := RPGLazyTalisman new.
	hero talismans add: talisman.
	hero kills add: dragon.
	self assert: talisman owner identicalTo: hero.
	self assert: dragon killedBy asArray equals: { hero }
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testCompact [

	| hero talismans |
	hero := RPGLazyHero new.
	talismans := (1 to: 5) collect: [ :index | RPGLazyTalisman new ].
	hero talismans addAll: talismans.
	self assert: hero talismans capacity > 5.

	hero talismans compact.
	self assert: hero talismans capacity equals: 5.
	self assert: hero talismans asArray equals: talismans asArray
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testCompactEmptiedLinkSharesInternalArray [

	| hero talisman |
	hero := RPGLazyHero new.
	talisman := RPGLazyTalisman new.
	hero talismans add: talisman.
	hero talismans remove: talisman.

	hero talismans compact.
	self assertEmpty: hero talismans.
	self assert: (hero talismans instVarNamed: #array) identicalTo: (RPGLazyHero new talismans instVarNamed: #array)
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testCompactValueOf [

	| hero |
	hero := RPGLazyHero new.
	hero talismans addAll: ((1 to: 5) collect: [ :index | RPGLazyTalisman new ]).
	(RPGLazyHero slotNamed: #talismans) compactValueOf: hero.
	self assert: hero talismans capacity equals: 5
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testCompactValueOfDoesNotLoadLazyRelation [

	| hero isLoaded |
	hero := RPGLazyHero new.
	isLoaded := false.
	FMLazyValue makeRelation: #talismans of: hero lazyUsing: [ :relation :entity |
		isLoaded := true.
		relation add: RPGLazyTalisman new ].
	(RPGLazyHero slotNamed: #talismans) compactValueOf: hero.
	self deny: isLoaded.
	self assert: hero talismans size equals: 1.
	self assert: isLoaded
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testEmptyLinksShareInternalArray [

	| sharedArray |
	sharedArray := RPGLazyHero new talismans instVarNamed: #array.
	self assertEmpty: sharedArray.
	self assert: (RPGLazyHero new talismans instVarNamed: #array) identicalTo: sharedArray.
	self assert: (RPGLazyDragon new killedBy instVarNamed: #array) identicalTo: sharedArray
]

{ #category : 'tests' }
FMSlotMultivalueLinkTest >> testSetInverseSideOnEmptyLink [

	| hero otherHero talisman |
	hero := RPGLazyHero new.
	otherHero := RPGLazyHero new.
	talisman := RPGLazyTalisman new.
	talisman owner: hero.
	self assert: hero talismans asArray equals: { talisman }.
	self assertEmpty: otherHero talismans
]
