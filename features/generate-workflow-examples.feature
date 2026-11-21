Feature: Propose examples of a workflow, derived from its API descriptions
  As a developer
  I want the canvas to propose the examples a workflow should be played with
  So that Microcks can run them, without my writing every case by hand

  Background:
    Given the Arazzo document "adopt.arazzo.yaml" titled "Pet adoption" in version "1.0.0" open on the canvas
    And the workflow "adoptPet" declares the required input "petId", whose schema example is 42
    And the step "adopt" calls "adoptPet" with "$inputs.petId" as its body property "petId"
    And the operation "adoptPet" documents the responses 201, 400 and 409

  @smoke
  Scenario: Propose the happy path from the examples of the inputs schema
    When the developer asks for example proposals for "adoptPet"
    Then the canvas proposes the example "adoptPet-happy" with the input "petId" set to 42
    And the proposal expects the workflow to run to its end

  @smoke
  Scenario: Propose a missing required input, failing on the first step that reads it
    When the developer asks for example proposals for "adoptPet"
    Then the canvas proposes the example "adoptPet-missing-petId" without the input "petId"
    And the proposal expects the step "adopt" to answer 400 and the workflow to stop at "adopt"

  Scenario: Find the inputs of a failure from the example of the same name in the API description
    Given the step "adopt" goes to "end" on failure when "$statusCode == 409"
    And the API description pairs a request example "already-adopted" sending "petId" 43 with a 409 response example "already-adopted"
    When the developer asks for example proposals for "adoptPet"
    Then the canvas proposes the example "adoptPet-adopt-409-already-adopted" with the input "petId" set to 43
    And the proposal expects the step "adopt" to answer 409 and the workflow to stop at "adopt"

  Scenario: Leave a failure to complete when no example of the API description triggers it
    Given the step "adopt" goes to "end" on failure when "$statusCode == 409"
    And the API description has no request example paired with its 409 response
    When the developer asks for example proposals for "adoptPet"
    Then the canvas proposes the example "adoptPet-adopt-409" marked as to complete, with the reason "no example of adoptPet answers 409"
    And the canvas does not invent the input "petId" of this proposal

  Scenario: Expect only exact statuses that the operation documents
    Given the operation "adoptPet" documents only the responses 201 and "4XX"
    When the developer asks for example proposals for "adoptPet"
    Then the proposal "adoptPet-missing-petId" expects no status of the step "adopt"
    And it still expects the workflow to stop at "adopt"

  @smoke
  Scenario: Accept a proposal into the examples of the workflow
    Given the canvas proposes the example "adoptPet-happy"
    When the developer accepts the proposal "adoptPet-happy"
    Then the file "adopt.apiexamples.yaml" holds the APIExamples of "Pet adoption" in version "1.0.0"
    And its operation "adoptPet" holds the example "adoptPet-happy" whose request body sets "petId" to 42

  Scenario: Record the expected steps and stop in the Microcks extension
    Given the canvas proposes the example "adoptPet-adopt-409-already-adopted"
    When the developer accepts it
    Then the example "adoptPet-adopt-409-already-adopted" holds, under "x-microcks-arazzo" of its response, the status 409 of "adopt" and the stop at "adopt"

  Scenario: Dismiss a proposal
    Given the canvas proposes the example "adoptPet-missing-petId"
    When the developer dismisses it
    Then the file "adopt.apiexamples.yaml" does not hold "adoptPet-missing-petId"
    And the canvas does not propose it again for the same workflow

  Scenario: Never overwrite an example the developer edited
    Given the file "adopt.apiexamples.yaml" holds the example "adoptPet-happy" with the input "petId" set to 7
    When the developer asks for example proposals for "adoptPet"
    Then the canvas does not propose "adoptPet-happy" again
    And the example "adoptPet-happy" keeps the input "petId" set to 7

  Scenario: Copilot proposes examples through the canvas
    When Copilot calls the canvas action "propose_examples" for "adoptPet"
    Then Copilot receives the same proposals as the developer, each with its reason
    And no example is written until one is accepted
