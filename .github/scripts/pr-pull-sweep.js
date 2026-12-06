const { MAX_RERUN_ATTEMPT, rerunStarvedRun } = require("./rerun-starved-jobs")

const PUBLISHED_LABEL = "CI-published-bottle-commits"
const PUBLISHED_HEAD_CONTEXT = "homebrew-tap/published-bottle-head"
const TESTS = ".github/workflows/tests.yml"
const PUBLISH = ".github/workflows/publish.yml"
const MERGE = ".github/workflows/formula-merge.yml"
// The run-name each workflow gives its manual dispatches; the only link from such a run to its PR.
const DISPATCH_TITLE = { [PUBLISH]: "brew pr-pull", [MERGE]: "brew formula-merge" }
// Actions drops events it cannot start within 30 minutes; a younger one may still be delivered.
const GRACE_MS = 30 * 60 * 1000
// Bounds what one sweep can dispatch, and separately examine for a rerun, if a classification is ever wrong.
const MAX_DISPATCHES = 5
// A failed run older than this needs a maintainer whether or not a runner was ever missing.
const STARVED_WINDOW_MS = 6 * 60 * 60 * 1000
// A run can wait most of a day for a macOS runner before it fails.
const STARVED_CREATED_MS = 24 * 60 * 60 * 1000
// Event-driven sweeps are at least this far apart; each one examines the next slice of failed runs.
const ROTATION_MS = 10 * 60 * 1000

const newest = runs => runs.toSorted((a, b) => a.created_at.localeCompare(b.created_at) || a.id - b.id).at(-1)
const headRuns = (pull, runs) => runs.filter(run => run.head_sha === pull.head.sha)
const headTests = (pull, runs) =>
  newest(headRuns(pull, runs).filter(run => run.path === TESTS && run.event === "pull_request"))
const active = run => run.status !== "completed"
const none = reason => ({ action: "none", reason })
const attention = reason => ({ action: "attention", reason })

