#!/usr/bin/env python3.14

# PKG installer v1.1.2 by TheLinuxDragon
# PKG is licensed under GPL v3.0. All rights reserved.

# Official repository:
# https://github.com/themythicdragonultra-source/pkg-installer

# Custom repository:
# (put your custom repos here)

# Usage:
# pkg Flag package-name
# Flags:
# -U - Update PKG
# -V - PKG version
# add - Install package
# rm - Remove package (delete)
# clear - Cleans PKG cache
# find - Find packages by name
# list - List all installed packages

# Directories:
# ~/.cache/pkg - Temporary PKG storage (logs,versions,update files)
# ~/.config/pkg (not used by now) - for PKG config
# ~/.pkg - the actual PKG directory where:
# ~/.pkg/bin/bin - link to /usr/bin
# ~/.pkg/bin/local - link to /usr/local/bin
# ~/.pkg/bin/user - link to ~/.local/bin
# ~/.pkg/cache - link to ~/.cache/pkg
# ~/.pkg/version - PKG version
# ~/.pkg/packages - All installed packages as file with info in them
# ~/.pkg/pkglist - All installed packages as one plain file/list (depends on ~/.pkg/packages)
# ~/.pkg/git - GitHub repos
# ~/.pkg/user - Home directory

import sys
import os
import subprocess
import datetime
import time

# ======================================================================================
# FUNCTIONS
# ======================================================================================

def checkstorage():

    if os.path.exists(os.path.expanduser("~/.pkg")):
        pass
    else:

        print(f"\nCreating PKG permanent storage...")

        subprocess.run("mkdir ~/.pkg >> /dev/null", shell=True)
        subprocess.run("mkdir ~/.pkg/bin ~/.pkg/cache ~/.pkg/config ~/.pkg/git ~/.pkg/packages >> /dev/null", shell=True)
        subprocess.run("touch ~/.pkg/pkglist >> /dev/null", shell=True)
        subprocess.run("touch ~/.pkg/packages/pkg-installer >> /dev/null", shell=True)
        subprocess.run("echo pkg-installer 1.1.2-1 >> ~/.pkg/packages/pkg-installer", shell=True)
        subprocess.run("echo pkg-installer >> ~/.pkg/pkglist", shell=True)
        subprocess.run("touch ~/.pkg/config/pkg.conf >> /dev/null", shell=True)
        subprocess.run("ln -s /usr/bin ~/.pkg/bin/bin >> /dev/null", shell=True)
        subprocess.run("ln -s /usr/local/bin ~/.pkg/bin/local >> /dev/null", shell=True)
        subprocess.run("ln -s ~/.local/bin ~/.pkg/bin/user >> /dev/null", shell=True)
        subprocess.run("mkdir ~/.pkg/cache/logs >> /dev/null", shell=True)
        subprocess.run("ln -s ~/.pkg/cache/logs ~/.pkg >> /dev/null", shell=True)
        subprocess.run("ln -s ~ ~/.pkg/user >> /dev/null", shell=True)
        subprocess.run("git clone https://github.com/themythicdragonultra-source/pkg-installer ~/.pkg/git/pkg-installer > /dev/null 2>&1", shell=True)
        subprocess.run("git clone https://aur.archlinux.org/yay.git ~/.pkg/git/yay > /dev/null 2>&1", shell=True)
        subprocess.run("cp ~/.pkg/git/pkg-installer/version ~/.pkg/version >> /dev/null",shell=True)
        subprocess.run("rm -rf ~/.cache/pkg >> /dev/null", shell=True)
        subprocess.run("rm -rf ~/.config/pkg >> /dev/null", shell=True)
        subprocess.run("rm -rf ~/.local/bin/bin >> /dev/null", shell=True)
        subprocess.run("ln -s ~/.pkg/cache ~/.cache/pkg >> /dev/null", shell=True)
        subprocess.run("ln -s ~/.pkg/config ~/.config/pkg >> /dev/null", shell=True)
        subprocess.run("ln -s /usr/bin/pkg ~/.pkg/pkg >> /dev/null", shell=True)


