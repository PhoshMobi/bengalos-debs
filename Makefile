SCRIPTS=\
  build-git-deb \
  $(wildcard kernel-builds/*.sh)
  $(NULL)

lint:
	shellcheck $(SCRIPTS)
