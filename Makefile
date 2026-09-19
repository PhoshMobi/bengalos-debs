SCRIPTS=\
  build-git-deb \
  $(wildcard kernel-builds/*.sh)
  $(NULL)

PIPELINES=\
  .gitlab-ci.yml \
  kernel-builds.yml \
  .yamllint.yml \
  $(NULL)

lint: shell pipelines

shell:
	shellcheck $(SCRIPTS)

pipelines:
	yamllint $(PIPELINES)
