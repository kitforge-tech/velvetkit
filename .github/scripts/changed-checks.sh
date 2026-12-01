#!/usr/bin/env bash
# Which of CI's checks a pull request can affect, from the files it changes.
#
#   git diff --name-only "$BASE...$HEAD" | .github/scripts/changed-checks.sh
#
# Prints lint=, scan_ruby=, test= (full, changelog or none) and site=, as
# GitHub's step outputs. Anything not named below runs everything.
set -euo pipefail

files=$(cat)

# Is there a changed file that doesn't match this pattern? An empty change
# counts, so that a diff that couldn't be read runs everything.
other_than() { printf '%s\n' "$files" | grep -Evq "$1"; }
any_of() { printf '%s\n' "$files" | grep -Eq "$1"; }

# Notes for people and agents, which nothing here reads.
notes='^(README|AGENTS|CLAUDE)\.md$|^examples/.*\.md$|^\.claude/'
# Written by a task from git history, and read by the site's tests alone.
dates='^site/config/lastmod\.yml$'
changelog='^CHANGELOG\.md$'
# The gems, and the docs site's code for Brakeman.
audited='(^|/)Gemfile(\.lock)?$|\.gemspec$|bundler-audit\.yml$|^site/(app|config|lib|db)/|^\.github/|^\.ruby-version$|^\.tool-versions$'

# Rubocop reads Ruby, not Markdown or the sitemap's dates.
if other_than "$notes|$dates|$changelog"; then echo "lint=true"; else echo "lint=false"; fi

# The dates file is under site/config but isn't code.
if printf '%s\n' "$files" | grep -Ev "$dates" | grep -Eq "$audited"; then echo "scan_ruby=true"; else echo "scan_ruby=false"; fi

# The gem's tests check CHANGELOG.md's format, so a change to it alone runs
# those, on one Ruby, not the whole suite on three.
if other_than "$notes|$dates|$changelog"; then echo "test=full"
elif any_of "$changelog"; then echo "test=changelog"
else echo "test=none"; fi

# The site reads the changelog for its release notes and the dates for its sitemap.
if other_than "$notes"; then echo "site=true"; else echo "site=false"; fi
