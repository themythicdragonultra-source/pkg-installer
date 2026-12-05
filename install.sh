#!/bin/bash

# curl -fsSL https://raw.githubusercontent.com/themythicdragonultra-source/pkg-installer/main/install.sh | bash

echo ""
echo "PKG installer script by TheLinuxDragon"
echo "[WARNING] Script needs 'git' package to run!"
echo "[WARNING] PKG currently works only on Arch Linux! If you are not on Arch,please,leave!"
echo ""

echo "Waiting 5 seconds..."
echo ""
sleep 5

echo "Cloning source repository..."
echo ""
sleep 1

cd ~

if find ~ pkg-installer &>/dev/null; then
	true
else
git clone https://github.com/themythicdragonultra-source/pkg-installer
fi

cd pkg-installer

echo ""
echo "[WARNING] Script will need sudo rights to install pkg at its dependencies!"
echo ""
sleep 1

if pacman -Qq shc base-devel yay &>/dev/null; then
	true
else
	echo "Installing base-devel..."
	echo ""
	sleep 1

	sudo pacman -S base-devel --noconfirm >> /dev/null || { echo "Base-devel installation failed"; exit 1; }

	if pacman -Qq yay &>/dev/null; then
		true
	else
		echo "Yay is not installed! Install yay and run this command again"
		exit 1
	fi

	echo "Installing shc..."
	echo ""
	sleep 1

	yay -S shc --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> /dev/null || { echo "Shc installation failed"; exit 1; }
fi

sleep 1
echo "Sources are ready"
echo ""
echo "Compiling PKG..."
echo ""
sleep 1

sudo mkdir -p /usr/local/bin

rm pkg
sudo rm /usr/local/bin/pkg

shc -r -f pkg.sh -o pkg

echo "Installing PKG..."
echo ""
sleep 1

sudo cp pkg /usr/local/bin/pkg
sudo chmod +x /usr/local/bin/pkg

echo "Remove source files?"
echo "[Y] - Yes, [n] -No"
echo ""

read -t 5 -n 1 -s key < /dev/tty
if [[ "$key" == "Y" || "$key" == "y" ]]; then
	cd ~
	rm -rf ~/pkg-installer
elif [[ "$key" == "N" || "$key" == "n" ]]; then
	cd ~
        true
else
	cd ~
	rm -rf ~/pkg-installer
fi

sleep 1
echo "Finishing..."
echo ""
sleep 1

echo "Done!"
