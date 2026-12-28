#!/usr/bin/bash

################################################################################
# Flux Polymath process monitor for Niri (scrollable, tiling Wayland compositor)
# The main purpose is to allow for automatic profile detection on Niri
#
# On a high level, this script:
# - Uses the Niri IPC to query the open and focused windows, using the app_id as
#   the primary identifier
# - Does some post-processing on the active windows
# - Sends this information via DBus, with the intention for Polymath's
#   processMonitorBridge.sh to pick these changes up
################################################################################

set -u

# Details for the DBus call
readonly DESTINATION="org.waylandProcessMonitor.KWin"
readonly OBJECT_PATH="/waylandProcessMonitor/window"
readonly INTERFACE="org.waylandProcessMonitor.KWin"

send_dbus() {
    local method=$1
    local payload=$2

    echo "Sending ${method} with payload ${payload}"

    dbus-send --session \
        --dest="$DESTINATION" \
        "$OBJECT_PATH" \
        "$INTERFACE.$method" \
        string:"$payload"
}

# Query Niri for the list of running windows
# Send the list via DBus
update_open_windows() {
    # The output is a JSON list of app_ids, like:
    # ["org.kde.konsole","com.microsoft.VSCode","org.kde.konsole","firefox"]
		local apps

		apps="$(niri msg --json windows \
            | jq --compact-output '[.[].app_id]')"

    # Don't update if there's nothing, or if the result hasn't changed
    [ -z "${apps}" ] || [ "${apps}" = "${last_snapshot}" ] && return

    last_snapshot=${apps}
    send_dbus OpenAppsSnapshot "${apps}"
}

# Query Niri for the currently-focused window
# Format and send via DBus
update_active_window() {
    local focused payload

    # The output is a single string without quotes, like: org.kde.konsole
    focused=$(niri msg --json focused-window \
              | jq --raw-output --compact-output '.app_id // null')

    # There may not be a focused window, in which case do nothing
    [ -z "${focused}" ] || [ "${focused}" = null ] && return

    # Format the payload according to what processMonitorBridge.sh expects
		# TODO: processMonitorBridge.sh may or may not get updated so this doesn't
		# need to happen
		# Stripping spaces is idempotent, but formatting the JSON isn't
    payload="${focused// /}"
    payload=$(jq --null-input --compact-output --arg app "${focused}" '{process: $app}')

    send_dbus ActiveAppChanged "${payload}"
}

update() {
    update_open_windows
    update_active_window
}

# Keep track of the last set of running windows
# Always start empty so we send on startup
last_snapshot=
# Send an initial state
update

# Watch the Niri IPC for changes to the active window
niri msg --json event-stream |
while IFS= read -r event; do
    case "${event}" in
        # WindowFocusChanged is the main event to watch for
        # WindowOpenedOrChanged may occur without WindowFocusChanged when a new
        # window is opened
        # Other events to consider:
        # * WorkspaceActiveWindowChanged
        *WindowOpenedOrChanged*|*WindowFocusChanged*)
            update
            ;;
    esac
done
