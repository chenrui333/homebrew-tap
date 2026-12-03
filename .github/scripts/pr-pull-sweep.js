const PUBLISHED_LABEL = "CI-published-bottle-commits"
const PUBLISHED_HEAD_CONTEXT = "homebrew-tap/published-bottle-head"
const TESTS = ".github/workflows/tests.yml"
const PUBLISH = ".github/workflows/publish.yml"
const MERGE = ".github/workflows/formula-merge.yml"
// The run-name each workflow gives its manual dispatches; the only link from such a run to its PR.
const DISPATCH_TITLE = { [PUBLISH]: "brew pr-pull", [MERGE]: "brew formula-merge" }
// Actions drops events it cannot start within 30 minutes; a younger one may still be delivered.
const GRACE_MS = 30 * 60 * 1000
// Bounds what one sweep can start if a classification is ever wrong.
const MAX_DISPATCHES = 5

const newest = runs => runs.toSorted((a, b) => a.created_at.localeCompare(b.created_at) || a.id - b.id).at(-1)
const active = run => run.status !== "completed"
const none = reason => ({ action: "none", reason })
const attention = reason => ({ action: "attention", reason })

// Decides what a pr-pull PR needs from the runs on its head and the manual dispatches already made for it.
// A dropped event leaves no run behind, so only a head with no attempt at all is re-dispatched, and only once:
// the dispatch itself becomes the attempt the next sweep sees.
function classify({ pull, repository, published, runs, dispatches, now }) {
  const labels = new Set(pull.labels.map(label => label.name))
  if (!labels.has("pr-pull") || labels.has("in progress") || pull.draft || pull.base.ref !== "main" ||
      pull.head.repo?.full_name !== repository || pull.user?.type === "Bot") {
    return none("not eligible for publication")
  }

  const headRuns = runs.filter(run => run.head_sha === pull.head.sha)
  const tests = newest(headRuns.filter(run => run.path === TESTS && run.event === "pull_request"))
  const bottled = labels.has(PUBLISHED_LABEL) && published
  if (!tests) {
    return bottled
      ? attention("no CI run started on the published bottle head; replay its push")
      : none("no CI run on the current head")
  }
  if (active(tests)) return none("CI is still running")
  if (tests.conclusion !== "success") {
    return bottled ? attention("CI failed on the published bottle head") : none("CI did not pass on the current head")
  }
  if (now - Date.parse(tests.updated_at) < GRACE_MS) return none("CI finished recently")

  const workflow = bottled || labels.has("CI-no-bottles") ? MERGE : PUBLISH
  const retries = dispatches.filter(run => run.path === workflow &&
    run.display_title === `${DISPATCH_TITLE[workflow]} #${pull.number}` && run.created_at >= tests.created_at)
  // formula-merge runs on every PR event and succeeds when it declines, so only a live one is evidence.
  const attempts = workflow === MERGE
    ? [...headRuns.filter(run => run.path === MERGE && active(run)), ...retries]
    : [...headRuns.filter(run => run.path === PUBLISH && run.conclusion !== "skipped"), ...retries]
  if (attempts.some(active)) return none(`${DISPATCH_TITLE[workflow]} is queued or running`)
  if (!attempts.length) {
    return {
      action: "dispatch",
      workflow: workflow.split("/").at(-1),
      reason: workflow === MERGE ? "CI passed but formula-merge never merged the PR" : "pr-pull never started a publish run",
    }
  }
  const last = newest(attempts)
  return attention(`${DISPATCH_TITLE[workflow]} run ${last.id} ended ${last.conclusion} and left the PR open`)
}

async function publishedHead(github, repo, ref) {
  const { data } = await github.rest.repos.listCommitStatusesForRef({ ...repo, ref, per_page: 100 })
  // Statuses are newest first; only the latest bot-authored status for the context counts.
  return data.find(status => status.context === PUBLISHED_HEAD_CONTEXT &&
    status.creator?.login === "github-actions[bot]")?.state === "success"
}

async function sweep({ github, context, core }, { now = Date.now(), dryRun = false } = {}) {
  const repo = context.repo
  const pulls = (await github.paginate(github.rest.pulls.list, { ...repo, state: "open", base: "main", per_page: 100 }))
    .filter(pull => pull.labels.some(label => label.name === "pr-pull"))
    .sort((a, b) => a.number - b.number)
  if (!pulls.length) return []

  const dispatches = []
  for (const workflow of [PUBLISH, MERGE]) {
    const { data } = await github.rest.actions.listWorkflowRuns({
      ...repo, workflow_id: workflow.split("/").at(-1), event: "workflow_dispatch", per_page: 100,
    })
    dispatches.push(...data.workflow_runs)
  }

  const results = []
  let dispatched = 0
  for (const pull of pulls) {
    const runs = await github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
      ...repo, head_sha: pull.head.sha, per_page: 100,
    })
    const published = pull.labels.some(label => label.name === PUBLISHED_LABEL) &&
      await publishedHead(github, repo, pull.head.sha)
    const result = classify({ pull, repository: `${repo.owner}/${repo.repo}`, published, runs, dispatches, now })
    results.push({ number: pull.number, ...result })
    const line = `#${pull.number}: ${result.reason}`
    if (result.action === "attention") core.warning(line)
    else if (result.action !== "dispatch") core.info(line)
    else if (dryRun || dispatched === MAX_DISPATCHES) core.notice(`${line}; ${result.workflow} not dispatched`)
    else {
      await github.rest.actions.createWorkflowDispatch({
        ...repo, workflow_id: result.workflow, ref: "main", inputs: { pr_number: String(pull.number) },
      })
      dispatched += 1
      core.notice(`${line}; dispatched ${result.workflow}`)
    }
  }
  return results
}

module.exports = { DISPATCH_TITLE, GRACE_MS, classify, sweep }
