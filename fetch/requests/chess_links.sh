#!/bin/bash
# Koppelt de uuid van elke partij aan de gewone chess.com-link.
U=fkleinobbink; UA="schaakanalyse (username: $U)"; OUT=fetch/out/chess
: > "$OUT/links.tsv"
for url in $(jq -r '.archives[]' "$OUT/archives.json"); do
  [[ "${url: -7}" < "2024/12" ]] && continue
  curl -sS -f --compressed --retry 3 -A "$UA" "$url" | jq -r '.games[] | [.uuid, .url] | @tsv' >> "$OUT/links.tsv"
  sleep 1
done
