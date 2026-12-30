import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import release

SCRIPT = Path(release.__file__).resolve()
ENV = {
    **{k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "GITHUB_"))},
    "GIT_CONFIG_GLOBAL": os.devnull,
    "GIT_CONFIG_NOSYSTEM": "1",
    "GIT_AUTHOR_NAME": "Test",
    "GIT_AUTHOR_EMAIL": "test@example.com",
    "GIT_COMMITTER_NAME": "Test",
    "GIT_COMMITTER_EMAIL": "test@example.com",
}


class ParseTest(unittest.TestCase):
    def test_bump_levels(self):
        cases = {
            "feat: add budgets": release.MINOR,
            "feat(sms): read alerts": release.MINOR,
            "Fix: wrong total": release.PATCH,
            "perf: cache totals": release.PATCH,
            "feat!: drop old API": release.MAJOR,
            "refactor(db)!: move to Drift": release.MAJOR,
            "chore: migrate\n\nBREAKING CHANGE: old data is dropped": release.MAJOR,
            "fix: x\n\nBREAKING-CHANGE: y": release.MAJOR,
            "chore: tidy": release.NONE,
        }
        for message, level in cases.items():
            with self.subTest(message):
                self.assertEqual(release.parse_commit("abc", message)["bump"], level)

    def test_ignored_commits(self):
        for message in ("Update README.md", "wip: budgets", "chore(release): 1.2.3"):
            self.assertIsNone(release.parse_commit("abc", message))

    def test_bump(self):
        self.assertEqual(release.bump((1, 2, 3), release.PATCH), (1, 2, 4))
        self.assertEqual(release.bump((1, 2, 3), release.MINOR), (1, 3, 0))
        self.assertEqual(release.bump((1, 2, 3), release.MAJOR), (2, 0, 0))


class ReleaseTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir = Path(tmp.name)
        self.git("init", "-q", "-b", "main")
        self.set_version("1.0.0+1")
        (self.dir / "CHANGELOG.md").write_text("# Changelog")
        self.commit("feat: initial")
        self.git("tag", "v1.0.0")

    def git(self, *args):
        return subprocess.run(["git", *args], cwd=self.dir, env=ENV, check=True,
                              capture_output=True, text=True).stdout.strip()

    def commit(self, message):
        self.git("add", "-A")
        self.git("commit", "-q", "--allow-empty", "-m", message)

    def set_version(self, version):
        (self.dir / "pubspec.yaml").write_text(f"name: app\nversion: {version}\n\nenv:\n  version: 9.9.9\n")

    def version(self):
        return (self.dir / "pubspec.yaml").read_text().splitlines()[1].removeprefix("version: ")

    def run_release(self, apply=True):
        args = ["--apply"] if apply else []
        return subprocess.run([sys.executable, SCRIPT, *args], cwd=self.dir, env=ENV, check=True,
                              capture_output=True, text=True).stdout

    def test_release_after_merge(self):
        self.git("checkout", "-q", "-b", "dev")
        self.commit("feat(budget): add monthly budgets")
        self.commit("fix: wrong total")
        self.git("checkout", "-q", "main")
        self.git("merge", "-q", "--no-ff", "dev", "-m", "Merge dev")

        self.run_release()
        self.assertEqual(self.version(), "1.1.0+2")
        self.assertIn("  version: 9.9.9", (self.dir / "pubspec.yaml").read_text())
        self.assertEqual(self.git("describe", "--tags"), "v1.1.0")
        self.assertEqual(self.git("log", "-1", "--format=%s"), "chore(release): 1.1.0")

        self.assertIn("No releasable commits", self.run_release())

        self.commit("fix: another")
        self.run_release()
        self.assertEqual(self.version(), "1.1.1+3")
        log = (self.dir / "CHANGELOG.md").read_text()
        self.assertTrue(log.startswith("# Changelog\n\n## 1.1.1 "))
        self.assertLess(log.index("## 1.1.1"), log.index("## 1.1.0"))
        self.assertIn("- **budget:** add monthly budgets", log)
        self.assertNotIn("initial", log)

    def test_no_release_for_chores_or_preview(self):
        self.commit("chore: tidy")
        self.run_release()
        self.assertEqual(self.version(), "1.0.0+1")

        self.commit("fix: bug")
        self.assertIn("1.0.1+2", self.run_release(apply=False))
        self.assertEqual(self.version(), "1.0.0+1")
        self.assertEqual(self.git("tag"), "v1.0.0")

    def test_manual_overrides(self):
        self.set_version("1.0.0+20")
        self.commit("fix: bug")
        self.run_release()
        self.assertEqual(self.version(), "1.0.1+20")

        self.set_version("2.0.0+20")
        self.commit("chore: prepare 2.0")
        self.run_release()
        self.assertEqual(self.version(), "2.0.0+21")


if __name__ == "__main__":
    unittest.main()
