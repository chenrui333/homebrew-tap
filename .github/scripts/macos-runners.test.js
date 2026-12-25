const assert = require("node:assert/strict")
const { readdirSync, readFileSync } = require("node:fs")
const { join } = require("node:path")
const test = require("node:test")

const directory = join(__dirname, "../workflows")
// Hosted macOS runners are the scarcest resource of this tap. Builds and cask tests choose theirs through
// a matrix; any other job needs a reason here to take one.
const NEEDS_MACOS = {
  "autobump-cask.yml": ["autobump"], // brew bump-cask-pr audits and fixes downloaded apps with macOS tools
  "cask-status.yml": ["generate-metadata"], // reports cask versions as macOS resolves them
  "cask-tests.yml": ["generate-matrix"],
}

test("only jobs with a recorded reason ask for a fixed macOS runner", () => {
  for (const file of readdirSync(directory)) {
    const jobs = readFileSync(join(directory, file), "utf8").split(/^jobs:\n/m)[1].split(/^(?=  [\w-]+:\n)/m)
    for (const job of jobs.filter(text => /^    runs-on: .*(?:macos|xcode)/m.test(text))) {
      const name = job.match(/^  ([\w-]+):/)[1]
      assert.ok(NEEDS_MACOS[file]?.includes(name), `${file} job ${name} takes a macOS runner without a recorded reason`)
    }
  }
})
