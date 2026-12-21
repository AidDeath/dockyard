#!/bin/sh
# Add or remove a launcher from the pinned list of the first Task Manager applet.
# The dock follows that applet by default (appsFromTaskManager), so a pin dropped
# on the dock would otherwise vanish on the next launcher poll.
#
# Usage: taskmanager-launcher-edit.sh add|remove <launcher entry>
#   entry: applications:name.desktop, preferred://..., or a file:// URL
set -eu

action=${1:-}
entry=${2:-}
[ -n "$entry" ] || exit 0

# TasksModel stores launchers as applications:name.desktop.
case $entry in
    file://*) entry="applications:$(basename "${entry#file://}")" ;;
esac

file="${XDG_CONFIG_HOME:-$HOME/.config}/plasma-org.kde.plasma.desktop-appletsrc"
[ -r "$file" ] || exit 0

current=$(awk '
/^\[/ { sec = $0; ing = (base != "" && sec == base "[Configuration][General]"); next }
/^plugin=org\.kde\.plasma\.(icontasks|taskmanager)$/ { base = sec }
ing && /^launchers=/ { sub(/^launchers=/, ""); print; exit }
' "$file")
[ -n "$current" ] || exit 0

new=$(printf '%s\n' "$current" | tr ',' '\n' | awk -v entry="$entry" -v action="$action" '
    $0 == "" { next }
    $0 == entry { seen = 1; if (action == "remove") next }
    { print }
    END { if (action == "add" && !seen) print entry }
' | paste -sd, -)

[ "$new" = "$current" ] && exit 0

# Write through plasmashell: it owns the applet and reloads it after writeConfig.
script="for (const c of panels().concat(desktops())) for (const w of c.widgets('org.kde.plasma.icontasks').concat(c.widgets('org.kde.plasma.taskmanager'))) { w.currentConfigGroup = ['General']; w.writeConfig('launchers', '$new'); }"
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell \
    --method org.kde.PlasmaShell.evaluateScript "$script" >/dev/null 2>&1 || true
