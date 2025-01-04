#!/bin/bash

# Log file
LOG_FILE="distro_checker.log"

# Define an associative array with distro configurations
declare -A distros

# Arch

distros["ArchLinux"]=$(cat <<EOF
url="https://archlinux.org/download/"
opts="--compressed"
regex="(?<=<strong>Current Release:</strong> ).*?(?=</li>)"
EOF
)

distros["CachyOS"]=$(cat <<EOF
url="https://cachyos.org/download/"
opts="--compressed"
regex="(?<=https://cdn77.cachyos.org/ISO/desktop/).*?(?=/cachyos-desktop-linux-)"
EOF
)

distros["EndeavourOS"]=$(cat <<EOF
url="https://endeavouros.com/"
opts="--compressed"
regex="(?<=<a href=\"https://mirrors.gigenet.com/endeavouros/iso/EndeavourOS_Endeavour_neo-).*?(?=.iso\">Download</a>)"
EOF
)

distros["Garuda"]=$(cat <<EOF
url="https://iso.builds.garudalinux.org/iso/latest/garuda/dr460nized/latest.iso?r2=1"
opts="--head"
regex="(?<=location: https://iso.builds.garudalinux.org/iso/garuda/dr460nized/).*?(?=/garuda-dr460nized-linux-zen-)"
EOF
)

distros["Manjaro"]=$(cat <<EOF
url="https://manjaro.org/products/download/x86"
opts="-L"
regex="(?<=<a href=\"https://download.manjaro.org/kde/).*?(?=/manjaro-kde-)"
EOF
)

# Debian

distros["Debian"]=$(cat <<EOF
url='https://www.debian.org/CD/http-ftp/#stable'
opts='--compressed'
regex='(?<=the current release of the "stable" USB/CD/DVD images is <strong>).*?(?=</strong>)'
EOF
)

distros["CommodoreOS"]=$(cat <<EOF
url='https://www.commodoreos.net/CommodoreOS.aspx'
opts='--compressed'
regex='(?<=<a href="Downloads/CommodoreOS-).*?(?=.torrent")'
EOF
)

distros["elementaryOS"]=$(cat <<EOF
url='https://elementary.io/'
opts='--compressed'
regex='(?<=/elementaryos-).*?(?=.iso">Download</a>)'
EOF
)

distros["Kali"]=$(cat <<EOF
url='https://www.kali.org/get-kali/#kali-installer-images'
opts='--compressed'
regex='(?<=<a href=https://cdimage.kali.org/kali-).*?(?=/kali-linux-)'
EOF
)

distros["LinuxMint"]=$(cat <<EOF
url='https://linuxmint.com/edition.php?id=316'
opts='--compressed'
regex='(?<=<a href="https://mirror.csclub.uwaterloo.ca/linuxmint/stable/).*?(?=/linuxmint-)'
EOF
)

distros["MXLinux"]=$(cat <<EOF
url='https://mxlinux.org/download-links/'
opts='--compressed'
regex='(?<=Current Release: MX-).*?(?=</h2>)'
EOF
)

distros["ParrotSecurity"]=$(cat <<EOF
url='https://parrotsec.org'
opts='--compressed'
regex='(?<=href="/download/">Download ParrotOS ).*?(?=</a>)'
EOF
)

distros["Pop!_OS"]=$(cat <<EOF
url='https://github.com/orgs/pop-os/projects/21'
opts='--compressed'
regex='(?<=<title>Pop!_OS ).*?(?= · GitHub</title>)'
EOF
)

distros["OSGeoLive"]=$(cat <<EOF
url='https://live.osgeo.org/en/download.html'
opts='--compressed'
regex='(?<=<p>The latest stable release is OSGeoLive ).*?(?= and can be downloaded from:</p>)'
EOF
)

distros["Q4OS"]=$(cat <<EOF
url='https://q4os.org/downloads1.html'
opts='--compressed'
regex='(?<=q4os-).*?(?=-x64.r1.iso<br />)'
EOF
)

