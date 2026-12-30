#!/usr/bin/env python3
"""Cut a semver release from the Conventional Commits since the last tag.

With --apply, updates `version` in pubspec.yaml, prepends an entry to
CHANGELOG.md, then commits and tags the result. Pushing is left to the caller.

    python3 .github/scripts/release.py           # preview only
    python3 .github/scripts/release.py --apply   # write, commit and tag
"""

import argparse
import datetime
import os
import re
import subprocess
import sys
from pathlib import Path

PUBSPEC = Path("pubspec.yaml")
CHANGELOG = Path("CHANGELOG.md")

HEADER_RE = re.compile(r"^(?P<type>[A-Za-z]+)(?:\((?P<scope>[^()]*)\))?(?P<bang>!)?: +(?P<desc>\S.*)$")
BREAKING_RE = re.compile(r"^BREAKING[ -]CHANGE: *(?P<desc>.*)$", re.MULTILINE)
TAG_RE = re.compile(r"^v(\d+)\.(\d+)\.(\d+)$")
VERSION_RE = re.compile(
    r"^version:[ \t]*(?P<q>['\"]?)(?P<semver>\d+\.\d+\.\d+)(?:\+(?P<build>\d+))?(?P=q)[ \t]*$",
    re.MULTILINE,
)

NONE, PATCH, MINOR, MAJOR = range(4)
BUMPS = {"feat": MINOR, "fix": PATCH, "perf": PATCH}
SECTIONS = [
    ("breaking", "Breaking changes"),
    ("feat", "Features"),
    ("fix", "Bug fixes"),
    ("perf", "Performance"),
    ("other", "Other changes"),
]
OTHER_TYPES = {"build", "chore", "ci", "docs", "refactor", "revert", "style", "test"}


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def parse_semver(text):
    return tuple(int(part) for part in text.split("."))


def fmt(version):
    return ".".join(map(str, version))


def parse_pubspec(text):
    match = VERSION_RE.search(text)
    if not match:
        sys.exit("pubspec.yaml needs a top-level `version: X.Y.Z+N` line.")
    build = int(match["build"]) if match["build"] else 0
    return parse_semver(match["semver"]), build


def parse_commit(sha, message):
    """Return a dict describing a Conventional Commit, or None."""
    subject, _, body = message.strip().partition("\n")
    header = HEADER_RE.match(subject.strip())
    if not header:
        return None
    kind = header["type"].lower()
    footer = BREAKING_RE.search(body)
    breaking = bool(header["bang"] or footer)
    if not breaking and kind not in BUMPS and kind not in OTHER_TYPES:
        return None
    if kind == "chore" and header["scope"] == "release":
        return None

    desc = header["desc"].strip()
    if footer and footer["desc"].strip() and footer["desc"].strip() != desc:
        desc = f"{desc} ({footer['desc'].strip()})"
    return {
        "sha": sha,
        "scope": header["scope"],
        "desc": desc,
        "bump": MAJOR if breaking else BUMPS.get(kind, NONE),
        "section": "breaking" if breaking else kind if kind in BUMPS else "other",
    }


def bump(version, level):
    major, minor, patch = version
    if level == MAJOR:
        return (major + 1, 0, 0)
    if level == MINOR:
        return (major, minor + 1, 0)
    if level == PATCH:
        return (major, minor, patch + 1)
    return None


def latest_release():
    versions = [tuple(map(int, m.groups())) for t in git("tag", "--list").split() if (m := TAG_RE.match(t))]
    return max(versions, default=None)


def commits_since(tag):
    rev = f"{tag}..HEAD" if tag else "HEAD"
    log = git("log", "--no-merges", "--format=%H%x1f%B%x1e", rev)
    commits = []
    for record in log.split("\x1e"):
        sha, sep, message = record.strip().partition("\x1f")
        if sep and (commit := parse_commit(sha, message)):
            commits.append(commit)
    return commits


def next_version(last, current, commits):
    """Pick the next (version, build), or None when nothing needs releasing."""
    version, build = current
    if last is None:
        return version, max(build, 1)

    level = max((c["bump"] for c in commits), default=NONE)
    computed = bump(last, level)
    # A higher version set by hand in pubspec.yaml wins over a smaller computed one.
    candidates = [v for v in (computed, version) if v and v > last]
    if not candidates:
        return None

    try:
        _, last_build = parse_pubspec(git("show", f"v{fmt(last)}:pubspec.yaml"))
    except (subprocess.CalledProcessError, SystemExit):
        last_build = build
    # Keep a build number raised by hand; otherwise always move forward.
    return max(candidates), build if build > last_build else last_build + 1


def render(version, commits, date, repo_url=None):
    lines = [f"## {fmt(version)} ({date})", ""]
    for key, title in SECTIONS:
        entries, seen = [], set()
        for c in commits:
            if c["section"] != key or (c["scope"], c["desc"]) in seen:
                continue
            seen.add((c["scope"], c["desc"]))
            scope = f"**{c['scope']}:** " if c["scope"] else ""
            short = c["sha"][:7]
            ref = f"[{short}]({repo_url}/commit/{c['sha']})" if repo_url else short
            entries.append(f"- {scope}{c['desc']} ({ref})")
        if entries:
            lines += [f"### {title}", "", *entries, ""]
    if len(lines) == 2:
        lines += ["Maintenance release.", ""]
    return "\n".join(lines)


def prepend(changelog, entry):
    changelog = changelog.strip() or "# Changelog"
    match = re.search(r"^## ", changelog, re.MULTILINE)
    head = (changelog[: match.start()] if match else changelog).strip()
    tail = changelog[match.start():] if match else ""
    return "\n\n".join(part for part in (head, entry.strip(), tail) if part) + "\n"


def set_output(**values):
    if path := os.environ.get("GITHUB_OUTPUT"):
        with open(path, "a") as out:
            out.writelines(f"{k}={v}\n" for k, v in values.items())


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--apply", action="store_true", help="write the files, commit and tag")
    parser.add_argument("--notes", help="also write this release's notes to the given file")
    args = parser.parse_args()

    pubspec = PUBSPEC.read_text()
    current = parse_pubspec(pubspec)
    last = latest_release()
    commits = commits_since(f"v{fmt(last)}" if last else None)
    release = next_version(last, current, commits)

    if not release:
        print(f"No releasable commits since v{fmt(last)}.")
        set_output(released="false")
        return

    version, build = release
    full = f"{fmt(version)}+{build}"
    repo = os.environ.get("GITHUB_REPOSITORY")
    server = os.environ.get("GITHUB_SERVER_URL", "https://github.com")
    date = datetime.datetime.now(datetime.timezone.utc).date().isoformat()
    entry = render(version, commits, date, f"{server}/{repo}" if repo else None)

    print(f"{fmt(current[0])}+{current[1]} -> {full}\n\n{entry}")
    if not args.apply:
        return

    PUBSPEC.write_text(VERSION_RE.sub(f"version: {full}", pubspec, count=1))
    CHANGELOG.write_text(prepend(CHANGELOG.read_text() if CHANGELOG.exists() else "", entry))
    if args.notes:
        Path(args.notes).write_text(entry.partition("\n")[2].strip() + "\n")

    git("add", str(PUBSPEC), str(CHANGELOG))
    git("commit", "-m", f"chore(release): {fmt(version)}", "--", str(PUBSPEC), str(CHANGELOG))
    git("tag", "-a", f"v{fmt(version)}", "-m", f"v{fmt(version)}")
    set_output(released="true", tag=f"v{fmt(version)}")


if __name__ == "__main__":
    main()
