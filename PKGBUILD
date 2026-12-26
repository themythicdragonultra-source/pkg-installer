# Maintainer: themythicdragonultra-source
pkgname=pkg-installer
pkgver=1.0.0
pkgrel=1
pkgdesc="PKG is a smart layer above pacman,yay,flatpak and snap,written in python. It provides easier package installation and system updating from one single binary in '~/.local/bin'."
arch=('x86_64')
url="https://https://github.com/themythicdragonultra-source/pkg-installer"
license=('GPL-3.0')
conflicts=('pkg')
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
sha256sums=('9e3d599ee77fe20f5e7e8750bdf7a9f1af6bd098ca6872590382381c07ef6b8c')
source=("https://github.com/themythicdragonultra-source/pkg-installer.git")
build() {
	python -m nuitka --onefile --output-filename="$srcdir/pkg" "$srcdir/pkg.py" --remove-output
}
package() {
	install -Dm 755 "$srcdir/pkg" "$pkgdir/usr/bin/pkg"
}

