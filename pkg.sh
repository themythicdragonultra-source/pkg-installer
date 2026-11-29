#!/bin/bash

if [ -z "$1" ]; then
	echo ""
    	echo "PKG v0.0.1 by TheLinuxDragon"
	echo ""
	echo "Usage:"
    	echo "pkg package-name"
	exit 0
fi
package="$1"

echo ""
echo "PKG v0.0.1 by TheLinuxDragon"
echo "[WARNING] Script needs sudo privelleges to run,so make sure you know,what you are doing!"
echo ""

sudo -v
if [ $? -ne 0 ]; then
	echo "Auth error!"
    	exit 1
fi

sleep 1
mkdir -p ~/.cache/pkg/logs
cd ~/.cache/pkg/logs

DATE=$(date +%Y:%m:%d)
MAX=0
for f in "${DATE}"-*.log; do
    [ -f "$f" ] || continue
    num="${f##*-}"
    num="${num%.log}"
    (( MAX > num )) || MAX=$num
done
log="${DATE}-$((MAX+1)).log"
touch $log

cd ~

sleep 1
echo ""
echo "What do you want to do with $package?"
echo "[1] - Install, [2] - Uninstall"
echo ""

read -t 5 -n 1 -s key
if [[ "$key" == "1" ]]; then
	echo "Installing $package with yay..."
	echo ""
	sleep 1
	yay -S $package --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/$log || { echo "Uninstallation failed"; exit 1; }
	
	echo ""
	echo "Clear yay cache?"
	echo "[Y] - clear [n] - keep"
	echo ""
	
	read -t 5 -n 1 -s key
	if [[ "$key" == "Y" || "$key" == "y" ]]; then
		rm -rf ~/.cache/yay/$package
	elif [[ "$key" == "n" ]]; then
		true
	else
		rm -rf ~/.cache/yay/$package
	fi
elif [[ "$key" == "2" ]]; then
	echo "Removing $package..."
	echo ""
	sleep 1

	if pacman -Qq $package &>/dev/null; then
	yay -Rns $package --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/$log || { echo "Uninstallation failed"; exit 1; }
	fi
	echo "Erasing package data..."
	echo ""
	sleep 1
	sudo rm -rf $(find ~ -iname "*${package}*" 2>/dev/null)
fi

echo "Done!"
sleep 1
sudo -k

