// Prints the formulae whose next scheduled version bump should wait, as "<name><TAB><hours left>".
// About 30 formulae cause over 40% of the version bumps, some several times a day. A formula bumped at
// least FREQUENT_BUMPS times in WINDOW_DAYS days gets at most one scheduled bump per COOLDOWN_HOURS;
// the next one goes straight to the newest version. Others keep their pace, and a formula that slows
// down leaves the list by itself. Change the numbers here; COOLDOWN_HOURS = 0 turns the cooldown off.
const { execFileSync } = require("node:child_process")

const FREQUENT_BUMPS = 7
const WINDOW_DAYS = 14
const COOLDOWN_HOURS = 24

const HOUR = 60 * 60
// "<formula> <version>": bottle, revision and new-formula commits have other subjects.
const VERSION_BUMP = /^([^\s:]+) \S+$/

// log: one "<unix commit time> <subject>" per line; now: unix time in seconds.
function coolingDown(log, now) {
  const bumps = new Map()
  for (const line of log.split("\n")) {
    const [, time, subject] = line.match(/^(\d+) (.*)$/) ?? []
    const formula = subject?.match(VERSION_BUMP)?.[1]
    if (!formula || Number(time) <= now - WINDOW_DAYS * 24 * HOUR) continue
    // A fix on the same PR can repeat the bump subject without introducing a new release.
    if (!bumps.has(formula)) bumps.set(formula, new Map())
    const releases = bumps.get(formula)
    releases.set(subject, Math.min(releases.get(subject) ?? Infinity, Number(time)))
  }
  return [...bumps]
    .filter(([, releases]) => releases.size >= FREQUENT_BUMPS)
    .map(([formula, releases]) => [formula, Math.ceil(COOLDOWN_HOURS - (now - Math.max(...releases.values())) / HOUR)])
    .filter(([, hoursLeft]) => hoursLeft > 0)
}

if (require.main === module) {
  const log = execFileSync("git", ["-C", process.argv[2], "log", "origin/main", "--no-merges",
    `--since=${WINDOW_DAYS} days ago`, "--format=%ct %s", "--", "Formula"], { encoding: "utf8", maxBuffer: 2 ** 26 })
  for (const entry of coolingDown(log, Date.now() / 1000)) console.log(entry.join("\t"))
}

module.exports = { COOLDOWN_HOURS, FREQUENT_BUMPS, WINDOW_DAYS, coolingDown }
