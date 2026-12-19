#!/usr/bin/env bash
# Static site for GitHub Pages: the documents are converted to HTML pages with pandoc
# (Needs pandoc (apt-get install pandoc))
#
# Example: Build/buildPages.sh --out-dir /tmp/site

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out_dir="$root/.pages"

while [ $# -gt 0 ]; do
    case $1 in
        --out-dir)
            [ $# -ge 2 ] || { echo "$1 needs a value" >&2; exit 1; }
            out_dir=$2
            shift 2
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

command -v pandoc > /dev/null || { echo "pandoc is not found in PATH. Install it (apt-get install pandoc)." >&2; exit 1; }

rm -rf "$out_dir"
mkdir -p "$out_dir"
cp "$root/Docs/preview.png" "$out_dir/"

pages="index.html|en||$root/README.md
README_RU.html|ru||$root/Docs/README_RU.md
USAGE.html|en|BitHive: Installation and setup guide|$root/USAGE.md
USAGE_RU.html|ru|BitHive: Руководство по установке и настройке|$root/Docs/USAGE_RU.md
PRIVACY.html|en||$root/PRIVACY.md
PRIVACY_RU.html|ru||$root/Docs/PRIVACY_RU.md"

# page|language|page title (empty = the first heading of the document)|source file. README.md becomes the site index.
while IFS='|' read -r page lang title src; do
    [ -f "$src" ] || { echo "Missing source: $src" >&2; exit 1; }
    [ -n "$title" ] || title="$(grep -m 1 -E '^# ' "$src" | sed -E 's/^#+ *//; s/[[:space:]]+$//')"
    [ -n "$title" ] || { echo "No top-level heading in $src" >&2; exit 1; }
    echo "==> $page ($lang) <- ${src#"$root"/}"
    # pandoc keeps the links as they are, the markdown targets become site pages
    pandoc --standalone --from=gfm --to=html5 \
        --metadata lang="$lang" --metadata pagetitle="$title" \
        --include-in-header="$root/Build/pages_header.html" \
        "$src" \
        | sed -E \
            -e 's#href="(\.\./|\./|Docs/)?(README_RU|USAGE_RU|USAGE|PRIVACY_RU|PRIVACY)\.md"#href="\2.html"#g' \
            -e 's#href="(\.\./|\./|Docs/)?README\.md"#href="index.html"#g' \
            -e 's#(href|src)="(\.\./|\./)?(Docs/)?preview\.png"#\1="preview.png"#g' \
            -e 's#<table>#<div class="table-wrap"><table>#g' -e 's#</table>#</table></div>#g' \
            > "$out_dir/$page"
done <<< "$pages"

echo "Site is written to $out_dir"
