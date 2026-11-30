"
Description
--------------------

I am an exporter of fame model.

I can be used to export a model or a metamodel in different formats. 

The format will be delegated to a FMDataStructurePrinter via a strategy design pattern.

For performance reasons we use a hash table instead of a dictionary to keep the indexes.

In case the model is small, we do not show a progress bar.

Export rules
--------------------

Relations are exported at most once, whatever their multiplicity:

- A one-to-one relation is serialized when the second entity of the relation is exported; the first side is skipped to avoid dangling references on import.
- A one-to-many relation is serialized only on its many side.
- A many-to-many relation is serialized on the side whose name sorts before its opposite's. This keeps the choice deterministic and independent of the export order. A self-opposite many-to-many relation has no such side to choose from and is exported on both sides.

The derived pragma is ignored on relations: a relation is exported according to these rules whatever its derived status. Only derived properties without an opposite (computed attributes) are still filtered out. Using derived on relations is deprecated and will be removed in a future step.

Examples
--------------------

	| metamodel printer |
	printer := FMMSEPrinter onString.
	metamodel := FMMetaModelBuilder metamodelFrom: {LIBLibrary . LIBBook . LIBPerson}.

	FMModelExporter new
		model: metamodel;
		printer: printer;
		run.
		
	printer stream contents
 
Internal Representation and Key Implementation Points.
--------------------

    Instance Variables
	indexMap:							<aDictionary>						Dictionary mapping elements to export with their index.
	lastUpdate:						<anInteger>							Number a millisecords since we last updated the progress bar. This is used to not update the progress bar too much.
	numberOfExportedElements:	<anInteger>							Number of elements exported. This is used by the progress bar.
	printer:							<aFMDataStructurePrinter>		Printer used to print the data structure of the export.
	progressBar:						<aProgressBar>						Progress bar to update during the export.
	model:								<aFMModel>							Model to export.


"
Class {
	#name : 'FMModelExporter',
	#superclass : 'Object',
	#instVars : [
		'printer',
		'lastUpdate',
		'model',
		'numberOfExportedElements',
		'progressBar',
		'indexMap',
		'exportedEntities'
	],
	#category : 'Fame-ImportExport-Exporters',
	#package : 'Fame-ImportExport',
	#tag : 'Exporters'
}

