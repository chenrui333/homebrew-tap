// Remembers bumps that need a person, so that a run every two hours does not repeat them. A formula is tried
// again after RETRY_HOURS, as soon as its file changes, or when somebody requests it. The workflow keeps the
// file in the Actions cache; if the cache is lost, the next run only repeats the attempts.
//
//   autobump-rejections.js list FILE TAP                       "<name><TAB><reason>" for each waiting formula
//   autobump-rejections.js add FILE TAP NAME KIND REASON       record a failed attempt
const { execFileSync } = require("node:child_process")
const fs = require("node:fs")

const RETRY_HOURS = 24
const HOUR = 60 * 60 * 1000
// Everything else can succeed at the next run without a change: an outage, a late upload or a concurrent push.
const PERSISTENT = new Set(["python-resources", "python-resolution", "manual-resources", "manual-update",
  "missing-sdist", "implausible-release", "candidate-error"])

// blobs: { name: blob SHA of the formula on main }; now: milliseconds.
function waiting(records, blobs, now) {
  return Object.entries(records)
    .filter(([name, { blob, tried }]) => blobs[name] === blob && now - tried < RETRY_HOURS * HOUR)
    .map(([name, { kind, reason, since, tried }]) => {
      const hours = Math.ceil(RETRY_HOURS - (now - tried) / HOUR)
      return [name, `${kind} since ${new Date(since).toISOString().slice(0, 10)}, next try in ${hours}h: ${reason}`]
    })
}

function reject(records, blobs, now, name, kind, reason) {
  // Drop entries whose formula changed or that a later attempt did not confirm.
  const kept = Object.fromEntries(Object.entries(records)
    .filter(([key, { blob, tried }]) => blobs[key] === blob && now - tried < 7 * RETRY_HOURS * HOUR))
  if (!PERSISTENT.has(kind)) return kept
  const since = kept[name]?.kind === kind ? kept[name].since : now
  return { ...kept, [name]: { blob: blobs[name], kind, reason: reason.replace(/\s+/g, " ").slice(0, 300), since, tried: now } }
}

function readRecords(file) {
  try {
    return JSON.parse(fs.readFileSync(file, "utf8"))
  } catch {
    return {} // the first run, or a lost cache
  }
}

if (require.main === module) {
  const [command, file, tap, ...rest] = process.argv.slice(2)
  const tree = execFileSync("git", ["-C", tap, "ls-tree", "-r", "origin/main", "Formula"],
    { encoding: "utf8", maxBuffer: 2 ** 26 })
  const blobs = Object.fromEntries([...tree.matchAll(/^\d+ blob (\w+)\t.*\/(.+)\.rb$/gm)].map(([, blob, name]) => [name, blob]))
  const records = readRecords(file)
  if (command === "list") {
    for (const entry of waiting(records, blobs, Date.now())) console.log(entry.join("\t"))
  } else {
    fs.writeFileSync(file, JSON.stringify(reject(records, blobs, Date.now(), ...rest)))
  }
}

module.exports = { RETRY_HOURS, reject, waiting }
