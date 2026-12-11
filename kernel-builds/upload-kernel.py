#!/usr/bin/python3
#
# Copyright (C) 2026 Phosh.mobi e.V.
#
# SPDX-License-Identifier: GPL-3.0-or-later

import argparse
import gitlab
import glob
import os
import sys
import shutil
import tempfile
import subprocess
import zipfile
from pathlib import Path

GITLAB_URL = "https://salsa.debian.org"
PROJECT_BASE = "BengalOS-team/pkgs/kernels"
JOBNAME = "build-bindeb"


def download_artifacts(project, tag):
    tmpdir = tempfile.TemporaryDirectory()
    tmp_path = Path(tmpdir.name)

    zip_path = tmp_path / "artifacts.zip"
    artifacts_dir = tmp_path / "artifacts"
    artifacts_dir.mkdir()

    with zip_path.open("wb") as f:
        try:
            project.artifacts.download(
                ref_name=tag,
                job=JOBNAME,
                streamed=True,
                action=f.write,
            )
        except gitlab.exceptions.GitlabGetError as e:
            if e.response_code == 404:
                print(f"Can't find artifact for tag {tag}")
                return None, None
            else:
                raise

    print("Unpacking artifacts…")
    with zipfile.ZipFile(zip_path) as z:
        z.extractall(artifacts_dir)

    # Keep tmpdir alive while the caller uses the files
    return tmpdir, artifacts_dir


def fixup_changes(artifacts_dir):
    g = f"{artifacts_dir}/*.changes"
    print(f"Looking for {g}")
    changes = glob.glob(g)
    if len(changes) != 1:
        print(f"Found multiple changes files: {changes}")
        sys.exit(1)

    changesfile = changes[0]
    with open(changesfile) as infile:
        with open(f"{changesfile}.tmp", "w") as outfile:
            for line in infile:
                if "libc" in line:
                    continue
                if "dbg" in line:
                    continue
                if "headers" in line:
                    continue
                outfile.write(line)
        # TODO: replace orig changes
    shutil.move(changesfile, f"{changesfile}.orig")
    shutil.move(f"{changesfile}.tmp", changesfile)

    return changesfile


def upload(changesfile, target):
    subprocess.call(
        ["dput", target, os.path.basename(changesfile)],
        cwd=os.path.dirname(changesfile),
    )


def main(argv):
    parser = argparse.ArgumentParser(
        os.path.basename(argv[0]), description="""Fetch a kernel and upload"""
    )
    parser.add_argument(
        "-D",
        "--dput-target",
        dest="target",
        default="bengalos",
        help="dput target",
        type=str,
    )
    parser.add_argument(
        "-d",
        "--device",
        dest="device",
        required=True,
        choices=["rk3399", "sc7280", "sdm670", "sdm845"],
        help="kernel device type",
    )
    parser.add_argument(
        "-t", "--tag", dest="tag", required=True, help="Tag to artifacts for", type=str
    )
    parser.add_argument(
        "-o",
        "--download-only",
        dest="download_only",
        action="store_true",
        help="Download artifacts only",
    )
    args = parser.parse_args(argv[1:])

    if not args.target:
        print("No upload target")
        return 1

    tag = args.tag if args.tag.startswith("bengalos/") else f"bengalos/{args.tag}"
    gl = gitlab.Gitlab(GITLAB_URL)  # , private_token=gitlab_token)
    url = f"{PROJECT_BASE}/linux-{args.device}"
    print(f"Feching {tag} from {GITLAB_URL}/{url}")
    project = gl.projects.get(url)
    tmpdir, artifacts_dir = download_artifacts(project, tag)
    if artifacts_dir is None:
        return 1

    if args.download_only:
        kernel = glob.glob(str(artifacts_dir / f"linux-image-*-{args.device}*.deb"))
        shutil.copy(kernel[0], ".")
        return 0

    changesfile = fixup_changes(artifacts_dir)
    upload(changesfile, args.target)

    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
