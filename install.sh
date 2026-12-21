#!/bin/bash

# PKG universal install script
# Current version: 1.0.0
# Works on Arch Linux only!

echo ""
echo "PKG universal install script by TheLinuxDragon"
echo ""

if [ -e /usr/local/bin/pkg ]; then
	
	echo "Found binary '/usr/local/bin/pkg'. Did you install PKG earlier?"
	echo "[y] - Yes, [n] - No"

	read -t 5 -n 1 -s key < /dev/tty

	if [[ "$key" == "Y" || "$key" == "y" ]]; then

		echo ""
		echo "Removing old versions of PKG..."
		echo ""

		sudo rm /usr/local/bin/pkg

		if [ -e ~/pkg-installer]; then
		
			rm -rf ~/.pkg-installer

		fi

	else
		true

	fi

elif [ -e ~/.local/bin/pkg ]; then

	echo "Found binary '~/.local/bin/pkg'. Did you install PKG v1.0.0 earlier?"
        echo "[y] - Yes, [n] - No"

        read -t 5 -n 1 -s key < /dev/tty

        if [[ "$key" == "Y" || "$key" == "y" ]]; then

                echo ""
		echo "Exiting..."
		echo ""
		
		exit

        else
                true
	
	fi

fi

mkdir /tmp/.installpkg
touch /tmp/installog

cd /tmp/.installpkg

if pacman -Qq base-devel; then

	true

else

	echo "Installing base-devel..."
	echo ""

	sudo pacman -S base-devel git --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> installog

fi

if pacman -Qq yay; then

	true

else

	echo "Installing yay..."
	echo ""

	git clone https://aur.archlinux.org/yay.git >> installog

	cd yay
	makepkg -si --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> installog

fi

if pacman -Qq snapd; then

	true

else

	echo "Installing snap..."
	echo ""

	sudo pacman -S snapd --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> installog
	
	sudo systemctl enable --now snapd >> installog
	sudo ln -s /var/lib/snapd/snap /

fi

if pacman -Qq flatpak; then

	true

else

	echo "Installing flatpak..."
	echo ""

	sudo pacman -S flatpak --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> installog
	sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

fi

if pacman -Qq nuitka; then

	true

else

	echo "Installing nuitka (this is gonna take a while)..."
	echo ""

	yay -S nuitka --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> installog

fi

echo "Installing PKG..."
echo ""

echo "Cloning source repository..."
echo ""

if [ -e ~/.local/bin ]; then

	true

else

	mkdir -p ~/.local/bin 2>&1 >> /dev/null

fi

git clone https://github.com/themythicdragonultra-source/pkg-installer
python -m nuitka --onefile --output-filename=~/.local/bin/pkg pkg-installer/pkg.py --remove-output

echo ""
echo "Copying log..."
echo ""

mv installog ~/.pkg-instal-log

echo "Clearing cache..."
echo ""

sleep 1

echo "Done!"
echo ""

sudo -k




	
