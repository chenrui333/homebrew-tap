# frozen_string_literal: true

# Runs `brew test-bot` with the given arguments, except that it does not run the formulae's own `brew test`,
# for which test-bot has no option. The formula is still built, bottled and checked for linkage as usual.
# tests.yml uses this on macOS after Linux passed the same tests. A test that was left out is never recorded
# as a step, so it cannot look like a passed one; it is named in the log, an annotation and the job summary.
# Homebrew's cask CI rejects Ruby files outside Casks, Formula, cmd and .github/actions.
# Usage: brew ruby -- .github/actions/test-bot-without-test/test-bot.rb <test-bot arguments>

require "dev-cmd/test-bot"
require "test_bot/formulae"

# Leaves out only the `brew test` step of test-bot's formula builds.
module SkipBrewTest
  def self.not_run = @not_run ||= []

  def test(*arguments, named_args: nil, **options, &block)
    return super if arguments.first(2) != ["brew", "test"]

    command = [*arguments, *named_args].join(" ")
    SkipBrewTest.not_run << command
    puts "==> NOT RUN: #{command}"
    puts "::notice title=Test not run on this runner::#{command} (Linux builds of this change passed it)"
  end
end
Homebrew::TestBot::Formulae.prepend(SkipBrewTest)

begin
  Homebrew::Cmd::TestBotCmd.new(ARGV.dup.freeze).run
ensure
  # tests.yml copies this file to the job summary, where test-bot alone would say "All steps passed."
  SkipBrewTest.not_run.each do |command|
    File.write("steps_output.txt", "\nNOT RUN here, passed on Linux: #{command}", mode: "a")
  end
end
exit 1 if Homebrew.failed?
