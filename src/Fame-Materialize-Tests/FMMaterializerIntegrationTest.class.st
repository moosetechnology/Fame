Class {
	#name : 'FMMaterializerIntegrationTest',
	#superclass : 'TestCase',
	#instVars : [
		'materializer',
		'packages',
		'metamodel'
	],
	#category : 'Fame-Materialize-Tests',
	#package : 'Fame-Materialize-Tests'
}

{ #category : 'running' }
FMMaterializerIntegrationTest >> setUp [

	super setUp.
	materializer := FMMaterializer new.
	metamodel := FMMaterializerTestResource new
		             setUp;
		             metamodel.
	packages := metamodel packages.
	packages do: [ :package |
			package name: 'FMMaterializer' , package name.
			package classes do: [ :type | type name: 'FMMaterializer' , type name ] ]
]

{ #category : 'running' }
FMMaterializerIntegrationTest >> tearDown [

	[
		packages do: [ :package |
			(package name asPackageIfAbsent: [ nil ]) ifNotNil: [ :implementation | implementation removeFromSystem ] ] ] ensure: [
		super tearDown ]
]

{ #category : 'tests' }
FMMaterializerIntegrationTest >> testMaterializeModel [

	materializer materialize: metamodel.
	self assert: (metamodel classes allSatisfy: [ :type | type implementingClass isNotNil ]).
	self assert: (metamodel traits allSatisfy: [ :type | type implementingClass isTrait ])
]

{ #category : 'tests' }
FMMaterializerIntegrationTest >> testRoundTripPackages [

	| reconstructed |
	materializer materialize: metamodel.
	reconstructed := FMMetaModelBuilder metamodelFromPackages: (packages collect: [ :package | package name asPackage ]).
	self assert: reconstructed packages size equals: packages size
]
