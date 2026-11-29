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
git clone https://github.com/themythicdragonultra-source/pkg-installer
cd pkg-installer

echo ""
echo "Creating directories..."
echo ""
sleep 1

mkdir -p ~/.cache/pkg/logs
mkdir ~/.cache/pkg/updates

echo "Do you want to copy source files?"
echo "[N] - No, [y] - yes"
echo ""

read -t 5 -n 1 -s key < /dev/tty
if [[ "$key" == "Y" || "$key" == "y" ]]; then
	echo "Copying source files in ~/.pkg..."
	echo ""
	sleep 1

	mkdir ~/.pkg
	mv pkg.sh ~/.pkg/pkg.sh
	mv version ~/.pkg/version
	mv install.sh ~/.pkg/install.sh
	
	chmod +x ~/.pkg/install.sh
	chmod +x ~/.pkg/pkg.sh
	
	rm README.md
	rm LICENSE
elif [[ "$key" == "N" || "$key" == "n" ]]; then
        true
else
        true
fi

echo "Installing binaries..."
echo "[WARNING] Script will need sudo rights to install binaries in /usr/local/bin!"
echo ""
sleep 1

sudo mkdir -p /usr/local/bin
sudo mv pkg /usr/local/bin/pkg
sudo chmod +x /usr/local/bin/pkg

echo "Cleaning up..."
echo ""
sleep 1

rm -rf ~/pkg-installer

echo "Finishing..."
echo ""
sleep 1

echo "Done!"
