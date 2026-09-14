SCRIPTS=\
  build-git-deb \
  $(NULL)

lint:
	shellcheck $(SCRIPTS)
