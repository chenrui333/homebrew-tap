const assert = require("node:assert/strict")
const { readFileSync } = require("node:fs")
const { join } = require("node:path")
const test = require("node:test")

// brew keeps HOMEBREW_GITHUB_API_TOKEN readable while it evaluates a formula or cask, and formula
// builds run upstream code, so a job that runs brew on a pull request must not hold a secret.
const EXPECTED = {
  "tests.yml": ["tap-syntax", "build-formula", "build-formula-macos"],
  "cask-tests.yml": ["generate-matrix", "test"],
}

function parse(workflow) {
  const [preamble, body] = readFileSync(join(__dirname, "../workflows", workflow), "utf8").split(/^jobs:\n/m)
  const jobs = body.split(/^(?=  [\w-]+:\n)/m).map(text => ({ name: text.match(/^  ([\w-]+):/)[1], text }))
  // Steps shared through a YAML alias are the anchored job's, which is itself in the list.
  return { preamble, brewJobs: jobs.filter(({ text }) => /\bbrew |Homebrew\/actions\/|^    steps: \*/m.test(text)) }
}

const secrets = text => [...text.matchAll(/secrets\.(\w+)/g)].map(match => match[1])

for (const [workflow, expected] of Object.entries(EXPECTED)) {
  test(`${workflow} gives jobs that run brew only the workflow token`, () => {
    const { preamble, brewJobs } = parse(workflow)
    assert.deepEqual(brewJobs.map(({ name }) => name), expected)
    for (const { name, text } of [{ name: "workflow env", text: preamble }, ...brewJobs]) {
      assert.deepEqual(secrets(text).filter(secret => secret !== "GITHUB_TOKEN"), [], name)
    }
  })
}