{ #category : 'exporting' }
FMModelExporter >> export: aCollectionOfEntities [

	printer inDocumentDo: [ aCollectionOfEntities do: [ :entity | self exportEntity: entity ] separatedBy: [ printer printEntitySeparator ] ]
]

{ #category : 'exporting' }
FMModelExporter >> exportEntity: anEntity [

	| meta |
	meta := model metaDescriptionOf: anEntity.
	printer inEntity: meta fullName do: [
			printer serial: (self indexOf: anEntity).
			exportedEntities add: anEntity.
			((self sortedPropertiesOf: meta) select: [ :property | self shouldExportProperty: property for: anEntity ]) ifNotEmpty: [ :sortedProperties |
					printer printPropertySeparator.
					sortedProperties do: [ :property | self exportProperty: property for: anEntity ] separatedBy: [ printer printPropertySeparator ] ] ].
	self incrementProgressBar
]

{ #category : 'accessing' }
FMModelExporter >> exportProgressThreshold [
	"If the model has less than this number of entities, we do not show the progress bar."

	^ 10000
]

{ #category : 'exporting' }
FMModelExporter >> exportProperty: property for: anEntity [

	printer inProperty: property name do: [
		| values |
		values := model get: property element: anEntity.

		property isMultivalued ifTrue: [ printer beginMultivalue: property ].

		(values reject: [ :value | value asString = 'unavailable' "value = MooseUnavailableMetric" ])
			do: [ :each |
				(property type isPrimitive or: [ self isPrimitiveValue: each ])
					ifTrue: [ printer primitive: each ]
					ifFalse: [ (FM3Constant constants includes: each) ifTrue: [ printer referenceName: each name ] ifFalse: [ printer referenceNumber: (self indexOf: each) ] ] ]
			separatedBy: [ printer printEntitySeparator ].

		property isMultivalued ifTrue: [ printer endMultivalue: property ] ]
]

{ #category : 'exporting' }
FMModelExporter >> incrementProgressBar [
	numberOfExportedElements := numberOfExportedElements + 1.
	(progressBar isNotNil and: [ (Time millisecondsSince: lastUpdate) >= 500 ]) ifFalse: [ ^ self ].

	progressBar value: numberOfExportedElements.
	lastUpdate := Time millisecondClockValue
]

{ #category : 'private' }
FMModelExporter >> indexOf: each [
	^ indexMap at: each ifAbsentPut: [ indexMap size + 1 ]
]

{ #category : 'initialization' }
FMModelExporter >> initialize [

	super initialize.
	indexMap := CTIdentityHashTable new. "We use CTIdentityHashTable because it is more performant than IdentityDictionary for big collections."
	exportedEntities := IdentitySet new
]

{ #category : 'private' }
FMModelExporter >> isPrimitiveValue: aValue [
	"A value of a property typed as an object is exported as a primitive when it is a plain value, and as a reference otherwise. Plain values are not exported as entities, so a reference to them would be dangling."

	^ aValue == true or: [ aValue == false or: [ aValue isNumber or: [ aValue isString ] ] ]
]

{ #category : 'accessing' }
FMModelExporter >> model: aFMModel [
	model := aFMModel
]

{ #category : 'accessing' }
FMModelExporter >> printer: aPrinter [
	printer := aPrinter
]

{ #category : 'private' }
FMModelExporter >> roots [

	^ model elements iterator | [ :each | FM3Constant constants includes: each ] rejectIt > Array
]

{ #category : 'exporting' }
FMModelExporter >> run [

	| roots |
	roots := self roots.
	numberOfExportedElements := 0.

	model elements size < self exportProgressThreshold ifTrue: [
			progressBar := nil.
			^ self export: roots ].

	[ :bar |
		progressBar := bar.
		lastUpdate := 0.
		self export: roots ] asJob
		title: 'Writing ' , printer stream localName;
		min: 0;
		max: roots size;
		run
]

{ #category : 'exporting' }
FMModelExporter >> shouldExportProperty: property for: anEntity [

	| values |
	(self shouldIgnoreProperty: property) ifTrue: [ ^ false ].
	values := model get: property element: anEntity.

	"Do not export empty properties."
	values isEmptyOrNil ifTrue: [ ^ false ].

	"A one-to-many relation is exported only on its many side: when we are on the single-valued side, it is never serialized."
	(property isOneToManyRelation and: [ property isMultivalued not ]) ifTrue: [ ^ false ].

	"A many-to-many relation is serialized only on one side: the one whose name sorts before its opposite's. This avoids exporting the same relation twice while keeping the decision deterministic and independent of the export order."
	(property isManyToManyRelation and: [ property name > property opposite name ]) ifTrue: [ ^ false ].

	"A one-to-one relation is exported when exporting the second entity of the relation to avoid futurs during import."
	(property isOneToOneRelation and: [ (exportedEntities includes: values anyOne) not ]) ifTrue: [ ^ false ].
	^ true
]

{ #category : 'exporting' }
FMModelExporter >> shouldIgnoreProperty: property [

	(model metamodel includes: property) ifFalse: [ ^ true ].

	"We ignore the derived pragma on relations: a relation is exported according to the export rules, whatever its derived status. Only derived properties that are not relations (e.g. computed attributes without an opposite) are still filtered. The possibility to make a relation derived should be deprecated in the future but directly in the MM. This will be a step after the update of the exporter"
	^ property isDerived and: [ property hasOpposite not ]
]

{ #category : 'exporting' }
FMModelExporter >> sortedPropertiesOf: meta [
	"We want to sort the properties into three categories:
		- The one defining the name
		- The simple properties
		- The complexe properties
		
		And inside each category we want to sort the properties by name."

	^ meta allProperties
		sorted:
			[ :property | property name = #name ] descending,
			#isChildrenProperty ascending,
			#name ascending
]
