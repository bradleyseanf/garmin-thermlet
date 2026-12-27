"""Run without credentials or a network connection."""
import os
import unittest
from unittest.mock import patch

import release_gate as gate


class ReleaseChecks(unittest.TestCase):
    def setUp(self):
        self.repo = "owner/example"
        self.sha = "a" * 40
        self.run = {"head_sha": self.sha, "id": 501, "event": "push", "run_attempt": 2}
        self.env = {"GITHUB_REPOSITORY": self.repo, "GITHUB_REF": "refs/heads/main",
                    "GITHUB_ACTOR": "owner", "GITHUB_TRIGGERING_ACTOR": "owner", "GITHUB_SHA": self.sha,
                    "GITHUB_EVENT_NAME": "push", "GITHUB_RUN_ID": "501", "GITHUB_RUN_ATTEMPT": "2"}
        self.job = {"name": "build", "head_sha": self.sha, "conclusion": "success"}
        self.main = self.sha
        self.dev = self.sha

    def reply(self, repo, path):
        self.assertEqual(repo, self.repo)
        if path.startswith("git/ref/heads/"):
            return {"object": {"sha": getattr(self, path.split("/")[-1])}}
        if path.startswith("actions/workflows/"):
            branch = "dev" if "branch=dev&" in path else "main"
            return {"workflow_runs": [dict(self.run, head_branch=branch,
                                            conclusion="success" if branch == "dev" else None)]}
        if path.startswith("actions/runs/501/jobs?"):
            return {"jobs": [self.job]}
        raise AssertionError("Unexpected call " + path)

    def check(self):
        with patch.dict(os.environ, self.env, clear=True), patch.object(gate, "api", self.reply), \
                patch.object(gate, "run", return_value=self.sha):
            sha = gate.authorize(self.repo)
            gate.verify_builds(self.repo, "test", sha)

    def test_completed_build_for_same_commit(self):
        self.check()

    def test_other_actors_events_and_refs(self):
        for name, value in (("GITHUB_REPOSITORY", "fork/example"), ("GITHUB_ACTOR", "someone"),
                            ("GITHUB_TRIGGERING_ACTOR", "someone"), ("GITHUB_REF", "refs/heads/dev"),
                            ("GITHUB_EVENT_NAME", "pull_request"), ("GITHUB_RUN_ATTEMPT", "1"),
                            ("GITHUB_RUN_ID", "500"), ("GITHUB_SHA", "b" * 40)):
            with self.subTest(name=name), patch.dict(self.env, {name: value}), self.assertRaises(SystemExit):
                self.check()

    def test_incomplete_main_or_changed_branch(self):
        for branch in ("dev", "main"):
            with patch.object(self, branch, "b" * 40), self.assertRaises(SystemExit):
                self.check()
        for status in ("skipped", "failure", None):
            with patch.dict(self.job, {"conclusion": status}), self.assertRaises(SystemExit):
                self.check()
        with patch.dict(self.env, {"GITHUB_EVENT_NAME": "workflow_dispatch"}), self.assertRaises(SystemExit):
            self.check()


if __name__ == "__main__":
    unittest.main()
