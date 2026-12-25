#!/bin/bash
# Haalt alle chess.com-partijen van fkleinobbink sinds december 2024 op in een PGN.
U=fkleinobbink
UA="schaakanalyse (username: $U)"
OUT=fetch/out/chess
mkdir -p "$OUT"
curl -sS --compressed -A "$UA" -o "$OUT/stats.json" -w "stats %{http_code}\n" "https://api.chess.com/pub/player/$U/stats" > "$OUT/log.txt" 2>&1
curl -sS --compressed -A "$UA" -o "$OUT/archives.json" -w "archives %{http_code}\n" "https://api.chess.com/pub/player/$U/games/archives" >> "$OUT/log.txt" 2>&1
: > "$OUT/partijen.pgn"
for url in $(jq -r '.archives[]' "$OUT/archives.json"); do
  ym=${url: -7}
  [[ "$ym" < "2024/12" ]] && continue
  if curl -sS -f --compressed --retry 3 -A "$UA" -o /tmp/m.pgn -w "$ym %{http_code} %{size_download}\n" "$url/pgn" >> "$OUT/log.txt" 2>&1; then
    cat /tmp/m.pgn >> "$OUT/partijen.pgn"; printf '\n\n' >> "$OUT/partijen.pgn"
  fi
  sleep 1
done
echo "partijen: $(grep -c '^\[Event ' "$OUT/partijen.pgn")" >> "$OUT/log.txt"
