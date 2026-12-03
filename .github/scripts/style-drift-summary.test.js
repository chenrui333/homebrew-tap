const assert = require("node:assert/strict")
const { execFileSync } = require("node:child_process")
const { mkdtempSync, rmSync, writeFileSync } = require("node:fs")
const { tmpdir } = require("node:os")
const { join } = require("node:path")
const test = require("node:test")

function summarize(t, log, status) {
  const cwd = mkdtempSync(join(tmpdir(), "style-drift-"))
  t.after(() => rmSync(cwd, { recursive: true, force: true }))
  writeFileSync(join(cwd, "style.log"), log)
  return execFileSync("bash", [join(__dirname, "style-drift-summary.sh"), join(cwd, "style.log"), String(status)], {
    encoding: "utf8",
  })
}

test("counts offenses per cop and per file, most frequent first", (t) => {
  const summary = summarize(t, `==> Installing or updating 'rubocop' gem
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
  const summary = summarize(t, "\n1205 files inspected, no offenses detected\n", 0)
  assert.match(summary, /No `brew style` offenses/)
  assert.doesNotMatch(summary, /Offenses per/)
})

test("does not report a failed run without offenses as clean", (t) => {
  const summary = summarize(t, "Error: undefined method 'foo' for nil\n", 1)
  assert.match(summary, /exited with status 1 without reporting an offense/)
  assert.doesNotMatch(summary, /No `brew style` offenses/)
})
