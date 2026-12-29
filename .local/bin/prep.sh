#!/bin/bash

push.sh
find ~/build/* -type d -exec rm -rf {} \;

date; time sudo fstrim -v /

sudo umount /dev/sda?
date; time sudo dd if=/dev/nvme0n1 of=/dev/sda bs=4M conv=sparse status=progress
date; sync
exit
