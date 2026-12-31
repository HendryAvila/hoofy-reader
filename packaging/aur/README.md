# AUR — `hoofy-reader-bin`

Prebuilt Arch Linux / Omarchy package for Hoofy Reader (`x86_64` and `aarch64`).
It installs the release archive under `/opt/hoofy-reader`, links
`/usr/bin/hoofy-reader`, installs the bundled `libpdfium.so` and
`libwgpu_native.so`, the desktop launcher and SVG icon, and registers the
`hoofy://` MIME handler.

## Install

```sh
yay -S hoofy-reader-bin
# or
paru -S hoofy-reader-bin
```

## Updating for a new release

1. Set `pkgver` in `PKGBUILD` (version without the leading `v`).
2. Download the release `SHA256SUMS.txt` and replace the `SKIP` values in
   `sha256sums_x86_64` and `sha256sums_aarch64` with the hashes for
   `hoofy-reader-<version>-linux-x86_64.tar.gz` and
   `hoofy-reader-<version>-linux-arm64.tar.gz`.
3. Regenerate the metadata template:

   ```sh
   makepkg --printsrcinfo > .SRCINFO
   ```

4. Build locally to verify, then push `PKGBUILD`, `.SRCINFO`,
   `hoofy-reader-bin.install`, and `hoofy-reader.xml` to the AUR repository:

   ```sh
   makepkg -si
   git add PKGBUILD .SRCINFO hoofy-reader-bin.install hoofy-reader.xml
   git commit -m "Update to <version>"
   git push aur master
   ```
