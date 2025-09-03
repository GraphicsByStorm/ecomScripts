#!/bin/bash

# Get list of removable USB drives
echo "Available removable drives:"
echo

# Build a menu of drives with basic info
mapfile -t drives < <(lsblk -o NAME,HOTPLUG,TYPE,MOUNTPOINT,SIZE,MODEL -dn | awk '$2 == 1 && $3 == "disk"')

if [ ${#drives[@]} -eq 0 ]; then
    echo "No removable drives found."
    exit 1
fi

for i in "${!drives[@]}"; do
    dev="/dev/$(echo ${drives[$i]} | awk '{print $1}')"
    info=$(echo ${drives[$i]} | cut -d' ' -f1- --complement)
    echo "$i) $dev $info"
done

echo
read -p "Enter the number of the drive to unmount and power off: " choice

if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -ge "${#drives[@]}" ]; then
    echo "Invalid selection."
    exit 1
fi

selected="/dev/$(echo ${drives[$choice]} | awk '{print $1}')"

# Unmount and power off
echo "Unmounting and powering off $selected..."
udisksctl unmount -b "${selected}1" 2>/dev/null
udisksctl power-off -b "$selected"

echo "Done."
