#!/bin/sh
# This script removes a persistent volume directory under the HDD bulk mount on an r640 storage server.
set -eu
rm -rf "${VOL_DIR}"
