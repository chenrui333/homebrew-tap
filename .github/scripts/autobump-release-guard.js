// Refuses a bump to a version that upstream released before the one we have, such as a stray tag "141.0" after
// 0.169.0: livecheck only compares numbers. Such a formula would also never see the real next version again.
//
//   autobump-release-guard.js OLD.rb NEW.rb VERSION
//
// Prints a line and exits with 1 for a refused bump, and with 75 if upstream could not be asked. Without dates, a
// bump passes unless its first number jumps absurdly and upstream's latest release does not confirm it.
const fs = require("node:fs")
const { graphql } = require("./autobump-source-guard")

// Dates of releases made together can be minutes apart in the wrong order.
const TOLERANCE_MS = 60 * 60 * 1000
const ATTEMPTS = 3

// Where a formula gets its source: { registry, name, release }. A host that is not asked has no registry, and its
// whole address stands for the release.
function source(formula) {
  const [, address, options = ""] = formula.match(/^ +url "([^"]+)"((?:,\s*\w+:\s*"[^"]*")*)/m) ?? []
  if (!address) return null
  const other = { registry: null, name: null, release: address }
  const url = decodeURIComponent(address)
  const named = (registry, pattern) => {
    const [, name, release] = url.match(pattern) ?? []
    return name && { registry, name, release }
  }
  const repository = url.match(/^https:\/\/github\.com\/([\w.-]+\/[\w.-]+?)(?:\.git)?(?:\/(.*))?$/)
  if (repository) {
    const release = options.match(/tag:\s*"([^"]+)"/)?.[1] ??
      repository[2]?.match(/^(?:archive\/(?:refs\/tags\/)?(.+?)\.(?:tar\.\w+|zip|tgz)|releases\/download\/(.+)\/[^/]+)$/)?.slice(1).find(Boolean)
    return release ? { registry: "github", name: repository[1], release } : other
  }
  return named("npm", /^https:\/\/registry\.npmjs\.(?:org|com)\/((?:@[^/]+\/)?[^/]+)\/-\/[^/]*?-(\d[^/]*)\.tgz$/) ??
    named("pypi", /^https:\/\/files\.pythonhosted\.org\/.*\/([^/]+?)-(\d[^/-]*)\.(?:tar\.\w+|zip)$/) ??
    named("crates", /^https:\/\/static\.crates\.io\/crates\/([^/]+)\/\1-(\d[^/]*)\.crate$/) ?? other
}

async function getJson(url, headers = {}) {
  for (let attempt = 1; ; attempt += 1) {
    try {
      const response = await fetch(url, { headers: { "User-Agent": "chenrui333/homebrew-tap autobump", ...headers }, signal: AbortSignal.timeout(60 * 1000) })
      if (response.ok) return await response.json()
      if (response.status === 404) return null
      throw new Error(`HTTP ${response.status}`)
    } catch (error) {
      if (attempt === ATTEMPTS) throw new Error(`${url}: ${error.message}`)
      await new Promise(resolve => setTimeout(resolve, attempt * 5000))
    }
  }
}

const packageUrl = name => encodeURIComponent(name).replace("%40", "@")

// Returns { latest, dates: [[...], [...]] }: upstream's newest stable release, and for each release its dates by
// kind, with undefined for an unknown one.
const REGISTRIES = {
  async github(name, releases) {
    const [owner, repository] = name.split("/").map(part => JSON.stringify(part))
    const { data } = graphql(`query { repository(owner: ${owner}, name: ${repository}) {
      latestRelease { tagName }
      ${releases.map((release, index) => {
        const object = /^[0-9a-f]{40}$/.test(release) ? release : `refs/tags/${release}^{commit}`
        return `r${index}: release(tagName: ${JSON.stringify(release)}) { publishedAt }
          c${index}: object(expression: ${JSON.stringify(object)}) { ... on Commit { committedDate } }`
      }).join("\n")}
    } }`)
    const found = data.repository
    return { latest: found?.latestRelease?.tagName,
      dates: releases.map((_, index) => [found?.[`r${index}`]?.publishedAt, found?.[`c${index}`]?.committedDate]) }
  },
  async npm(name, releases) {
    const found = await getJson(`https://registry.npmjs.org/${packageUrl(name)}`)
    return { latest: found?.["dist-tags"]?.latest, dates: releases.map(release => [found?.time?.[release]]) }
  },
  async pypi(name, releases) {
    const found = await getJson(`https://pypi.org/pypi/${name}/json`)
    return { latest: found?.info.version,
      dates: releases.map(release => [found?.releases[release]?.find(file => file.packagetype === "sdist")?.upload_time_iso_8601]) }
  },
  async crates(name, releases) {
    const found = await getJson(`https://crates.io/api/v1/crates/${name}`)
    return { latest: found?.crate.max_stable_version,
      dates: releases.map(release => [found?.versions.find(({ num }) => num === release)?.created_at]) }
  },
}

// Returns why the bump is refused, or null.
function verdict(oldSource, newSource, version, { latest, dates }) {
  // Compare only dates of the same kind; one that is not older is enough to trust the release.
  const [oldDates, newDates] = dates.map(list => list.map(date => Date.parse(date)))
  const kinds = newDates.map((date, kind) => date - oldDates[kind]).filter(difference => !Number.isNaN(difference))
  const day = date => new Date(date).toISOString().slice(0, 10)
  if (kinds.length > 0 && kinds.every(difference => difference < -TOLERANCE_MS)) {
    const kind = newDates.findIndex((date, index) => !Number.isNaN(date - oldDates[index]))
    return `${newSource.release} is from ${day(newDates[kind])}, older than our ${oldSource.release} from ${day(oldDates[kind])}`
  }
  const prefix = newSource.release.slice(0, Math.max(newSource.release.indexOf(version), 0))
  const major = release => release?.startsWith(prefix) ? Number(release.slice(prefix.length).match(/^\d+/)?.[0] ?? NaN) : NaN
  if (major(newSource.release) > 10 * (major(oldSource.release) + 1) && !(major(latest) >= major(newSource.release))) {
    return `${version} is far from our ${major(oldSource.release)}.x, and upstream's latest release is ${latest ?? "unknown"}`
  }
  return null
}

async function check(oldFormula, newFormula, version, registries = REGISTRIES) {
  const [oldSource, newSource] = [oldFormula, newFormula].map(source)
  // After a move to another repository or registry there is nothing to compare.
  if (!oldSource || oldSource.registry !== newSource?.registry || oldSource.name !== newSource.name) return null
  const upstream = newSource.registry
    ? await registries[newSource.registry](newSource.name, [oldSource.release, newSource.release])
    : { latest: undefined, dates: [[], []] }
  return verdict(oldSource, newSource, version, upstream)
}

if (require.main === module) {
  const [oldFile, newFile, version] = process.argv.slice(2)
  check(fs.readFileSync(oldFile, "utf8"), fs.readFileSync(newFile, "utf8"), version).then(reason => {
    if (reason) console.log(reason)
    process.exitCode = reason ? 1 : 0
  }, error => {
    console.log(`could not read package metadata: ${error.message}`)
    process.exitCode = 75
  })
}

module.exports = { REGISTRIES, check, source, verdict }
