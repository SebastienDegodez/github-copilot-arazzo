// The examples a workflow should be played with, proposed from what its inputs schema tells. A proposal
// is written nowhere: the developer accepts it, or not.
import { mapOf } from './lists.mjs'

/** The inputs that the schema of the workflow gives an example of, with that example. */
const exampleInputs = (inputs) =>
  Object.fromEntries(Object.entries(mapOf(mapOf(inputs).properties))
    .filter(([, schema]) => Object.hasOwn(mapOf(schema), 'example'))
    .map(([name, schema]) => [name, schema.example]))

export const proposeExamples = (workflow) => [{
  name: `${workflow.workflowId}-happy`,
  workflowId: workflow.workflowId,
  inputs: exampleInputs(workflow.inputs),
  steps: {},
  stopsAt: null,
  toComplete: null,
}]
