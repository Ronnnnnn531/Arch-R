#!/bin/bash

ROMS_ROOT="/storage/roms"
[ -d "/roms" ] && [ ! -d "/storage/roms/psx" ] && ROMS_ROOT="/roms"

if [ ! -d "$ROMS_ROOT" ]; then
    echo "ERROR: ROMs folder not found at $ROMS_ROOT"
    sleep 4
    exit 1
fi

echo "Scanning $ROMS_ROOT for multi-disc games..."
shopt -s nullglob nocaseglob
created_count=0

for ROM_DIR in "$ROMS_ROOT"/*; do
    [ -d "$ROM_DIR" ] || continue
    dir_name="$(basename "$ROM_DIR")"

    case "${dir_name,,}" in
        bios|ports|themes|videos|bezels|saves|states|screenshots) continue ;;
    esac

    cd "$ROM_DIR" || continue
    HIDDEN_DIR="$ROM_DIR/.discs"

    # Match Disc 1 / Disk 1 / CD 1 / CD1 across .chd, .cue, .iso, and .gdi
    for disc1 in *.{chd,cue,iso,gdi}; do
        [ -f "$disc1" ] || continue

        if ! echo "$disc1" | grep -qiE '(\(|\[|[[:space:]_-])(disc|disk|cd)[[:space:]_-]*0?1(\)|\]|\.)'; then
            continue
        fi

        base_name=$(echo "$disc1" | sed -E 's/[[:space:]_-]*(\(|\[)?([Dd]isc|[Dd]isk|[Cc][Dd])[[:space:]_-]*0?1(\)|\])?.*//')
        [ -z "$base_name" ] && continue

        m3u_file="$ROM_DIR/${base_name}.m3u"
        [ -f "$m3u_file" ] && continue

        mkdir -p "$HIDDEN_DIR"
        : > "$m3u_file"

        disc1_stem="${disc1%.*}"
        if [ -f "$ROM_DIR/${disc1_stem}.srm" ] && [ ! -f "$ROM_DIR/${base_name}.srm" ]; then
            cp -n "$ROM_DIR/${disc1_stem}.srm" "$ROM_DIR/${base_name}.srm"
        fi

        for disc in "${base_name}"*.{chd,cue,iso,gdi}; do
            [ -f "$disc" ] || continue
            if ! echo "$disc" | grep -qiE '(\(|\[|[[:space:]_-])(disc|disk|cd)[[:space:]_-]*0?[0-9]+(\)|\]|\.)'; then
                continue
            fi

            if [[ "${disc,,}" == *.cue ]]; then
                while IFS= read -r bin_name; do
                    bin_name="${bin_name%$'\r'}"
                    [ -f "$ROM_DIR/$bin_name" ] && mv -f "$ROM_DIR/$bin_name" "$HIDDEN_DIR/"
                done < <(grep -i '^FILE ' "$disc" | sed -E 's/^FILE[[:space:]]+"([^"]+)".*/\1/I')
            fi

            if [[ "${disc,,}" == *.gdi ]]; then
                while IFS= read -r track_file; do
                    track_file="${track_file%$'\r'}"
                    [ -f "$ROM_DIR/$track_file" ] && mv -f "$ROM_DIR/$track_file" "$HIDDEN_DIR/"
                done < <(awk 'NR>1 {if (match($0, /"[^"]+"/)) print substr($0, RSTART+1, RLENGTH-2); else print $5}' "$disc")
            fi

            mv -f "$disc" "$HIDDEN_DIR/"
            echo ".discs/$disc" >> "$m3u_file"
        done

        echo "Created: $dir_name/${base_name}.m3u"
        ((created_count++))
    done

    # Clean up stale disc entries in gamelist.xml (resilient to malformed XML entities)
    if [ -f "$ROM_DIR/gamelist.xml" ]; then
        /usr/bin/python3 - "$ROM_DIR" << 'EOF'
import os, sys, re

rom_dir = sys.argv[1]
gl_path = os.path.join(rom_dir, "gamelist.xml")

with open(gl_path, "r", encoding="utf-8", errors="ignore") as f:
    content = f.read()

def process_game_block(match):
    block = match.group(0)
    path_m = re.search(r'<path>(.*?)</path>', block, flags=re.S)
    if not path_m:
        return block

    raw_path = path_m.group(1).strip()
    rel_path = raw_path[2:] if raw_path.startswith("./") else raw_path
    full_path = os.path.join(rom_dir, rel_path)

    # Keep untouched if the file still exists in root
    if os.path.exists(full_path):
        return block

    # Check if this was Disc 1 and now has a matching .m3u
    base = re.sub(r'[\s_-]*(\(|\[)?(disc|disk|cd)[\s_-]*0?1(\)|\])?.*', '', rel_path, flags=re.I)
    m3u_rel = base + ".m3u"
    if os.path.exists(os.path.join(rom_dir, m3u_rel)):
        block = re.sub(r'<path>.*?</path>', f'<path>./{m3u_rel}</path>', block, count=1, flags=re.S)
        block = re.sub(
            r'(<name>)(.*?)(</name>)',
            lambda m: m.group(1) + re.sub(r'[\s_-]*(\(|\[)?(disc|disk|cd)[\s_-]*0?1(\)|\])?.*', '', m.group(2), flags=re.I).strip() + m.group(3),
            block,
            count=1,
            flags=re.S
        )
        return block

    # Otherwise remove Disc 2, 3, 4... or orphaned entries
    return ""

new_content = re.sub(r'<game\b[^>]*>.*?</game>', process_game_block, content, flags=re.S)
# Clean up leftover blank lines
new_content = re.sub(r'\n\s*\n+', '\n', new_content)

if new_content != content:
    with open(gl_path, "w", encoding="utf-8") as f:
        f.write(new_content)
    print(f"Cleaned gamelist.xml in {os.path.basename(rom_dir)}")
EOF
    fi
done

echo "Done! Restarting launcher to reload clean game list..."
sleep 2

# Restart the frontend cleanly so it doesn't overwrite our cleaned gamelist.xml on exit
systemctl restart archr-launcher >/dev/null 2>&1 || systemctl restart emulationstation >/dev/null 2>&1 || pkill -9 emulationstation >/dev/null 2>&1
exit 0
