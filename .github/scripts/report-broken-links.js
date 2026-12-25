// Turns a lychee JSON report into the link-checker verdict. Without a base commit every broken link
// fails. A pull request passes its base, and a web link that is already in the base tree is then only
// reported: the PR did not break it, and scheduled and main runs keep failing on it.
const { spawnSync } = require("node:child_process")
const { appendFileSync, readFileSync } = require("node:fs")

const escapeRegExp = text => text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")

function brokenLinks(report) {
  return [report.error_map, report.timeout_map].flatMap(map => Object.entries(map ?? {}))
    .flatMap(([file, links]) => links.map(link => ({
      file,
      line: link.span?.line ?? 1,
      // Files contain the URL as written, not the one lychee.toml remaps it to.
      url: link.remap?.original.url ?? link.url,
      reason: link.status.text,
    })))
}

// Whether the base tree contains exactly this web link. The whole tree counts: a generated report repeats
// homepages that main already has in its formulae. Anything but a web link is never inherited: a missing
// local file, or the "error:" lychee puts in place of a link it cannot parse.
function inTree(url, base) {
  if (!/^https?:\/\//.test(url)) return false
  // lychee writes https://host as https://host/; any other trailing slash is part of the link.
  const { origin, href } = new URL(url)
  const [text, slash] = href === `${origin}/` ? [url.replace(/\/$/, ""), "/?"] : [url, ""]
  const { status, stdout, stderr } = spawnSync(
    "git", ["grep", "-hIF", "-e", text, base], { encoding: "utf8", maxBuffer: 1 << 28 },
  )
  if (status !== 0 && status !== 1) throw new Error(`git grep in ${base} failed: ${stderr}`)
  // Skip longer links that start with this one or embed it, as web.archive.org links do.
  const inUrl = "[\\p{L}\\p{N}_/?#%&=+@~$*(-]"
  return new RegExp(`(?<![^\\s"'\`<>()[{|])${escapeRegExp(text)}${slash}(?!${inUrl}|[.,:;!)']+${inUrl})`, "mu").test(stdout)
}

function main(reportPath, exitCode, base) {
  // lychee exits 2 for broken links; anything else that is not 0 means it did not finish checking.
  if (exitCode !== "0" && exitCode !== "2") throw new Error(`lychee exited ${exitCode || "without a status"}`)
  const report = JSON.parse(readFileSync(reportPath, "utf8"))
  if (!report.total) throw new Error("lychee found no links; check its inputs")
  const broken = brokenLinks(report)
  if (exitCode === "2" && !broken.length) throw new Error("lychee failed without naming a broken link")
  const counted = (report.errors ?? 0) + (report.timeouts ?? 0)
  if (counted > broken.length) throw new Error(`lychee counted ${counted} broken links but listed ${broken.length}`)

  const known = new Map()
  for (const { url } of broken) if (!known.has(url)) known.set(url, Boolean(base) && inTree(url, base))
  const introduced = broken.filter(({ url }) => !known.get(url))
  const existing = broken.filter(({ url }) => known.get(url))
  for (const [level, links] of [["error", introduced], ["warning", existing]]) {
    for (const { file, line, url, reason } of links) console.log(`::${level} file=${file},line=${line}::${url}: ${reason}`)
  }
  const section = (title, links) => links.length
    ? [`## ${title}`, "", ...links.map(({ file, line, url, reason }) => `- <${url}> (${file}:${line}): ${reason}`), ""] : []
  const summary = [
    ...section("Broken links", introduced), ...section("Broken links already on the base branch", existing),
    `${report.total} links checked, ${introduced.length} failing, ${existing.length} already broken on the base branch.`, "",
  ].join("\n")
  console.log(summary)
  if (process.env.GITHUB_STEP_SUMMARY) appendFileSync(process.env.GITHUB_STEP_SUMMARY, summary)
  return introduced.length ? 1 : 0
}

process.exitCode = main(process.argv[2], process.env.LYCHEE_EXIT_CODE, process.env.BASE_REF)
