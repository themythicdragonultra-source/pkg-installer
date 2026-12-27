# Maintainer: themythicdragonultra-source
pkgname=pkg-installer
pkgver=1.0.2
pkgrel=1
pkgdesc="PKG is a smart layer above pacman,yay,flatpak and snap,written in python. It provides easier package installation and system updating from one single binary in '~/.local/bin'."
arch=('x86_64')
url="https://https://github.com/themythicdragonultra-source/pkg-installer"
license=('GPL-3.0')
conflicts=('pkg')
replaces=('pkg-installer <1.0.2')
depends=(
	'git'
	'base-devel'
	'sudo'
	'pacman>=7.1.0'
	'yay>=13.1.1-1'
	'snapd>=2.78-1'
	'flatpak>=1:1.18.6-1'
)
makedepends=('nuitka>=4.4.4-1')
sha256sums=('1e9d8bbb29289263b8bd83165d7887c9b1aa0f08456c2b16d35ff0ea03e60b48')
source=("https://github.com/themythicdragonultra-source/pkg-installer.git")
build() {
	python -m nuitka --onefile --unstripped --output-filename="$srcdir/pkg" "$srcdir/pkg.py" --remove-output
}
package() {
	install -Dm 755 "$srcdir/pkg" "$pkgdir/usr/bin/pkg"
}

