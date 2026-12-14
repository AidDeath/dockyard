#!/bin/sh
# Extract the plasmoid's translatable strings into po/plasma_applet_dev.aryan.dock.pot.
#
# Usage: ./Messages.sh
#
# Translators work on po/<lang>.po; build-translations.sh turns those into the .mo files
# that ship inside the package (package/translations/<lang>/LC_MESSAGES/).
#
# The domain is Plasma's convention for applets, plasma_applet_<plugin id>; Plasma sets
# it when it loads the applet, so the QML only needs plain i18n() calls.
set -eu
cd "$(dirname "$0")"

domain=plasma_applet_dev.aryan.dock
podir=po
mkdir -p "$podir"

files=$(find package/contents/ui -name '*.qml' -o -name '*.js' | sort)

# shellcheck disable=SC2086
${XGETTEXT:-xgettext} \
    --from-code=UTF-8 \
    --language=JavaScript \
    --add-comments=TRANSLATORS: \
    --keyword=i18n:1 \
    --keyword=i18nc:1c,2 \
    --keyword=i18np:1,2 \
    --keyword=i18ncp:1c,2,3 \
    --package-name=Dockyard \
    --package-version="$(sed -n 's/.*"Version": "\([^"]*\)".*/\1/p' package/metadata.json)" \
    --copyright-holder="Dockyard contributors" \
    --msgid-bugs-address="https://github.com/aryansoni57/dockyard/issues" \
    -o "$podir/$domain.pot" \
    $files

printf 'extracted %s strings into %s\n' \
    "$(grep -c '^msgid ' "$podir/$domain.pot")" "$podir/$domain.pot"
