// features/generate-workflow-examples.feature, through the studio use cases.
import assert from 'node:assert/strict'
import { describe, test } from 'node:test'
import { describedStep, studioWith } from '../support/studio-world.mjs'

/**
 * The workflow "adopt-pet" reading the required input "petId", whose schema example is 42, in the path of "getPet",
 * and declaring the input "note", whose schema gives no example.
 */
const readingPetId = {
  steps: [{ ...describedStep('getPet'), parameters: [{ name: 'petId', in: 'path', value: '$inputs.petId' }] }],
  edit: (workflow) => ({
    ...workflow,
    inputs: { type: 'object', required: ['petId'], properties: { petId: { type: 'integer', example: 42 }, note: { type: 'string' } } },
  }),
}

const proposalNamed = (proposals, name) => proposals.find((proposal) => proposal.name === name)

describe('Propose examples of a workflow, derived from its API descriptions', () => {
  test('Propose the happy path from the examples of the inputs schema', async () => {
    const { studio, documents } = await studioWith(readingPetId)
    const writesBefore = documents.writes

    const proposals = await studio.proposeExamples({ workflowId: 'adopt-pet' })

    assert.deepEqual(proposalNamed(proposals, 'adopt-pet-happy'), {
      name: 'adopt-pet-happy',
      workflowId: 'adopt-pet',
      inputs: { petId: 42 },
      steps: {},
      stopsAt: null,
      toComplete: null,
    })
    assert.equal(documents.writes, writesBefore, 'a proposal writes nothing until it is accepted')
  })
})