distros["Tails"]=$(cat <<EOF
url='https://tails.net/install/download/index.en.html'
opts='--compressed'
regex='(?<=https://download.tails.net/tails/stable/tails-amd64-).*?(?=/tails-amd64-)'
EOF
)

distros["UbuntuLTS"]=$(cat <<EOF
url='https://ubuntu.com/download/desktop'
opts='--compressed'
regex='(?<=href="/download/desktop/thank-you\?version=).*?(?=&amp;architecture=amd64&amp;lts=true")'
EOF
)

distros["Ubuntu"]=$(cat <<EOF
url='https://ubuntu.com/download/desktop'
opts='--compressed'
regex='(?<=href="/download/desktop/thank-you\?version=).*?(?=&amp;architecture=amd64")'
EOF
)

distros["UbuntuStudioLTS"]=$(cat <<EOF
url='https://ubuntustudio.org/download/'
opts='--compressed'
regex='(?<=<h2>Ubuntu Studio )\d+\.\d+(?:\.\d+)?(?= LTS</h2>)'
EOF
)

distros["UbuntuStudio"]=$(cat <<EOF
url='https://ubuntustudio.org/download/'
opts='--compressed'
regex='(?<=<h2>Ubuntu Studio )\d+\.\d+(?:\.\d+)?(?=</h2>)'
EOF
)

distros["Wubuntu"]=$(cat <<EOF
url='https://wubuntu.org/download/'
opts='--compressed'
regex='(?<=<strong>Wubuntu ).*?(?= LTS)'
EOF
)

# Fedora

distros["Fedora"]=$(cat <<EOF
url='https://fedoraproject.org/workstation/download'
opts='-L'
regex='(?<=<a href="https://download.fedoraproject.org/pub/fedora/linux/releases/).*?(?=/Workstation/x86_64/iso/)'
EOF
)

distros["AlmaLinux"]=$(cat <<EOF
url='https://almalinux.org/get-almalinux/'
opts='--compressed'
regex='(?<=<a href=https://repo.almalinux.org/almalinux/).*?(?=/isos/x86_64/AlmaLinux-.*-x86_64-dvd.iso>)'
EOF
)

distros["Qubes"]=$(cat <<EOF
url='https://www.qubes-os.org/downloads/'
opts='--compressed'
regex='(?<=">Qubes OS ).*?(?=</h3>)'
EOF
)

# Other

distros["Alpine"]=$(cat <<EOF
url='https://www.alpinelinux.org/downloads/'
opts='--compressed'
regex='(?<=<p>Current Alpine Version <strong>).*?(?=</strong>)'
EOF
)

distros["openSUSELEAP"]=$(cat <<EOF
url='https://get.opensuse.org/leap/'
opts='-L'
regex='(?<=<meta http-equiv="refresh" content="0; url=/leap/).*?(?=/" />)'
EOF
)

distros["RaspberryPiOS"]=$(cat <<EOF
url='https://downloads.raspberrypi.com/raspios_arm64/release_notes.txt'
opts='--compressed'
regex='^\d{4}-\d{2}-\d{2}(?=:)'
EOF
)

# Function to fetch and extract version information
fetch_version() {
  local url=$1
  local opts=$2
  local regex=$3

  # Log the curl command
  echo "Executing: curl $opts -s \"$url\"" >> "$LOG_FILE"

  curl $opts -s "$url" | grep -oP -m1 "$regex"
}

# Main script
echo "Fetching version info..."
echo

#for distro in "${!distros[@]}"; do
for distro in $(printf "%s\n" "${!distros[@]}" | sort); do
  # Read the configuration into variables
  eval "${distros[$distro]}"

  # Fetch version info
  version=$(fetch_version "$url" "$opts" "$regex")

  # Output result
  if [[ -n $version ]]; then
    echo "$distro: $version"
  else
    echo "$distro: N/A"
  fi
done
