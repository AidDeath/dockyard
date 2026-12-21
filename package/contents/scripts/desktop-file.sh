#!/bin/sh
# Print the path of the .desktop file behind a launcher entry, for drag and drop.
# Accepts file:// URLs, applications:name.desktop and the preferred:// targets.
set -eu

entry=${1:-}

resolve_name() {
    name=${1:-}
    [ -n "$name" ] || return 0
    case $name in
        *.desktop) ;;
        *) name=$name.desktop ;;
    esac
    {
        printf '%s\n' "${XDG_DATA_HOME:-$HOME/.local/share}/applications"
        printf '%s\n' "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | tr ':' '\n' | sed 's|/*$|/applications|'
        printf '%s\n' "$HOME/.local/share/flatpak/exports/share/applications"
        printf '%s\n' "/var/lib/flatpak/exports/share/applications"
    } | while IFS= read -r dir; do
        if [ -f "$dir/$name" ]; then
            printf '%s\n' "$dir/$name"
            break
        fi
    done
}

case $entry in
    file://*)
        file=${entry#file://}
        [ -f "$file" ] && printf '%s\n' "$file"
        exit 0
        ;;
    preferred://browser)
        name=$(xdg-settings get default-web-browser 2>/dev/null || true)
        [ -n "$name" ] || name=$(kreadconfig6 --file kdeglobals --group General --key BrowserApplication 2>/dev/null || true)
        resolve_name "$name"
        ;;
    preferred://filemanager)
        resolve_name "$(xdg-mime query default inode/directory 2>/dev/null || true)"
        ;;
    preferred://emailclient)
        resolve_name "$(xdg-mime query default x-scheme-handler/mailto 2>/dev/null || true)"
        ;;
    applications:*)
        resolve_name "${entry#applications:}"
        ;;
esac

exit 0
