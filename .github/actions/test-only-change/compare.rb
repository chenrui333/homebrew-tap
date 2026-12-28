# frozen_string_literal: true

require "date"
require "json"
require "ripper"

# Prints "true" when two versions of a formula, read as JSON from stdin, install the same package: their code
# is identical apart from comments, the class's own test, livecheck, deprecate!, disable! and pypi_packages
# statements, and the livecheck of its resources. The class's homepage, head and url may change too, if the url
# only names a new owner or repository for the same checksum, or for the same Git tag and revision.
# The formulae come from a pull request, so they are only parsed, never evaluated.
# It lives here because `brew generate-cask-ci-matrix` rejects a changed Ruby file elsewhere in the tap.
module TestOnlyChange
  IGNORED_BLOCKS = [:test, :livecheck].freeze
  # Only `brew update-python-resources` and `brew bump-formula-pr` read pypi_packages.
  IGNORED_CALLS = [:deprecate!, :disable!, :pypi_packages].freeze
  ADDRESS_CALLS = [:homepage, :head, :url].freeze
  # The host, the owner and repository, and the rest of the address of a repository or of a file in it.
  REPOSITORY_URL = %r{\Ahttps://(github\.com|gitlab\.com|codeberg\.org)/([\w.-]+/[\w.-]+?)((?:\.git)?|/.+)\z}
  # Homebrew could read the version from such an owner or repository instead of the rest of the URL.
  VERSION_LIKE = /\d\.\d|[_-]r\d/i
  LIVECHECK_CALLS = [:url, :regex, :strategy, :skip, :throttle, :formula, :cask].freeze
  LITERALS = [:LIST, :ZLIST, :HASH, :LIT, :SYM, :STR, :INTEGER, :REGX, :TRUE, :FALSE, :NIL].freeze
  # These comments change how Ruby or Sorbet reads the file.
  MAGIC_COMMENT = /coding|frozen_string_literal|typed|warn_indent|shareable/i

  class Doubt < StandardError; end

  module_function

  def statements(node)
    return [] if node.nil?
    return [node] if node.type != :BLOCK

    node.children.compact
  end

  # Arguments run when the formula is loaded, so only plain values are safe to ignore.
  def literal?(node)
    return true unless node.is_a?(RubyVM::AbstractSyntaxTree::Node)

    LITERALS.include?(node.type) && node.children.all? { |child| literal?(child) }
  end

  # A livecheck block runs when the formula is loaded too; only the block of its strategy waits for `brew livecheck`.
  def plain_livecheck?(scope)
    _, parameters, body = scope.children
    parameters.nil? && statements(body).all? do |node|
      call = node
      call = node.children.first if node.type == :ITER
      name, arguments = call.children
      [:FCALL, :VCALL].include?(call.type) && LIVECHECK_CALLS.include?(name) && literal?(arguments) &&
        (node.type != :ITER || name == :strategy)
    end
  end

  # The name of a statement that does not affect what is installed.
  def ignored_name(node)
    block = node.type == :ITER
    call = node
    call = node.children.first if block
    return if call.type != :FCALL

    name, arguments = call.children
    return if block && arguments
    return if !block && !literal?(arguments)
    return if name == :livecheck && !plain_livecheck?(node.children.last)

    allowed = IGNORED_CALLS + ADDRESS_CALLS
    allowed = IGNORED_BLOCKS if block
    name if allowed.include?(name)
  end

  # The class's own statements that do not affect what is installed, and the livechecks in its resources.
  def ignored_statements(class_body)
    statements(class_body).flat_map do |node|
      next [node] if ignored_name(node)
      next [] if node.type != :ITER

      call, block = node.children
      next [] if call.type != :FCALL || call.children.first != :resource

      statements(block.children.last).select { |child| ignored_name(child) == :livecheck }
    end
  end

  # Read from the parsed arguments: another argument can contain the text of a date.
  def disable_date(node)
    options = node.children[1]&.children&.first
    raise Doubt if options&.type != :HASH

    dates = options.children.first.children.compact.each_slice(2).filter_map do |key, value|
      value.children.first if key.children.first == :date && value.type == :STR
    end
    raise Doubt if dates.length != 1

    Date.iso8601(dates.first)
  end

  # Plain values of literal arguments.
  def value(node)
    return node unless node.is_a?(RubyVM::AbstractSyntaxTree::Node)

    [node.type, node.children.map { |child| value(child) }]
  end

  # The address and the options of each homepage, head and url statement, by the statement's name.
  def addresses(class_body)
    calls = statements(class_body).select { |node| ADDRESS_CALLS.include?(ignored_name(node)) }
    calls.group_by { |node| node.children.first }.transform_values do |nodes|
      nodes.map do |node|
        address, options, *rest = node.children[1]&.children&.compact
        raise Doubt if address&.type != :STR || rest.any?

        pairs = []
        pairs = options.children.first.children.compact if options
        [address.children.first, pairs.each_slice(2).to_h { |key, option| [key.children.first, value(option)] }]
      end
    end
  end

  # Whether the code reads an address, such as `stable.url`.
  def reads_address?(node)
    return false unless node.is_a?(RubyVM::AbstractSyntaxTree::Node)

    name = node.children.first if node.type == :VCALL
    name = node.children[1] if [:CALL, :QCALL].include?(node.type)
    ADDRESS_CALLS.include?(name) || node.children.any? { |child| reads_address?(child) }
  end

  # Whether both URLs differ only in the owner and repository.
  def moved?(base, head)
    old_url, new_url = [base, head].map { |url| url.match(REPOSITORY_URL) }
    return false if old_url.nil? || new_url.nil? || old_url[1] != new_url[1] || old_url[3] != new_url[3]

    [old_url[2], new_url[2]].none?(VERSION_LIKE)
  end

  # Linux downloads the source, so an unchanged checksum, or an unchanged tag and revision, proves that it is the
  # same. The caller has compared the checksum with the rest of the code.
  def same_source?(base, head)
    (old_url, old_options), (new_url, new_options), *others = [base, head].flat_map { |body| addresses(body)[:url] }
    return false if new_url.nil? || others.any? || old_options != new_options
    return false if [base, head].any? { |body| reads_address?(body) }
    return true if old_url == new_url
    return false unless moved?(old_url, new_url)
    return new_options.key?(:revision) if new_options.key?(:tag)

    !new_url.end_with?(".git") && statements(head).any? do |node|
      node.type == :FCALL && node.children.first == :sha256
    end
  end

  def class_body(source)
    root = RubyVM::AbstractSyntaxTree.parse(source)
    classes = statements(root.children.last).select { |node| node.type == :CLASS }
    raise Doubt if classes.length != 1

    classes.first.children.last.children.last
  end

  def ignored_lines(source)
    # Ruby reads CRLF as a newline, but the text after __END__ is found by line here.
    raise Doubt if source.include?("\r")

    lines = source.lines
    ignored_statements(class_body(source)).map do |node|
      range = (node.first_lineno..node.last_lineno)
      before = lines.fetch(range.begin - 1).byteslice(0, node.first_column)
      after = lines.fetch(range.end - 1).byteslice(node.last_column..)
      raise Doubt if before.match?(/\S/) || !after.match?(/\A\s*(#.*)?\Z/)

      # test-bot skips a formula that is disabled already.
      raise Doubt if ignored_name(node) == :disable! && disable_date(node) <= Date.today

      range
    end
  end

  # Tokens rather than text, so that a blank line or "#" inside a string or heredoc still counts.
  def package_code(source)
    ignored = ignored_lines(source)
    code = []
    Ripper.lex(source).each do |(line, column), type, text|
      next if ignored.any? { |range| range.cover?(line) }

      if [:on_ignored_nl, :on_nl].include?(type) || (type == :on_comment && !text.match?(MAGIC_COMMENT))
        code.pop if code.last&.first == :on_sp
        code << [:newline] if code.last != [:newline]
      elsif type != :on_sp || column.positive?
        code << [type, text]
      end
    end
    code.shift if code.first == [:newline]
    # Nothing after __END__ is a token; `patch :DATA` would apply it.
    code << source.split(/^__END__$/, 2)[1]
  end

  def same_package?(base, head)
    return false if package_code(base) != package_code(head)

    bodies = [base, head].map { |source| class_body(source) }
    addresses(bodies.first) == addresses(bodies.last) || same_source?(*bodies)
  rescue Doubt, SyntaxError
    false
  end
end

base, head = JSON.parse($stdin.read).values_at("base", "head")
puts TestOnlyChange.same_package?(base, head)