def preparelogs():

    files = os.listdir("./logs")

    pastnum = 0
    biggest = 1

    for file in files:
        if file.endswith(".log"):

            numstr = ""

            for i in file[11:]:

                if i == ".":

                    break

                else:

                    numstr = numstr + i

            num = int(numstr)

            if num > pastnum:
                biggest = num + 1
                pastnum = num
            else:
                pastnum = num

        else:
            continue

    date = datetime.date.today().isoformat()
    pkglog = f"{date}-{biggest}.log"

    return pkglog


def writelog(text):

    subprocess.run(f"echo {text} >> cache/logs/{log}", shell=True)
    subprocess.run(f"echo '' >> cache/logs/{log}", shell=True)


def preparepackages():

    package = []

    if len(sys.argv[1:]) == 0 :
        print(f"\nNothing was provided!\n")
        sys.exit(1)

    for i in sys.argv[1:]:
        if i.startswith("--"):
            continue
        elif i == "add" or i == "rm" or i == "clear" or i == "find" or i == "list":
            continue
        else:
            package.append(i)

    yaypkg = []
    snappkg = []
    flatpkg = []
    anypkg = []

    class Plist:
        def __init__(self, yay, snap, flat, uns):
            self.yay = yay
            self.snap = snap
            self.flat = flat
            self.uns = uns

    if len(sys.argv[2:]) == 0 :
        print(f"\nNo packages provided!\n")
        sys.exit(1)

    for i in range(len(package)):

        if package[i] == "-F":
            for j in range(i+1, len(package)):
                if package[j] != "-S" and package[j] != "-Y":
                        flatpkg.append(package[j])
                else:
                    break

        elif package[i] == "-Y":
            for j in range(i+1, len(package)):
                if package[j] != "-F" and package[j] != "-S":
                        yaypkg.append(package[j])
                else:
                    break

        elif package[i] == "-S":
            for j in range(i+1, len(package)):
                if package[j] != "-F" and package[j] != "-Y":
                        snappkg.append(package[j])
                else:
                    break

        else:
            anypkg.append(package[i])

    plist = Plist(yaypkg, snappkg, flatpkg, anypkg)

    plist.yay = yaypkg
    plist.snap = snappkg
    plist.flat = flatpkg
    plist.uns = anypkg

    if plist.yay or plist.snap or plist.flat == plist.uns:
        plist.uns.clear()

    writelog(text="Found packages:")
    writelog(text=plist.yay)
    writelog(text=plist.snap)
    writelog(text=plist.flat)
    writelog(text=plist.uns)

    return plist


def getupdates():

    writelog(text="Getting updates...")

    firstresult = subprocess.run("cat version", shell=True, capture_output=True, check=True)
    localversion = firstresult.stdout

    secondresult = subprocess.run("curl -fsSL https://raw.githubusercontent.com/themythicdragonultra-source/pkg-installer/main/version | cat"
    , shell=True, capture_output=True, check=True)
    remoteversion = secondresult.stdout

    writelog(text="Local version:")
    writelog(text=localversion)
    writelog(text="Remote version:")
    writelog(text=remoteversion)

    if remoteversion != localversion:

        writelog(text="Versions are not matching! Asking to update...")

        print(f"\nWould you like to update PKG?")
        print(f"[Y] -Yes, [n] - No\n")

        choice = input(f"Enter your choice: ")
        if choice == "Y" or choice == "y" or choice == "" or choice == "\n":

            anwser = f"Anwser is: {choice}"
            writelog(text=anwser)
            updatepkg()

        else:

            anwser = f"Anwser is: {choice}"
            writelog(text=anwser)
            sys.exit(0)

    writelog(text="Versions are mactching!")


