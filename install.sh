#!/bin/bash

# PKG install script
# Current version: 1.0.3
# Works on Arch Linux only!

echo ""
echo "Right now this installation method is abandoned. Install it with makepkg if you are on Arch, or leave. Continuing is probably a bad idea"
echo ""

echo "Do you want to continue?"
echo "[y] - Yes, [N] - No"
echo ""

if [[ "$key" == "Y" || "$key" == "y" ]]; then

	true

elif [[ "$key" == "N" || "$key" == "n" ]]; then

	echo "Exiting..."
	echo ""

	exit 1

else

	echo "Exiting..."
	echo ""

echo ""
echo "PKG install script by TheLinuxDragon"
echo ""

if [ -e /usr/local/bin/pkg ]; then
	
	echo "Found binary '/usr/local/bin/pkg'. Did you install PKG earlier (older versions needs to be removed)?"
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

mkdir /tmp/.pkg
cd /tmp/.pkg

echo "PKG needs: yay, snap, flatpak, base-devel, git and nuitka to run or be built!"
echo "Ensure that they are installed!"
echo ""

echo "Do you want to continue?"
echo "[Y] - Yes,all dependencies are ready, [n] - No"
echo ""

read -t 5 -n 1 -s key < /dev/tty

if [[ "$key" == "Y" || "$key" == "y" ]]; then

	true

elif [[ "$key" == "N" || "$key" == "n" ]]; then

	echo "Exiting..."
	echo ""

	exit 1

else

	true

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

if [ -e /tmp/.pkg/pkg-installer ]; then

	rm -rf pkg-installer

else

	true

fi

echo "Building PKG..."
echo ""

git clone https://github.com/themythicdragonultra-source/pkg-installer
python -m nuitka --onefile --output-filename=~/.local/bin/pkg pkg-installer/pkg.py --remove-output

echo "Clearing cache..."
echo ""

cd ~
rm -rf /tmp/.pkg

echo "Done!"
echo ""

sudo -k




	
