#!/usr/bin/bash
# This script allows one to get, in one go, a shell in a container, or run a
# comand in a container.
#
# This is useful when debugging os functions. One creates a .scm file using
# the function, and give this scm file to this script, along with a command
# that will tell whether the intended effects happened or not.
set -euxo pipefail

CONTAINER_SCM="$1"
if [ -z ${2+x} ]
then
    CMD=("/run/current-system/profile/bin/bash" "--login")
else
    CMD=("/run/current-system/profile/bin/bash" "-lc" "$2")
fi


CONTAINER_SCRIPT=$(guix system container "$CONTAINER_SCM")
#CONTAINER_SCRIPT=$(guix system container --network "$CONTAINER_SCM")

sudo echo Caching sudo passwd

sudo $CONTAINER_SCRIPT &
SUDO_PID=$!
# ugly, but I can't get the output of (explain pid). I don't understand
# why. It appears on screen but can't be redirected...
# So I inspect the few processes spawned by the above command
# and find the pid of shepherd, which is pid 1 in the container
sleep 2  # This part is indeed very ugly, we must wait for shepherd to exist
CONTAINER_PID=$(pstree -ap | grep "$SUDO_PID" -A 5 | grep -shepherd, | grep -Eo '[0-9]+' \
    | head -n1)
sudo guix container exec "$CONTAINER_PID" "${CMD[@]}"
sudo kill "$CONTAINER_PID"
sleep 2  # Asking nicely often isn't enough
sudo kill -9 "$CONTAINER_PID"