def updatepkg():

    print(f"\nUpdating PKG...\n")
    writelog(text="Updating PKG...")

    print(f"Deleting ~/.pkg/git/pkg-installer...\n")
    writelog(text="Deleting ~/.pkg/git/pkg-installer...")

    subprocess.run("rm -rf git/pkg-installer >> /dev/null",shell=True)

    print(f"Cloning source repository...\n")
    writelog(text="Cloning source repository...")

    subprocess.run("git clone https://github.com/themythicdragonultra-source/pkg-installer git/pkg-installer > /dev/null 2>&1",
        shell=True)

    print(f"Building PKG...\n")
    writelog(text="Building PKG...")

    os.chdir("git/pkg-installer")

    subprocess.run("makepkg -si --noconfirm", shell=True, capture_output=True, check=True)

    os.chdir(os.path.expanduser("~/.pkg"))

    subprocess.run("cp git/pkg-installer/version version >> /dev/null", shell=True)

    print(f"\nClearing cache...\n")
    writelog(text="Clearing cache...")

    subprocess.run("rm -rf ~/.cache/pkg >> /dev/null", shell=True)
    subprocess.run("rm -rf pkg >> /dev/null", shell=True)
    subprocess.run("mkdir -p cache/logs >> /dev/null", shell=True)
    subprocess.run("ln -s ./cache ~/.cache/pkg >> /dev/null", shell=True)
    subprocess.run("ln -s /usr/bin/pkg pkg >> /dev/null", shell=True)
    subprocess.run("rm pkglist >> /dev/null", shell=True)
    subprocess.run("touch pkglist >> /dev/null", shell=True)
    subprocess.run("rm packages/pkg-installer >> /dev/null", shell=True)
    subprocess.run("touch packages/pkg-installer >> /dev/null", shell=True)
    subprocess.run("echo pkg-installer 1.0.1-1 >> packages/pkg-installer",shell=True)
    subprocess.run("echo pkg-installer >> pkglist", shell=True)

    print(f"Done!\n")
    writelog(text="Update is successful!")
    sys.exit(0)


def controllist(name, mode, operation):

    subprocess.run("rm pkglist", shell=True)
    subprocess.run("touch pkglist", shell=True)

    filepath = f"packages/{name}"

    if operation == "add":

        if os.path.exists(filepath):

            writelog(text="File already exists, overriding...")

            if mode == "yay":

                subprocess.run(f"rm packages/{name}", shell=True)
                writelog(text="Removed old file")

                writelog(text="Created package-name file in ~/.pkg/packages:")
                writelog(text=name)

                subprocess.run(f"touch packages/{name}", shell=True)
                subprocess.run(f"pacman -Q {name} >> packages/{name}", shell=True)

            elif mode == "snap":

                subprocess.run(f"rm packages/{name}", shell=True)
                writelog(text="Removed old file")

                writelog(text="Created package-name file in ~/.pkg/packages:")
                writelog(text=name)

                subprocess.run(f"touch packages/{name}", shell=True)
                subprocess.run(f"snap info {name} >> packages/{name}", shell=True)

            elif mode == "flatpak":

                subprocess.run(f"rm packages/{name}", shell=True)
                writelog(text="Removed old file")

                writelog(text="Created package-name file in ~/.pkg/packages:")
                writelog(text=name)

                subprocess.run(f"touch packages/{name}", shell=True)
                subprocess.run(f"flatpak info {name} >> packages/{name}", shell=True)

        else:

            if mode == "yay":

                writelog(text="Created package-name file in ~/.pkg/packages:")
                writelog(text=name)

                subprocess.run(f"touch packages/{name}", shell=True)
                subprocess.run(f"pacman -Q {name} >> packages/{name}", shell=True)

            elif mode == "snap":

                writelog(text="Created package-name file in ~/.pkg/packages:")
                writelog(text=name)

                subprocess.run(f"touch packages/{name}", shell=True)
                subprocess.run(f"snap info {name} >> packages/{name}", shell=True)

            elif mode == "flatpak":

                writelog(text="Created package-name file in ~/.pkg/packages:")
                writelog(text=name)

                subprocess.run(f"touch packages/{name}", shell=True)
                subprocess.run(f"flatpak info {name} >> packages/{name}", shell=True)

    elif operation == "rm":

        if os.path.exists(filepath):

            writelog(text="Removed package-name file in ~/.pkg/packages:")
            writelog(text=name)

            subprocess.run(f"rm packages/{name}", shell=True)

        else:

            writelog(text="File is already absent")

            pass

    files = os.listdir("./packages")

    for i in files:

        subprocess.run(f"echo {i} >> pkglist", shell=True)
        subprocess.run("echo "" >> pkglist", shell=True)

    writelog(text="Added package names to ~/.pkg/pkglist")


def listpkg():

    print(f"\nSyncing...\n")

    files = os.listdir("./packages")
    tolist = []

    for i in files:

        tolist.append(i)

    writelog(text="Collected all packages installed by PKG:")
    writelog(text=tolist)

    print(f"Packages,installed by PKG:\n")

    for i in tolist:

        print(i)

    print("")


