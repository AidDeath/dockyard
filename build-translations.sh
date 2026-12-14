#!/bin/sh
# Compile the translations into the plasmoid package: po/<lang>.po becomes
# package/translations/<lang>/LC_MESSAGES/plasma_applet_dev.aryan.dock.mo.
#
# Plasma registers <package>/translations as the locale directory for the applet's
# translation domain when it loads the applet, so the i18n() calls in the QML find
# these files wherever the package is installed.
#
# Usage: ./build-translations.sh       (install.sh and build-plasmoid.sh call it)
set -eu
cd "$(dirname "$0")"

domain=plasma_applet_dev.aryan.dock

for po in po/*.po; do
    [ -e "$po" ] || continue
    lang=$(basename "$po" .po)
    dir="package/translations/$lang/LC_MESSAGES"
    mkdir -p "$dir"
    # No --check: QML placeholders such as "%1%" are not C printf directives.
    msgfmt --statistics --output-file="$dir/$domain.mo" "$po" 2>&1 | sed "s/^/$lang: /"
done
