const assert = require("node:assert/strict")
const { spawnSync } = require("node:child_process")
const { mkdtempSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

function summarize(t, log, status) {
  const cwd = mkdtempSync(join(tmpdir(), "style-drift-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  writeFileSync(join(cwd, "style.log"), log)
  const result = spawnSync("bash", [join(__dirname, "style-drift-summary.sh"), join(cwd, "style.log"), String(status)], {
    encoding: "utf8",
  })
  assert.equal(result.stderr, "")
  return { summary: result.stdout, result: result.status }
}

const OFFENSE = `Formula/a/alpha.rb:14:5: C: FormulaAudit/Text: Use \`bin/"alpha"\` instead of \`"#{bin}/alpha"\`.
    system "#{bin}/alpha", "--version"
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
`

test("counts offenses per cop and per file, most frequent first", (t) => {
  const { summary, result } = summarize(t, `==> Installing or updating 'rubocop' gem
\x1b[36mFormula/d/demo.rb\x1b[0m:2:8: \x1b[33mC\x1b[0m: \x1b[33m[Correctable] \x1b[0mStyle/StringLiterals: Prefer \x1b[33mdouble-quoted\x1b[0m strings.
  desc 'A demo: with a colon'
       ^^^^^^^^^^^^^^^^^^^^^^
\x1b[36mFormula/d/demo.rb\x1b[0m:2:9: \x1b[33mC\x1b[0m: \x1b[33m[Correctable] \x1b[0mFormulaAudit/Desc: Description shouldn't start with an article.
  desc 'A demo: with a colon'
        ^
Formula/a/alpha.rb:14:5: C: FormulaAudit/Text: Use \`bin/"alpha"\` instead of \`"#{bin}/alpha"\`.
    system "#{bin}/alpha", "--version"
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
Casks/z/zeta.rb:3:3: C: [Correctable] Style/StringLiterals: Prefer double-quoted strings unless you need single quotes.
  version '1.0'
          ^^^^^
::error file=Formula/d/demo.rb,line=2,col=2::Prefer double-quoted strings unless you need single quotes.

1205 files inspected, \x1b[31m4 offenses\x1b[0m detected, \x1b[33m3 offenses\x1b[0m autocorrectable
`, 1)

  assert.equal(result, 1)
  assert.ok(summary.endsWith([
    "### Offenses per cop",
    "",
    "| Cop | Offenses |",
    "| --- | ---: |",
    "| `Style/StringLiterals` | 2 |",
    "| `FormulaAudit/Desc` | 1 |",
    "| `FormulaAudit/Text` | 1 |",
    "",
    "### Offenses per file",
    "",
    "| File | Offenses |",
    "| --- | ---: |",
    "| `Formula/d/demo.rb` | 2 |",
    "| `Casks/z/zeta.rb` | 1 |",
    "| `Formula/a/alpha.rb` | 1 |",
    "",
  ].join("\n")), summary)
})

test("reports a clean tap", (t) => {
  const { summary, result } = summarize(t, "\n1205 files inspected, no offenses detected\n", 0)
  assert.equal(result, 0)
  assert.match(summary, /No `brew style` offenses/)
  assert.doesNotMatch(summary, /Offenses per/)
})

test("does not report a failed run without offenses as clean", (t) => {
  const { summary, result } = summarize(t, "Error: undefined method 'foo' for nil\n", 1)
  assert.equal(result, 2)
  assert.match(summary, /exited with status 1 without reporting an offense/)
  assert.doesNotMatch(summary, /No `brew style` offenses/)
})

test("does not pass off a RuboCop error as offenses", (t) => {
  const { summary, result } = summarize(t, `${OFFENSE}
1205 files inspected, \x1b[31m1 offense\x1b[0m detected

\x1b[31m1 error occurred:\x1b[0m
An error occurred while Cask/StanzaOrder cop was inspecting Casks/z/zeta.rb:3:3.
`, 1)
  assert.equal(result, 2)
  assert.match(summary, /\| `Formula\/a\/alpha.rb` \| 1 \|/)
  assert.match(summary, /also failed for a reason other than these offenses/)
})

test("does not pass off an interrupted inspection as offenses", (t) => {
  const { result } = summarize(t, `${OFFENSE}Error: Failure while executing; \`rubocop\` was terminated by uncaught signal KILL.\n`, 1)
  assert.equal(result, 2)
})
