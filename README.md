# pkg-installer
My installer 'pkg' written on bash.
Works only on Arch Linux with base-devel,git,yay (for now)!


You can install it with command:

curl -fsSL https://raw.githubusercontent.com/themythicdragonultra-source/pkg-installer/main/install.sh | bash

My channel: https://t.me/themythicdragonofficial

# What is PKG?

PKG is a smart layer above pacman,yay,flatpak (and snap soon) written in bash (shell). It provides easier package installation and system updating from one single binary in '/usr/local/bin'.

# How it works?

PKG check for unique actions (like --updates),then gets package name and quietly installs it,writing process in '/home/(your user)/.cache/pkg/logs' in 'yyyy:mm:dd:num.log' and system updates in '/home/(your user)/.cache/pkg/logs/update.log'.
When updating it clones the repository and swaps the binary (pkg) in '/usr/local/bin'.

# Is it safe?

PKG requires root to work properly. To avoid asking password in middle of the script it ask for password for one script session and kills sudo at the end with 'sudo -k'. However it doesn't work as root all of the time,it just gets permission to ask it without a password. All packages,installed with yay and flatpak are being run without 'sudo'.

# How can I install it?

PKG can be installed in a 2 ways. You can download the binary from release (or extract it from source code or even built it manually by installing 'shc' and running 'shc -f /location/of/pkg.sh' and then 'mv /location/of/pkg.sh.c.x /location/of/pkg') and place it manually in '/usr/local/bin' (no chmod +x needed!) or you can open your terminal,ensure,that git is installed (sudo pacman -S base-devel git),install yay (if isn't already installed) and run the command 'curl -fsSL https://raw.githubusercontent.com/themythicdragonultra-source/pkg-installer/main/install.sh | bash'. Before running,ensure that link is pointing to correct file in correct repository and check its source code.

# Thank you for your attention! I hope you will like it;)
