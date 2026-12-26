# pkg-installer
My installer 'pkg' written in python.
Works only on Arch Linux with base-devel,git,yay,snap,flatpak,python 3.14 and nuitka (python module)!

You can install it with command:

curl -fsSL https://raw.githubusercontent.com/themythicdragonultra-source/pkg-installer/main/install.sh | bash

or: 

1. git clone https://github.com/themythicdragonultra-source/pkg-installer
2. cd pkg-installer
3. makepkg -si
4. cd ~
5. rm -rf ~/.pkg-installer

(later):

yay -S pkg-installer / paru -S pkg-installer

My channel: https://t.me/themythicdragonofficial

# What is PKG?

PKG is a smart layer above pacman,yay,flatpak and snap,written in python. It provides easier package installation and system updating from one single binary in '~/.local/bin'.

PKG also creates its own working place (and storage), located in '~/.pkg'

# How it works?

PKG check for unique actions (like add),then gets package names and quietly installs or removes them,writing process in '/home/(your user)/.pkg/logs' in 'yyyy:mm:dd:num.log.
When updating it clones the repository and swaps the binary (pkg) in '~/.local/bin'.

# Is it safe?

PKG requires root to work properly. To avoid asking password in middle of the script it ask for password for one install or remove session and kills sudo at the end with 'sudo -k'. However it doesn't work as root all of the time,it just gets permission to ask it without a password. All packages,installed with yay and flatpak are being run without 'sudo'.

# Thank you for your attention! I hope you will like it;)
