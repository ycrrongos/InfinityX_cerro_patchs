#!/vendor/bin/sh
# Seed Settings.Secure.hide_applist from vendor list (stealth builds only).
# Migrate legacy persist.sys.pixelprops.* to persist.sys.infinity.spx.* when stealth is on.

HIDE_LIST=/product/etc/infinity/stealth_hide_packages.txt

migrate_spx_prop() {
    old="$1"
    new="$2"
    val=$(getprop "$old" 2>/dev/null)
    [ -n "$val" ] || return 0
    cur=$(getprop "$new" 2>/dev/null)
    [ -z "$cur" ] && setprop "$new" "$val"
}

if [ "$(getprop ro.infinity.stealth)" = "1" ]; then
    migrate_spx_prop persist.sys.pixelprops persist.sys.infinity.spx
    migrate_spx_prop persist.sys.pixelprops.gms persist.sys.infinity.spx.gms
    migrate_spx_prop persist.sys.pixelprops.gphotos persist.sys.infinity.spx.gphotos
    migrate_spx_prop persist.sys.pixelprops.qsb persist.sys.infinity.spx.qsb
    migrate_spx_prop persist.sys.pixelprops.vending persist.sys.infinity.spx.vending
    migrate_spx_prop persist.sys.pixelprops.snap persist.sys.infinity.spx.snap
    migrate_spx_prop persist.sys.pixelprops.netflix persist.sys.infinity.spx.netflix
fi

[ -f "$HIDE_LIST" ] || exit 0

current=$(settings get secure hide_applist 2>/dev/null)
if [ -n "$current" ] && [ "$current" != "null" ] && [ "$current" != "," ]; then
    exit 0
fi

pkgs=""
while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
        ""|"#"*) continue ;;
    esac
  # trim spaces
    line=$(echo "$line" | tr -d ' \t\r')
    [ -z "$line" ] && continue
    if [ -z "$pkgs" ]; then
        pkgs="$line"
    else
        pkgs="$pkgs,$line"
    fi
done < "$HIDE_LIST"

[ -n "$pkgs" ] || exit 0
settings put secure hide_applist "$pkgs"
