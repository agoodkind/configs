#!/bin/sh
# This script creates a persistent volume directory under the HDD bulk mount on an r640 storage server.
set -eu
mkdir -m 0777 -p "${VOL_DIR}"
chmod 700 "${VOL_DIR}/.."