def pkg(pkglist, mode):

    print(f"\nSyncing...\n")
    writelog(text="Started pkg - success")
    time.sleep(1)

    writelog(text="Given packages:")
    writelog(text=pkglist.yay)
    writelog(text=pkglist.snap)
    writelog(text=pkglist.flat)

    if pkglist.uns:

        writelog(text="Found orphan packages:")
        writelog(text=pkglist.uns)

        print(
            f"Found orphan packages:\n{pkglist.uns}\n\nMaybe,you want to add flag after 'add'?\n"
        )

    print(f"[WARNING] PKG needs sudo privelleges to install packages!\n")
    subprocess.run("sudo -v", shell=True, check=True)

    if mode == "add":

        installyay = True

        if pkglist.yay:

            print(f"\nShow PKGBUILD?\n[Y] - Yes, [n] - No\n")

            choice = input("Your choice: ")
            print("")

            writelog(text="Asked to show PKGBUILDs")

            if choice == "Y" or choice == "y" or choice == "" or choice == "\n":

                writelog(text="Anwser is:")
                writelog(text=choice)

                for i in pkglist.yay:

                    print(f"PKGBUILD of package {i}:\n")

                    subprocess.run(f"paru -Gp {i}", shell=True)

                    print("")

                writelog(text="Showed PKGBUILDs of:")
                writelog(text=pkglist.yay)
                writelog(text="Asked if user wants to continue")

                print(f"Continue?\n[Y] -Yes, [n] -No\n")

                secchoice = input("Your choice: ")

                if secchoice == "Y" or secchoice == "y" or secchoice == "" or secchoice == "\n":

                    writelog(text="Anwser is: ")
                    writelog(text=secchoice)

                else:

                    writelog(text="Anwser is: ")
                    writelog(text=secchoice)

                    installyay = False

            else:

                pass

        if installyay == True:

            for yaypkg in pkglist.yay:

                writelog(text="Target package:")
                writelog(text=yaypkg)

                print(f"\nInstalling {yaypkg}...\n")
                writelog(text="Installing...")

                if yaypkg.endswith(".pkg.tar.zst"):

                    writelog(text="Skipping creating files in '~/.pkg/packages.... (Installing from file)")

                    subprocess.run(fr"sudo pacman -U {yaypkg} --nnoconfirm 2>&1 | sed 's/\x1b\[[0-9;]*[A-Za-z]//g' >> logs/{log}", shell=True, check=True, capture_output=True)

                else:

                    subprocess.run(fr"paru -S {yaypkg} --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*[A-Za-z]//g' >> logs/{log}", shell=True, check=True, capture_output=True)
                    controllist(name=yaypkg, mode="yay", operation="add")

                writelog(text="Success!")

        for flatpkg in pkglist.flat:

            writelog(text="Target package:")
            writelog(text=flatpkg)

            print(f"\nInstalling {flatpkg}...\n")
            writelog(text="Installing...")

            if flatpkg.endswith(".flatpak"):

                writelog(
                    text="Skipping creating files in '~/.pkg/packages.... (Installing from file)"
                )

                subprocess.run(
                    f"flatpak install -y --noninteractive {flatpkg} >> logs/{log}",
                    shell=True,
                    check=True,
                    capture_output=True
                )

            else:

                subprocess.run(f"flatpak install -y --noninteractive {flatpkg} >> logs/{log}", shell=True, check=True, capture_output=True)
                controllist(name=flatpkg, mode="flatpak", operation="add")

            writelog(text="Success!")

        for snappkg in pkglist.snap:

            writelog(text="Target package:")
            writelog(text=snappkg)

            print(f"\nInstalling {snappkg}...\n")
            writelog(text="Installing...")

            if snappkg.endswith(".snap"):

                writelog(
                    text="Skipping creating files in '~/.pkg/packages.... (Installing from file)"
                )

                subprocess.run(
                    f"sudo snap install {snappkg} --dangerous >> logs/{log}",
                    shell=True,
                    check=True,
                    capture_output=True
                )

            else:

                subprocess.run(f"sudo snap install {snappkg} >> logs/{log}", shell=True, check=True, capture_output=True)
                controllist(name=snappkg, mode="snap", operation="add")

            writelog(text="Success!")

        subprocess.run("sudo -k", shell=True, check=True)

    elif mode == "remove":

        for yaypkg in pkglist.yay:

            controllist(name=yaypkg, mode="yay", operation="rm")

            writelog(text="Target package:")
            writelog(text=yaypkg)

            print(f"\nRemoving {yaypkg}...\n")
            writelog(text="Removing...")

            subprocess.run(
                fr"paru -Rns {yaypkg} --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*[A-Za-z]//g' >> logs/{log}",
                shell=True,
                check=True,
                capture_output=True
            )

            writelog(text="Success!")

        for flatpkg in pkglist.flat:

            controllist(name=flatpkg, mode="flatpak", operation="rm")

            writelog(text="Target package:")
            writelog(text=flatpkg)

            print(f"\nRemoving {flatpkg}...\n")
            writelog(text="Removing...")

            subprocess.run(
                f"flatpak remove -y --noninteractive {flatpkg} >> logs/{log}",
                shell=True,
                check=True,
                capture_output=True
            )

            writelog(text="Success!")

        for snappkg in pkglist.snap:

            controllist(name=snappkg, mode="snap", operation="rm")

            writelog(text="Target package:")
            writelog(text=snappkg)

            print(f"\nRemoving {snappkg}...\n")
            writelog(text="Removing...")

            subprocess.run(
                f"sudo snap remove {snappkg} >> logs/{log}",
                shell=True,
                check=True,
                capture_output=True
            )

            writelog(text="Success!")

        subprocess.run("sudo -k", shell=True, check=True)


