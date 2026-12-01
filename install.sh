#!/bin/bash
ID_USER="$(id -u)"

if [ "${ID_USER}" != "0" ]; then
    echo "error: You must be root"
    exit 1
fi

echo "installing depend"
apt update -y && apt install -y dkms build-essential linux-headers-amd64 linux-source-6.12

echo "removing old entry"
dkms remove saa7134-hmvc5100/1.0 || { echo "dkms not installed."; }
rm -rvf /usr/src/saa7134-hmvc5100-1.0/

echo "creating directory and copying files"
mkdir -p /usr/src/saa7134-hmvc5100-1.0/
cp -vf Makefile /usr/src/saa7134-hmvc5100-1.0/
cp -vf dkms.conf /usr/src/saa7134-hmvc5100-1.0/
cp -vf prepare.sh /usr/src/saa7134-hmvc5100-1.0/
chmod +x /usr/src/saa7134-hmvc5100-1.0/prepare.sh

echo "build and install dkms"
dkms add saa7134-hmvc5100/1.0
dkms install saa7134-hmvc5100/1.0 || { echo "error: install failed."; exit 1; }

echo "done"
echo "Notice: If the original saa7134 driver is currently causing a conflict, you can easily resolve this by restarting your PC."
exit 0