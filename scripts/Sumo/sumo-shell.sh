#!/usr/bin/env bash
set -euo pipefail

CONFIG_PATH="${1:-./videos.json}"
COOKIES_PATH="${2:-~/Downloads/cookies.txt}"

if ! YT_DLP=$(command -v yt-dlp); then
    echo "Error: yt-dlp not found in PATH" >&2
    exit 1
fi

if [[ ! -f "$CONFIG_PATH" ]]; then
    echo "Error: config file not found: $CONFIG_PATH" >&2
    exit 1
fi

if ! command -v jq &>/dev/null; then
    echo "Error: jq is required (pacman -S jq)" >&2
    exit 1
fi

output_dir=$(jq -r '.output_directory' "$CONFIG_PATH")
year=$(jq -r '.year' "$CONFIG_PATH")
episode=$(jq -r '.start_episode' "$CONFIG_PATH")
url_count=$(jq '.urls | length' "$CONFIG_PATH")

if [[ "$url_count" -eq 0 ]]; then
    echo "Error: no URLs found in config." >&2
    exit 1
fi

mkdir -p "$output_dir"

echo "Starting downloads..."
echo "Year: $year"
echo "Starting episode: $episode"
echo "Total URLs: $url_count"
echo ""

while IFS= read -r url; do
    base_name=$(printf "S%sE%03d" "$year" "$episode")
    output_template="${output_dir}/${base_name}.%(ext)s"

    echo "Episode $episode -> $url"
    echo "Output: $output_template"

    "$YT_DLP" \
        --cookies "$COOKIES_PATH" \
        -f "bv+ba/b" \
        --remux-video mkv \
        --js-runtimes node \
        -o "$output_template" \
        "$url"

    exit_code=$?
    if [[ $exit_code -ne 0 ]]; then
        echo "Warning: yt-dlp failed for episode $episode (URL: $url) with exit code $exit_code" >&2
    else
        echo "Episode $episode completed."
    fi

    echo ""
    ((episode++))
done < <(jq -r '.urls[]' "$CONFIG_PATH")

echo "All downloads attempted."
