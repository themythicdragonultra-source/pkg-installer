#!/bin/bash

echo ""
echo "PKG v0.0.3 by TheLinuxDragon"
echo "Usage:"
echo "pkg package-name"
echo ""
echo "[WARNING] Script needs sudo privelleges to run,so make sure you know,what you are doing!"
echo ""

sleep 1
mkdir -p ~/.cache/pkg/logs
mkdir ~/.cache/pkg/updates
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

package="$1"

cd ~

if [ -z "$1" ]; then
	sudo -v
	if [ $? -ne 0 ]; then
        	echo "Auth error!"
        	exit 1
	fi
	
	echo ""
	echo "Update the system?"
	echo "[Y] -Yes, [n] - no"
	echo ""

	read -t 5 -n 1 -s key
	if [[ "$key" == "Y" || "$key" == "y" ]]; then
		echo "Updating the system via yay..."
		echo ""
		sleep 1
		
		rm .cache/pkg/logs/update.log
		touch .cache/pkg/logs/update.log		

		yay --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/logs/update.log || { echo "System update failed"; exit 1; }
		sudo mkinitcpio -P >> ~/.cache/pkg/logs/update.log

		echo "Succesful System Update!"

		sudo -k
		exit 0
	elif [[ "$key" == "N" || "$key" == "n" ]]; then
		sudo -k
		exit 0
	else
		echo "Updating the system via yay..."
                echo ""
                sleep 1

		rm .cache/pkg/logs/update.log
                touch .cache/pkg/logs/update.log

                yay --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/logs/update.log || { echo "System update fail>ed"; exit 1; } 
                sudo mkinitcpio -P >> ~/.cache/pkg/logs/update.log

                echo "Succesful System Update!"

		sudo -k
		exit 0
	fi
fi

sudo -v
if [ $? -ne 0 ]; then
        echo "Auth error!"
        exit 1
fi

if [[ "$package" == "--update" ]]; then
	echo ""
	echo "Do you want to update PKG?"
	echo "[Y] - Yes, [n] - no"
	echo ""
	sleep 1

	read -t 5 -n 1 -s key
	if [[ "$key" == "Y" || "$key" == "y" ]]; then
		echo "Updating PKG..."
		echo ""
		sleep 1

		rm -rf .cache/pkg/updates/pkg-installer
		sudo rm /usr/local/bin/pkg

		cd .cache/pkg/updates
		git clone https://github.com/themythicdragonultra-source/pkg-installer
		cd pkg-installer

		echo "Do you want to copy source files?"
		echo "[N] - No, [y] - yes"
		echo ""

		read -t 5 -n 1 -s key
		if [[ "$key" == "Y" || "$key" == "y" ]]; then
			echo "Copying source files in ~/.pkg..."
			echo ""
			sleep 1

			mkdir ~/.pkg
			mv pkg.sh ~/.pkg/pkg.sh
			mv version ~/.pkg/version
			mv install.sh ~/.pkg/install.sh
	
			rm README.md
			rm LICENSE
		elif [[ "$key" == "N" || "$key" == "n" ]]; then
        		true
		else
        		true
		fi

		sudo mkdir -p /usr/local/bin
		sudo mv pkg /usr/local/bin/pkg
		sudo chmod +x /usr/local/bin/pkg
		
		echo "PKG updated successfully!"
	elif [[ "$key" == "N" || "$key" == "n" ]];then
		true
	else
		  echo "Updating PKG..."
                echo ""
                sleep 1

		rm -rf .cache/pkg/updates/pkg-installer
		sudo rm /usr/local/bin/pkg

                cd .cache/pkg/updates
                git clone https://github.com/themythicdragonultra-source/pkg-installer
                cd pkg-installer

                echo "Do you want to copy source files?"
                echo "[N] - No, [y] - yes"
                echo ""

                read -t 5 -n 1 -s key
                if [[ "$key" == "Y" || "$key" == "y" ]]; then
                        echo "Copying source files in ~/.pkg..."
                        echo ""
                        sleep 1

                        mkdir ~/.pkg
                        mv pkg.sh ~/.pkg/pkg.sh
                        mv version ~/.pkg/version
                        mv install.sh ~/.pkg/install.sh

                        rm README.md
                        rm LICENSE
                elif [[ "$key" == "N" || "$key" == "n" ]]; then
                        true
                else
                        true
                fi

                sudo mkdir -p /usr/local/bin
                sudo mv pkg /usr/local/bin/pkg
                sudo chmod +x /usr/local/bin/pkg

		echo "PKG updated successfully!"
	fi
elif [[ "$package" == "--flatpak" ]]; then
	flatpackage="$2"

	sleep 1
	echo ""
	echo "What do you want to do with $flatpackage?"
	echo "[1] - Install (from FlatHub), [2] - Remove"
	echo ""

	read -t 5 -n 1 -s key
	if [[ "$key" == "1" ]]; then
		echo "Installing $flatpackage from FlatHub..."
		echo ""
		sleep 1

		flatpak install -y --noninteractive flathub $flatpackage >> ~/.cache/pkg/$log || { echo "Installation failed"; exit 1; }
		
		echo "Do you want to give $flatpackage permissions to secrets (kdewallet/gnome keyring)?"
		echo "[N] - No, [y] - yes"
		echo ""

		read -t 5 -n 1 -s key
		if [[ "$key" == "Y" || "$key" == "y" ]]; then
			echo "Granting permissions to $flatpackage..."
			echo ""
			sleep 1

			sudo flatpak override --talk-name=org.freedesktop.secrets $flatpackage
			sudo flatpak override --talk-name=org.kde.kwalletd5 $flatpackage
			sudo flatpak override --talk-name=org.kde.kwalletd6 $flatpackage
		elif [[ "$key" == "N" || "$key" == "n" ]]; then
			true
		else
			true
		fi
	elif [[ "$key" == "2" ]]; then 
		echo "Do you want to remove permissions from $flatpackage?"
		echo "[Y] - Yes, [n] -No"
		echo ""

		read -t 5 -n 1 -s key
		if [[ "$key" == "Y" || "$key" == "y" ]]; then
			echo "Removing $flatpackage permissions..."
			echo ""
			sleep 1

			sudo flatpak override --reset "$flatpackage"
			flatpak permission-reset "$flatpackage"
		elif [[ "$key" == "N" || "$key" == "n" ]]; then
			true
		else
			echo "Removing $flatpackage permissions..."
			echo ""
			sleep 1

			sudo flatpak override --reset $flatpackage
			flatpak permission-reset $flatpackage
		fi

		echo "Removing $flatpackage..."
		echo ""
		sleep 1

		flatpak remove -y --noninteractive $flatpackage >> ~/.cache/pkg/$log || { echo "Uninstallation failed"; exit 1; }
	fi
else
	sleep 1
	echo ""
	echo "What do you want to do with $package?"
	echo "[1] - Install, [2] - Remove"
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
fi
echo "Done!"
sleep 1
sudo -k


