const assert = require("node:assert/strict")
const test = require("node:test")
const { COOLDOWN_HOURS, FREQUENT_BUMPS, WINDOW_DAYS, coolingDown } = require("./autobump-cooldown")

const HOUR = 60 * 60
const now = 1_800_000_000
const commit = (hoursAgo, subject) => `${now - hoursAgo * HOUR} ${subject}`
// The newest bump is `latest` hours old, the others follow a day apart.
const bumps = (name, count, latest) =>
  Array.from({ length: count }, (_, index) => commit(latest + 24 * index, `${name} 1.0.${count - index}`))

test("only a formula bumped unusually often waits, for a rolling day after its last bump", () => {
  const log = [...bumps("busy", FREQUENT_BUMPS, 5), ...bumps("normal", FREQUENT_BUMPS - 1, 5)].join("\n")
  assert.deepEqual(coolingDown(log, now), [["busy", COOLDOWN_HOURS - 5]])
})

test("the wait ends after the cooldown even if the formula stays frequent", () => {
  assert.deepEqual(coolingDown(bumps("busy", FREQUENT_BUMPS + 3, COOLDOWN_HOURS).join("\n"), now), [])
  assert.deepEqual(coolingDown(bumps("busy", FREQUENT_BUMPS + 3, COOLDOWN_HOURS - 0.1).join("\n"), now), [["busy", 1]])
})

test("repeated subjects neither trigger nor extend the cooldown", () => {
  const normal = bumps("normal", FREQUENT_BUMPS - 1, 5)
  const busy = bumps("busy", FREQUENT_BUMPS, 5)
  const log = [
    commit(1, `normal 1.0.${FREQUENT_BUMPS - 1}`),
    ...normal,
    ...busy,
    commit(1, `busy 1.0.${FREQUENT_BUMPS}`),
  ]
  assert.deepEqual(coolingDown(log.join("\n"), now), [["busy", COOLDOWN_HOURS - 5]])
})

test("bumps older than the window no longer count", () => {
  const log = [...bumps("slower", FREQUENT_BUMPS - 1, 1), commit(WINDOW_DAYS * 24, "slower 0.9.0")]
  assert.deepEqual(coolingDown(log.join("\n"), now), [])
})

test("bottle, revision, fix and new-formula commits are not version bumps", () => {
  const others = ["busy: update 1.0.6 bottle.", "busy: revision bump (icu4c 79)", "busy: fix test", "busy 1.0.0 (new formula)"]
  const log = [...bumps("busy", FREQUENT_BUMPS - 1, 1), ...others.map(subject => commit(1, subject))]
  assert.deepEqual(coolingDown(log.join("\n"), now), [])
  assert.deepEqual(coolingDown("", now), [])
})