def findpkg(pkglist):

    print("\nSyncing...")
    time.sleep(1)

    print("\nSearching for packages...\n")
    writelog(text="Given packages:")
    writelog(text=pkglist.uns)

    anypkg = pkglist.uns

    yaypkg = ""
    snappkg = ""
    flatpkg = ""

    for i in anypkg:

         writelog(text="Searching for:")
         writelog(text=i)

         yayresult = subprocess.run(f"paru -Ss {i}",shell=True,capture_output=True,check=True)
         yaypkg = yayresult.stdout.decode("utf-8") + yaypkg

         snapresult = subprocess.run(f"snap find {i}",shell=True,capture_output=True,check=True)
         snappkg = snapresult.stdout.decode("utf-8") + snappkg

         flatresult = subprocess.run(f"flatpak search {i}",shell=True,capture_output=True,check=True)
         flatpkg = flatresult.stdout.decode("utf-8") + flatpkg

    print(f"Found in official repos and AUR:\n")
    print(yaypkg)

    writelog(text="Successfully decoded package list: yaypkg")

    print(f"Found in Snap Store:\n")
    print(snappkg)

    writelog(text="Successfully decoded package list: snappkg")

    print(f"Found in FlatHub:\n")
    print(flatpkg)

    writelog(text="Successfully decoded package list: flatpkg")


