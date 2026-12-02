# Packaging Guidelines

## Forking a package from Debian

For forked packages we usually

- Fork from the Debian packaging on salsa
- Change the packaging branch to `packaging/<dist>`
- Adjust `gbp.conf` to match that
- Adjust `debian/salsa-ci.yml` for that

The upstream and pristine-tar branches are taken verbatim.

### Version numbers

If you make a change for BengalOS, the resulting package version must
be 2.1-2bengalos1. The Bengalos revision is incremented with every
change, so the next version would be 2.1-2bengalos2. This is also true
for 3.0 (native) packages that don't have a Debian revision so
e.g. 2.1 turns into 2.1bengalos1.

```sh
gbp dch -R --local=bengalos
```

should do the right thing.

As BengalOS is a rolling release we usually only update the changelog
after importing a new version from Debian. However it is also fine to
update the changelog once you made changes to the BengalOS specific
modifications. This makes it a bit easier to spot if the changes are
included in the image.

### Updating from Debian

We update packages by rebasing our patches and then creating a fake
merge commit to `packaging/<dist>`. This allows for a fast-forward
history without having to worry about any merge conflicts. See
`packaging/update-bengalos-tree`.

## BengalOS only packages

Native packages are packaged on `main`. Keep the number of BengalOS
specific packages a low as possible. Everything that can go into
Debian should.
