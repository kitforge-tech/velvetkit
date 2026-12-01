# frozen_string_literal: true

require "minitest/autorun"
require "open3"
require "velvetkit"

# .github/scripts/changed-checks.sh decides which CI checks a pull request
# runs. The required checks (lint, scan_ruby, test) are kept either way; this
# is what lets a change that can't affect them skip their work.
class Velvetkit::CiChangesTest < Minitest::Test
  SCRIPT = File.expand_path("../../.github/scripts/changed-checks.sh", __dir__)

  def decide(*files)
    out, status = Open3.capture2(SCRIPT, stdin_data: files.join("\n") + "\n")
    assert status.success?, "the script failed"
    out.lines.to_h { |line| line.strip.split("=", 2) }
  end

  def test_a_changelog_alone_runs_its_tests_and_the_site_but_not_lint_or_the_audit
    assert_equal({ "lint" => "false", "scan_ruby" => "false", "test" => "changelog", "site" => "true" },
                 decide("CHANGELOG.md", "site/config/lastmod.yml"))
  end

  def test_the_sitemap_dates_alone_run_only_the_site
    assert_equal({ "lint" => "false", "scan_ruby" => "false", "test" => "none", "site" => "true" },
                 decide("site/config/lastmod.yml"))
  end

  def test_notes_for_people_run_nothing
    assert_equal({ "lint" => "false", "scan_ruby" => "false", "test" => "none", "site" => "false" },
                 decide("AGENTS.md", "README.md", "examples/dashboard/README.md"))
  end

  def test_a_component_runs_everything_but_the_audit
    assert_equal({ "lint" => "true", "scan_ruby" => "false", "test" => "full", "site" => "true" },
                 decide("registry/app/components/ui/toast.rb", "CHANGELOG.md"))
  end

  def test_a_lockfile_runs_the_audit_and_everything_else
    assert_equal "true", decide("site/Gemfile.lock")["scan_ruby"]
    assert_equal "true", decide("Gemfile.lock")["scan_ruby"]
    assert_equal "true", decide("velvetkit.gemspec")["scan_ruby"]
  end

  def test_the_docs_sites_code_runs_the_audit_for_brakeman
    assert_equal "true", decide("site/app/controllers/docs_controller.rb")["scan_ruby"]
    assert_equal "false", decide("site/test/integration/helio_test.rb")["scan_ruby"]
  end

  def test_a_change_to_ci_itself_runs_everything
    assert_equal({ "lint" => "true", "scan_ruby" => "true", "test" => "full", "site" => "true" },
                 decide(".github/workflows/ci.yml"))
  end

  def test_an_unreadable_diff_runs_everything
    assert_equal({ "lint" => "true", "scan_ruby" => "false", "test" => "full", "site" => "true" }, decide(""))
  end
end
