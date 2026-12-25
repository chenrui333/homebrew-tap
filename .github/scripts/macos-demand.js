// Prints how many macOS jobs of the formula and cask test workflows still wait for a runner, including
// the ones a run has yet to request.
const { execFileSync } = require("node:child_process")

const WORKFLOWS = ["tests.yml", "cask-tests.yml"]
// GitHub gives up on a job queued for a day; runs still listed as active long after that are stuck.
const ACTIVE_RUN_MS = 48 * 60 * 60 * 1000
// A formula builds on two macOS versions.
const MACOS_BUILDS = 2

// Homebrew runs cask jobs on GitHub's Xcode images, which are macOS machines too.
const isMacosJob = job => job.labels.some(label => /^(macos|xcode)-/.test(label))
const recent = (run, now) => now - Date.parse(run.run_started_at) < ACTIVE_RUN_MS

function waitingMacosJobs(jobs) {
  const macos = jobs.filter(isMacosJob)
  if (macos.length) return macos.filter(job => job.status === "queued").length
  // The matrix is not expanded yet. Some of these runs never ask for macOS, so this can be too high.
  return jobs.some(job => job.status !== "completed") ? MACOS_BUILDS : 0
}

function main(repository, now = Date.now()) {
  const get = path => JSON.parse(execFileSync("gh", ["api", `repos/${repository}/actions/${path}`], { encoding: "utf8" }))
  const active = new Map()
  for (const workflow of WORKFLOWS) {
    for (const status of ["queued", "in_progress"]) {
      const { workflow_runs: runs } = get(`workflows/${workflow}/runs?status=${status}&per_page=100`)
      for (const run of runs.filter(run => recent(run, now))) active.set(run.id, run)
    }
  }
  return [...active.keys()].reduce((total, id) => total + waitingMacosJobs(get(`runs/${id}/jobs?per_page=100`).jobs), 0)
}

if (require.main === module) console.log(main(process.env.GITHUB_REPOSITORY))

module.exports = { ACTIVE_RUN_MS, isMacosJob, recent, waitingMacosJobs }