// Decides what a pr-pull PR needs from the runs on its head and the manual dispatches already made for it.
// A dropped event leaves no run behind, so only a head no attempt has judged is re-dispatched, and only once:
// the dispatch itself becomes the attempt the next sweep sees.
function classify({ pull, repository, published, runs, dispatches, now, sourceRecheck }) {
  const labels = new Set(pull.labels.map(label => label.name))
  const sourceFirst = labels.has("CI-first-bottle") && !labels.has("pr-pull")
  if ((!labels.has("pr-pull") && !sourceFirst) || labels.has("in progress") || pull.draft || pull.base.ref !== "main" ||
      pull.head.repo?.full_name !== repository || pull.user?.type === "Bot") {
    return none("not eligible for publication")
  }

  const onHead = headRuns(pull, runs)
  const tests = headTests(pull, runs)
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

  const workflow = sourceFirst || bottled || labels.has("CI-no-bottles") ? MERGE : PUBLISH
  const retries = dispatches.filter(run => run.path === workflow &&
    run.display_title === `${DISPATCH_TITLE[workflow]} #${pull.number}` && run.created_at >= tests.created_at)
  // formula-merge runs on every PR event and succeeds when it declines, so only a live one is evidence.
  const started = [...onHead.filter(run => workflow === MERGE
    ? run.path === MERGE && active(run)
    : run.path === PUBLISH && run.conclusion !== "skipped"), ...retries]
  // Neither workflow acts on a head whose CI has not finished: publish rejects it before changing
  // anything. An attempt that ended before then is not evidence about the green head.
  const premature = started.filter(run => !active(run) && run.updated_at < tests.updated_at)
  const attempts = started.filter(run => !premature.includes(run) &&
    !(sourceFirst && sourceRecheck && run.conclusion === 'success' && retries.length < 3))
  if (attempts.some(active)) return none(`${DISPATCH_TITLE[workflow]} is queued or running`)
  if (!attempts.length) {
    if (workflow === MERGE) {
      return { action: "dispatch", workflow: "formula-merge.yml", reason: "CI passed but formula-merge never merged the PR" }
    }
    const reason = premature.length
      ? `${DISPATCH_TITLE[PUBLISH]} run ${newest(premature).id} ended ${newest(premature).conclusion} before CI finished`
      : "pr-pull never started a publish run"
    return { action: "dispatch", workflow: "publish.yml", reason }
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

function sourceWindow(numbers, cursor) {
  if (numbers.length <= MAX_DISPATCHES) return numbers
  const start = numbers.findIndex(n => n > cursor)
  return Array.from({length: MAX_DISPATCHES}, (_, i) => numbers[(Math.max(0,start) + i) % numbers.length])
}

async function sweep(tools, { now = Date.now(), dryRun = false, cursor = 0, advance } = {}) {
  const { github, context, core } = tools
  const repo = context.repo
  const repository = `${repo.owner}/${repo.repo}`
  const pulls = (await github.paginate(github.rest.pulls.list, { ...repo, state: "open", base: "main", per_page: 100 }))
    .sort((a, b) => a.number - b.number)

  const candidates = []
  for (const pull of pulls.filter(pull => pull.labels.some(label => ["pr-pull", "CI-first-bottle"].includes(label.name)))) {
    const runs = await github.paginate(github.rest.actions.listWorkflowRunsForRepo, {
      ...repo, head_sha: pull.head.sha, per_page: 100,
    })
    const published = pull.labels.some(label => label.name === PUBLISHED_LABEL) &&
      await publishedHead(github, repo, pull.head.sha)
    candidates.push({ pull, runs, published })
  }

  // Only a dispatch made after a candidate head's CI began can be an attempt for it. Read every one
  // since the oldest such run: a single page would let the evidence scroll off and repeat a dispatch.
  const since = candidates.map(({ pull, runs }) => headTests(pull, runs)?.created_at).filter(Boolean).sort()[0]
  const dispatches = []
  for (const workflow of since ? [PUBLISH, MERGE] : []) {
    dispatches.push(...await github.paginate(github.rest.actions.listWorkflowRuns, {
      ...repo, workflow_id: workflow.split("/").at(-1), event: "workflow_dispatch", created: `>=${since}`, per_page: 100,
    }))
  }

  const results = []
  let dispatched = 0
  const sources = candidates.filter(({pull}) => pull.labels.some(({name}) => name === "CI-first-bottle"))
  const window = sourceWindow(sources.map(({pull}) => pull.number), cursor)
  const recheckWindow = new Set(window)
  for (const { pull, runs, published } of candidates) {
    // A deferred successful dispatch has no receipt. Wake it only when the controller's live
    // checks/review predicates pass, including withdrawal/dismissal or a non-test check clearing.
    let sourceRecheck = false
    if (recheckWindow.has(pull.number) &&
        !pull.draft && !pull.labels.some(({name}) => ["in progress", "CI-hold-published-head", "pr-pull"].includes(name))) {
      const tests = headTests(pull, runs)
      const previous = dispatches.filter(r => tests && r.created_at >= tests.created_at && r.path === MERGE &&
        r.display_title === `brew formula-merge #${pull.number}`)
      const last = newest(previous)
      if (last?.conclusion === "success" && previous.length < 3 && now - Date.parse(last.updated_at) >= GRACE_MS) {
        const {data} = await github.rest.actions.listWorkflowRunArtifacts({...repo, run_id: last.id, per_page: 1})
        if (data.total_count === 0) {
          const {execFileSync} = require("node:child_process")
          sourceRecheck = execFileSync("python3", [require("node:path").join(__dirname, "first-bottle.py"), "ready"], {
            env: {...process.env, PR: String(pull.number)}, encoding: "utf8", timeout: 30000,
          }).trim() === "true"
        }
      }
    }
    const result = classify({ pull, repository, published, runs, dispatches, now, sourceRecheck })
    results.push({ number: pull.number, ...result })
    const line = `#${pull.number}: ${result.reason}`
    if (result.action === "attention") core.warning(line)
    else if (result.action !== "dispatch") core.info(line)
    else if (dryRun || dispatched === MAX_DISPATCHES) core.notice(`${line}; ${result.workflow} not dispatched`)
    else {
      await github.rest.actions.createWorkflowDispatch({
        ...repo, workflow_id: result.workflow, ref: "main",
        // A swept head has never been published, so its upload must not run in repair mode.
        inputs: { pr_number: String(pull.number), ...(result.workflow === "publish.yml" && { repair: "false" }) },
      })
      dispatched += 1
      core.notice(`${line}; dispatched ${result.workflow}`)
    }
  }

  // rerun-starved-jobs acts on a run's completion event. When that event is dropped or its job gets no
  // runner, the starved run stays failed; the same policy and rerun budget decide here, past the grace period.
  // One listing finds the failed runs of every open head, so a PR costs nothing until its CI fails.
  const heads = new Map(pulls.filter(pull => pull.head.repo?.full_name === repository).map(pull => [pull.head.sha, pull]))
  const failed = (heads.size ? await github.paginate(github.rest.actions.listWorkflowRuns, {
    ...repo, workflow_id: "tests.yml", event: "pull_request", status: "failure",
    created: `>=${new Date(now - STARVED_CREATED_MS).toISOString()}`, per_page: 100,
  }) : []).filter(run => {
    const age = now - Date.parse(run.updated_at)
    return heads.has(run.head_sha) && run.run_attempt <= MAX_RERUN_ATTEMPT && age >= GRACE_MS && age < STARVED_WINDOW_MS
  }).sort((a, b) => a.id - b.id)
  // Most failed runs are real failures, examined again by every sweep until they leave the window.
  // Examine a bounded slice that advances with time, so a starved run is reached within a few sweeps.
  const first = Math.floor(now / ROTATION_MS) * MAX_DISPATCHES
  const examined = failed.length <= MAX_DISPATCHES ? failed
    : Array.from({ length: MAX_DISPATCHES }, (_, index) => failed[(first + index) % failed.length])
  for (const tests of examined) {
    const decision = await rerunStarvedRun(tools, tests, { dryRun })
    if (!decision.rerun) continue
    results.push({
      number: heads.get(tests.head_sha).number, action: "rerun",
      reason: `attempt ${tests.run_attempt} of CI run ${tests.id} never acquired a runner for: ${decision.starved.join(", ")}`,
    })
  }
  if (!dryRun && sources.length > MAX_DISPATCHES && advance) advance(window.at(-1))
  return results
}

module.exports = { DISPATCH_TITLE, GRACE_MS, classify, sourceWindow, sweep }
