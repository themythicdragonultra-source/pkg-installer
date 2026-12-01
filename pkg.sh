#!/bin/bash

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

choice="$1"

cd ~

if [[ "$choice" == "-V" ]]; then
	echo ""
	echo "PKG v0.0.4 by TheLinuxDragon"
	echo ""
	exit 0
elif [[ "$choice" == "--clean" ]]; then
	echo ""
	echo "Do you want to clean PKG cache?"
	echo "[Y] - Yes, [n] - no"
	echo ""

	read -t 5 -n 1 -s key
	if [[ "$key" == "Y" || "$key" == "y" ]]; then
		echo "Cleaning cache..."
		echo ""
		sleep 1

		rm -rf ~/.cache/pkg

		echo "Done!"
		echo ""

		exit 0
	elif [[ "$key" == "N" || "$key" == "n" ]]; then
		exit 0
	else
		echo "Cleaning cache..."
		echo ""
		sleep 1

		rm -rf ~/.cache/pkg

		echo "Done!"
		echo ""

		exit 0
	fi
fi

echo ""
echo "PKG v0.0.4 by TheLinuxDragon"
echo ""
echo "[WARNING] PKG needs sudo rights to work properly!"
echo ""

sudo -v
if [ $? -ne 0 ]; then
	echo "Auth error!"
	exit 1
fi

if [ -z "$1" ]; then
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

                yay --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/logs/update.log || { echo "System update failed!"; exit 1; }
                sudo mkinitcpio -P >> ~/.cache/pkg/logs/update.log

                echo "Succesful System Update!"
        elif [[ "$key" == "N" || "$key" == "n" ]]; then
                true
        else
                echo "Updating the system via yay..."
                echo ""
                sleep 1

                rm .cache/pkg/logs/update.log
                touch .cache/pkg/logs/update.log

                yay --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/logs/update.log || { echo "System update failed!"; exit 1; }
                sudo mkinitcpio -P >> ~/.cache/pkg/logs/update.log

                echo "Succesful System Update!"
	fi
elif [[ "$choice" == "-U" ]]; then

	mkdir ~/.cache/pkg/updates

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

		sudo mkdir -p /usr/local/bin
		
		rm pkg
		shc -r -f pkg.sh -o pkg
	
		sudo mv pkg /usr/local/bin/pkg
		sudo chmod +x /usr/local/bin/pkg

		echo ""		
		echo "PKG updated successfully!"
		rm -rf ~/.cache/pkg/updates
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

                sudo mkdir -p /usr/local/bin
                
		rm pkg
		shc -r -f pkg.sh -o pkg
		
		sudo mv pkg /usr/local/bin/pkg
                sudo chmod +x /usr/local/bin/pkg

		echo ""
		echo "PKG updated successfully!"
		rm -rf ~/.cache/pkg/updates
	fi
elif [[ "$choice" == "-F" ]]; then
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

		flatpak install -y --noninteractive flathub $flatpackage >> ~/.cache/pkg/logs/$log || { echo "Installation failed"; exit 1; }
		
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

		flatpak remove -y --noninteractive $flatpackage >> ~/.cache/pkg/logs/$log || { echo "Uninstallation failed"; exit 1; }
	fi
elif [[ "$choice" == "-S" ]]; then
	snappackage="$2"

	sleep 1
	echo ""
	echo "What do you want to do with $snappackage?"
	echo "[1] - Install, [2] - Remove"
	echo ""

	read -t 5 -n 1 -s key
	if [[ "$key" == "1" ]]; then
		echo "Installing $snappackage via snap..."
		echo ""
		sleep 1

		sudo snap install $snappackage >> ~/.cache/pkg/logs/$log || { echo "Installation failed"; exit 1; }
	elif [[ "$key" == "2" ]]; then
		echo "Removing $snappackage..."
		echo ""
		sleep 1

		sudo snap remove $snappackage >> ~/.cache/pkg/logs/$log || { echo "Uninstallation failed"; exit 1; }
		
		echo "Erasing package data..."
		echo ""
		sleep 1

		sudo rm -rf $(find ~ -iname "*${snappackage}*" 2>/dev/null)
		
		echo "Clean package snapshots? (affects all snap packages)"
		echo "[N] - No, [y] - Yes"
		echo ""

		read -t 5 -n 1 -s key
		if [[ "$key" == "Y" || "$key" == "y" ]]; then
			echo "Deleting /var/lib/snapd/snapshots..."
			echo ""
			sleep 1
			
			sudo rm -rf /var/lib/snapd/snapshots
		elif [[ "$key" == "N" || "$key" == "n" ]]; then
			true
		else
			true
		fi	
	fi
elif [[ "$choice" == "-Y" ]]; then
	package="$2"

	sleep 1
	echo ""
	echo "What do you want to do with $package?"
	echo "[1] - Install, [2] - Remove"
	echo ""

	read -t 5 -n 1 -s key
	if [[ "$key" == "1" ]]; then
		echo "Installing $package via yay..."
		echo ""
		sleep 1

		yay -S $package --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/logs/$log || { echo "Installation failed"; exit 1; }
	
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
		yay -Rns $package --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*m//g' >> ~/.cache/pkg/logs/$log || { echo "Uninstallation failed"; exit 1; }
		fi

		echo "Erasing package data..."
		echo ""
		sleep 1

		sudo rm -rf $(find ~ -iname "*${package}*" 2>/dev/null)
	fi
else
	echo ""
        echo "PKG v0.0.4 by TheLinuxDragon"
        echo "Usage:"
        echo "pkg Flag package-name"
        echo "" 
        echo "Flags:"
        echo "-V - PKG version"
        echo "-U - Update PKG"
        echo "-Y - Install package (via yay)"
        echo "-F - Install package from FlatHub"
	echo "-S - Install package via snap"
	echo "--clean - Cleans PKG cache"

	sudo -k
	exit 1
fi
echo "Done!"
sleep 1
sudo -k
