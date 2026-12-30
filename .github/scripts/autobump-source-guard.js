// Prints the formulae that autobump must not touch as "<name><TAB><reason>", because the GitHub repository in
// their url, head or livecheck changed hands: whoever holds the name decides what the next version contains.
//
// - The address leads to another owner. GitHub redirects after a transfer or a renamed account, until somebody
//   takes the old name. A new name with the same owner is fine.
// - The address leads to another repository than before. The workflow keeps the repository ids in the Actions
//   cache, so nobody has to maintain them. Without a recorded id, for example after a lost cache, a repository
//   is only trusted if it is older than its address in the tap.
//
//   autobump-source-guard.js IDS TAP [NAME...]     without names, check the whole tap
//
// With ACCEPT_NEW_SOURCE=true, record the current ids of the named formulae instead of comparing them.
const { execFileSync } = require("node:child_process")
const fs = require("node:fs")
const path = require("node:path")

const BATCH = 100
const ATTEMPTS = 3

// The "owner/repository" pairs that decide the next version. Resources stay pinned by their checksums.
function sources(formula) {
  const code = formula
    .replace(/^__END__$[^]*/m, "")
    .replace(/^\s*#.*$/gm, "")
    .replace(/^  (?:resource\b.*|test|patch) do$[^]*?^  end$/gm, "")
    .replace(/^  def (?!.*[\w?!)] = )[^]*?^  end$/gm, "")
  // The Go proxy writes "A" as "!a"; case does not matter to GitHub.
  const urls = code.replace(/(?<=proxy\.golang\.org\/)\S+/g, module => module.replaceAll("!", ""))
    .matchAll(/^\s*(?:url|head)\s*\(?\s*["']https?:\/\/(?:(?:www\.|raw\.)?github(?:usercontent)?\.com|api\.github\.com\/repos|codeload\.github\.com|proxy\.golang\.org\/github\.com)\/([\w.-]+)\/([\w.-]+)/gim)
  return [...new Set([...urls].map(([, owner, name]) => `${owner}/${name.replace(/\.git$/, "")}`))]
}

// Returns { "owner/repository": { databaseId, nameWithOwner, createdAt } }; null means that GitHub knows no such repository,
// and a missing entry that it did not answer for it.
function lookUp(addresses, query) {
  const found = {}
  for (let start = 0; start < addresses.length; start += BATCH) {
    const batch = addresses.slice(start, start + BATCH)
    const { data, errors = [] } = query(`query {${batch.map((address, index) => {
      const [owner, name] = address.split("/").map(part => JSON.stringify(part))
      return `r${index}: repository(owner: ${owner}, name: ${name}) { databaseId nameWithOwner createdAt }`
    }).join("\n")}}`)
    const unknown = new Set(errors.filter(({ type }) => type === "NOT_FOUND").map(error => error.path?.[0]))
    batch.forEach((address, index) => {
      const repository = data[`r${index}`]
      if (repository || unknown.has(`r${index}`)) found[address] = repository ?? null
    })
  }
  return found
}

// A repository that did not exist when it was recorded: whoever creates it later needs a check too.
const MISSING = 0

// formulae: { name: ["owner/repository", ...] }; ids: the recorded ids. addedAt(name, address): when the tap
// started to use the address, in milliseconds. Returns the blocked formulae, and the ids to record: a changed one
// keeps its old value until somebody accepts it.
function check(formulae, found, ids, { accept = false, addedAt = () => Infinity } = {}) {
  const blocked = []
  const recorded = {}
  for (const [name, addresses] of Object.entries(formulae)) {
    const reasons = []
    for (const address of addresses) {
      const key = address.toLowerCase()
      const known = ids[key]
      if (known !== undefined) recorded[key] ??= known
      if (!(address in found)) {
        reasons.push(`GitHub did not say who holds ${address}, so this run skips it`)
        continue
      }
      const repository = found[address]
      if (!repository) {
        recorded[key] ??= MISSING // no source, so no new version either
        continue
      }
      if (repository.nameWithOwner.toLowerCase().split("/")[0] !== key.split("/")[0]) {
        // Somebody can take the old name later; that repository has another id.
        recorded[key] ??= repository.databaseId
        reasons.push(`${address} moved to ${repository.nameWithOwner}: check the new owner, then update the address`)
        continue
      }
      const replaced = known === undefined ? Date.parse(repository.createdAt) > addedAt(name, address, Date.parse(repository.createdAt))
        : known !== repository.databaseId
      if (replaced && !accept) {
        recorded[key] ??= MISSING
        reasons.push(`${address} is another repository than before (id ${known || "unknown"}, now ` +
          `${repository.databaseId} from ${repository.createdAt}): check who holds it, then dispatch autobump for ` +
          "this formula with accept_new_source")
        continue
      }
      recorded[key] = repository.databaseId
    }
    if (reasons.length > 0) blocked.push([name, reasons.join("; ")])
  }
  return { blocked, recorded }
}

function graphql(query) {
  for (let attempt = 1; ; attempt += 1) {
    let output
    try {
      output = execFileSync("gh", ["api", "graphql", "-f", `query=${query}`],
        { encoding: "utf8", maxBuffer: 2 ** 26, stdio: ["ignore", "pipe", "pipe"] })
    } catch (error) {
      output = error.stdout // gh fails when one repository is missing, but prints the others
    }
    try {
      const response = JSON.parse(output)
      if (response.data) return response
    } catch {
      // an outage; try again
    }
    if (attempt === ATTEMPTS) throw new Error("GitHub did not return the repositories")
    Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, attempt * 10 * 1000)
  }
}

function readIds(file) {
  try {
    return JSON.parse(fs.readFileSync(file, "utf8"))
  } catch {
    console.error("::warning::The recorded repository ids are missing; only new repositories are suspicious in this run.")
    return {}
  }
}

// Reads the history once for all formulae, and again only for one that is older than its repository: its address
// can be newer than the formula.
function addressDates(tap) {
  const log = (...args) => execFileSync("git", ["-C", tap, "log", "--format=%ct", ...args],
    { encoding: "utf8", maxBuffer: 2 ** 28 })
  let added
  return (name, address, created) => {
    if (!added) {
      added = {}
      let time
      for (const line of log("--diff-filter=A", "--name-only", "--no-renames", "--", "Formula").split("\n")) {
        if (/^\d+$/.test(line)) time = Number(line) * 1000
        else if (line) added[path.basename(line, ".rb")] = time // the log ends with the oldest commit
      }
    }
    if (!(name in added)) return Infinity // not committed yet
    if (added[name] >= created) return added[name]
    const dates = log("-S", address, "-i", "--", `:(glob)Formula/**/${name}.rb`).trim().split("\n")
    return Number(dates.at(-1)) * 1000
  }
}

if (require.main === module) {
  const [file, tap, ...requested] = process.argv.slice(2)
  const names = new Set(requested.map(name => name.split("/").at(-1)))
  const formulae = {}
  for (const entry of fs.readdirSync(path.join(tap, "Formula"), { recursive: true })) {
    const name = path.basename(entry, ".rb")
    if (!entry.endsWith(".rb") || (names.size > 0 && !names.has(name))) continue
    formulae[name] = sources(fs.readFileSync(path.join(tap, "Formula", entry), "utf8"))
  }
  // Homebrew would follow a renamed formula to one that was not checked.
  const unknown = [...names].filter(name => !(name in formulae))
  const ids = readIds(file)
  const found = lookUp([...new Set(Object.values(formulae).flat())], graphql)
  const accept = names.size > 0 && process.env.ACCEPT_NEW_SOURCE === "true"
  const { blocked, recorded } = check(formulae, found, ids, { accept, addedAt: addressDates(tap) })
  // A full check also forgets the addresses that no formula uses any more.
  fs.writeFileSync(file, JSON.stringify(names.size > 0 ? { ...ids, ...recorded } : recorded))
  for (const name of unknown) blocked.push([name, "no formula file has this name; use its current name"])
  for (const entry of blocked) console.log(entry.join("\t"))
}

module.exports = { check, graphql, lookUp, sources }
