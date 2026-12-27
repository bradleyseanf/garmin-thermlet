"""Restrict publication to reviewed branch builds and the repository owner."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def require(condition, message):
    if not condition:
        sys.exit(message)


def run(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True, timeout=90).strip()


def api(repo, path, *args):
    return json.loads(run("gh", "api", f"repos/{repo}/{path}", *args))


def authorize(repo):
    env = os.environ
    owner = repo.split("/")[0]
    require(env.get("GITHUB_REPOSITORY") == repo and env.get("GITHUB_REF") == "refs/heads/main"
            and env.get("GITHUB_ACTOR") == owner and env.get("GITHUB_TRIGGERING_ACTOR") == owner
            and env.get("GITHUB_EVENT_NAME") in ("workflow_dispatch", "push"),
            "Only the owner can release a main build.")
    sha = env["GITHUB_SHA"]
    require(re.fullmatch("[0-9a-f]{40}", sha) and run("git", "rev-parse", "HEAD") == sha,
            "Unexpected checkout.")
    return sha


def tagged(repo, tag):
    refs = api(repo, "git/matching-refs/tags/" + tag)
    return any(ref["ref"] == "refs/tags/" + tag for ref in refs)


def verify_builds(repo, workflow, sha, dev_only=False):
    for branch in (("dev",) if dev_only else ("dev", "main")):
        require(api(repo, f"git/ref/heads/{branch}")["object"]["sha"] == sha,
                f"The {branch} branch has changed.")
        path = f"actions/workflows/{workflow}.yml/runs?branch={branch}&head_sha={sha}&event=push&per_page=1"
        runs = api(repo, path)["workflow_runs"]
        require(runs and runs[0]["head_sha"] == sha and runs[0]["head_branch"] == branch,
                f"Missing {branch} build.")
        current = runs[0]
        if branch == "main" and os.environ.get("GITHUB_EVENT_NAME") == "push":
            # The build depends on every earlier check. Publication is its
            # downstream job in this same run, which cannot be complete yet.
            require(str(current["id"]) == os.environ.get("GITHUB_RUN_ID")
                    and str(current["run_attempt"]) == os.environ.get("GITHUB_RUN_ATTEMPT")
                    and current["event"] == "push", "Newer main run exists.")
            jobs = api(repo, f"actions/runs/{current['id']}/jobs?filter=latest&per_page=100")["jobs"]
            require(any(job["name"] == "build" and job["conclusion"] == "success"
                        and job["head_sha"] == sha for job in jobs), "Missing passing build job.")
        else:
            require(current["conclusion"] == "success", f"Wait for a successful push build on {branch}.")
