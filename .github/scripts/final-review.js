// Decides whether automation may merge a PR head without the repository owner's review of that exact commit.
// Used by formula-merge.yml (as a command), qualified-cask-merge.js and pr-pull-sweep.js.
const { execFileSync } = require("node:child_process")

const REVIEW_CONTEXT = "homebrew-tap/final-review"
const HOLD_LABEL = "CI-hold-published-head"
// While one of these labels is present nothing merges; adding one again also voids an earlier review.
const HOLDS = [HOLD_LABEL, "in progress"]
const ADMISSION_LABELS = ["pr-pull", "pr-cask-merge"]
const CLEAR = "clear"

// Labels can be removed by any automation that holds a maintainer token, so the label history decides.
// events: the PR's issue events. readStatuses: the head's commit statuses, newest first.
async function reviewVerdict({ events, readStatuses, owner, requireAll }) {
  const labeled = events.filter(({ event }) => event === "labeled")
  const added = names => labeled.filter(({ label }) => names.includes(label?.name))
  // Only a PR that was given one of these labels is merged by automation.
  if (!added(ADMISSION_LABELS).length) return "The label history of this PR is incomplete, so its holds are unknown."
  if (!added([HOLD_LABEL]).length && !requireAll) return CLEAR

  // The workflow token can write statuses too, but it is not a reviewer: only the owner's count.
  const review = (await readStatuses()).find(({ context, creator }) =>
    context === REVIEW_CONTEXT && creator?.type === "User" && creator.login === owner)
  if (review?.state !== "success") return `This head needs a successful ${REVIEW_CONTEXT} status from ${owner}.`
  const lastHold = Math.max(0, ...added(HOLDS).map(({ created_at }) => Date.parse(created_at)))
  // An unreadable date compares false and leaves the PR unmerged.
  return Date.parse(review.created_at) > lastHold
    ? CLEAR : `This head was held again after its ${REVIEW_CONTEXT} status; it needs a new one.`
}

// read(path) returns every item of a paginated list and throws when any page fails.
const finalReview = async ({ read, repository, number, sha, requireAll = required() }) => reviewVerdict({
  events: await read(`repos/${repository}/issues/${number}/events`),
  readStatuses: () => read(`repos/${repository}/commits/${sha}/statuses`),
  owner: repository.split("/")[0], requireAll,
})

// The repository variable REQUIRE_FINAL_REVIEW extends the rule to PRs that were never held.
const required = (value = process.env.REQUIRE_FINAL_REVIEW) => !["", "false"].includes(value ?? "")
const octokitRead = github => path => github.paginate(`GET /${path}`, { per_page: 100 })
const ghRead = path => JSON.parse(execFileSync("gh", ["api", "--paginate", "--slurp", `${path}?per_page=100`],
  { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 })).flat()

if (require.main === module) {
  const [number, sha] = process.argv.slice(2)
  finalReview({ read: ghRead, repository: process.env.GITHUB_REPOSITORY, number, sha }).then(console.log)
}

module.exports = { CLEAR, HOLD_LABEL, REVIEW_CONTEXT, finalReview, octokitRead }