def systemupdate():

    if len(sys.argv) == 2:

        writelog(text="Updating packages")
        print(f"\nSyncing...\n")
        time.sleep(1)

        print("[Warning] PKG needs sudo priveleges to update your system!")
        writelog(text="Asking for sudo priveleges!")

        subprocess.run("sudo -v",shell=True,check=True)

        print(f"\nUpdating packages in Arch repos...\n")

        writelog(text="Updating packages in Arch repos...")

        subprocess.run(fr"paru --noconfirm 2>&1 | sed 's/\x1b\[[0-9;]*[A-Za-z]//g' >> logs/{log}",shell=True,capture_output=True,check=True)

        print(f"Updating snap packages...\n")
        writelog(text="Updating snap packages...")

        subprocess.run(f"sudo snap refresh >> logs/{log}",shell=True,capture_output=True,check=True)

        print(f"Updating Flatpak packages...\n")
        writelog(text="Updating Flatpak packages...")

        subprocess.run(f"flatpak update -y --noninteractive >> logs/{log}",shell=True,capture_output=True,check=True)

        print(f"Running post-update hooks...\n")
        writelog(text="Update finished successfully!")

        print(f"--Generating initramfs...")
        writelog(text="Running mkinitcpio...")
        print(f" Done!\n")

        subprocess.run(f"sudo mkinitcpio -P >> logs/{log}",shell=True,check=True, capture_output=True)

        print(f"--Updating GRUB...")
        writelog(text="Running grub-mkconfig...")

        isgrubinstalled = False
        result = os.listdir("/boot")

        for i in result:
            if i == "grub":
                isgrubinstalled = True
            else:
                continue

        if isgrubinstalled:
            writelog(text="Grub is installed! Regenerating config...")
            subprocess.run(
                f"sudo grub-mkconfig -o /boot/grub/grub.cfg >> logs/{log}",
                shell=True,
                check=True,
                capture_output=True
            )
            print(f" Done!\n")
        else:
            writelog(text="Grub is not installed! Skipping...")
            print(f"Grub is not installed! Skipping...\n")
            pass

        print(f"Post-update hooks finished successfully!\n")
        writelog(text="Post-update hooks finished successfully!")

        subprocess.run("sudo -k", shell=True, check=True, capture_output=True)

        print(f"System update and posthooks are finished successfully!")
        writelog(text="System update and posthooks are finished successfully!")

        print(f"Do you want to reboot?")
        print(f"[Y/n]\n")

        choice = input("Your choice: ")

        if choice == "Y" or choice == "y" or choice == "" or choice == "\n":
            writelog(text="Rebooting...")
            subprocess.run("reboot", shell=True, check=True)
        else:
            pass

    elif sys.argv[2] == "--self":

        writelog(text="Asked to self-update")
        updatepkg()


def choose():

    isitgood = True

    if sys.argv[1] == "-V" or sys.argv[1] == "-v":

        print(f"\nPKG v1.1.2 by TheLinuxDragon")
        print(f"\nOfficial repository: https://github.com/themythicdragonultra-source/pkg-installer")

        writelog(text="Version displayed successfully. Starting printusage...")
        printusage()

    elif sys.argv[1] == "-U" or sys.argv[1] == "-u":

        writelog(text="Started systemupdate")
        systemupdate()

    elif sys.argv[1] == "add":

        packages = preparepackages()
        writelog(text="Packages prepared successfully!")

        writelog(text="Started addpkg")
        pkg(pkglist=packages, mode="add")

    elif sys.argv[1] == "rm":

        packages = preparepackages()
        writelog(text="Packages prepared successfully!")

        writelog(text="Started rmpkg")
        pkg(pkglist=packages, mode="remove")

    elif sys.argv[1] == "find":

        packages = preparepackages()
        writelog(text="Packages prepared successfully!")

        writelog(text="Started findpkg")
        findpkg(pkglist=packages)

    elif sys.argv[1] == "list":

        writelog(text="Started listpkg")
        listpkg()

    elif sys.argv[1] == "clear":

        print(f"\nCleaning PKG permanent storage...")
        writelog(text="Cleaning PKG permanent storage...")

        time.sleep(1)

        os.chdir(os.path.expanduser("~"))
        subprocess.run("rm -rf .pkg >> /dev/null", shell=True)

        print(f"\nCleaning PKG cache...\n")
        time.sleep(1)

        subprocess.run("rm -rf .cache/pkg >> /dev/null", shell=True)
        subprocess.run("rm -rf .config/pkg >> /dev/null", shell=True)

    else:

        writelog(text="Unknown command. Started printusage")
        printusage()

        isitgood = False

    return isitgood


def printusage():

    writelog(text="Showed junk output Usage:...")

    print(f"\nUsage:")
    print("pkg Flag package-name")
    print("Flags:")
    print("-V - PKG version")
    print("-U - Update PKG")
    print("add - Install package")
    print("rm - Remove package (delete)")
    print("clear - Cleans PKG cache")
    print("find - Find packages by name")
    print(f"list - List all installed packages")


# ======================================================================================
# MAIN
#=======================================================================================

checkstorage()
os.chdir(os.path.expanduser("~/.pkg"))

log = preparelogs()
subprocess.run(f"touch cache/logs/{log} >> /dev/null", shell=True)

getupdates()
writelog(text="Basic subsystems are initialized!")

# Checking what you've chosen and was everything good
isgood = choose()

if isgood == True:

    sys.exit(0)

else:

    sys.exit(1)




