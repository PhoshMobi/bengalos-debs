SCRIPTS=\
  build-git-deb \
  packaging/update-bengalos-tree \
  $(wildcard kernel-builds/*.sh)
  $(NULL)

PIPELINES=\
  .gitlab-ci.yml \
  kernel-builds.yml \
  salsa-ci/bengalos-vars.yml \
  .yamllint.yml \
  $(NULL)

PY_SCRIPTS=\
  kernel-builds/upload-kernel.py
  $(NULL)

lint: shell pipelines pylint

shell:
	shellcheck $(SCRIPTS)

pylint:
	black --check $(PY_SCRIPTS)
	flake8 $(PY_SCRIPTS)

pipelines:
	yamllint $(PIPELINES)

