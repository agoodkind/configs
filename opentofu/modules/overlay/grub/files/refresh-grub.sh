#!/bin/sh

set -eu

update-grub
proxmox-boot-tool refresh
