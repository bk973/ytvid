#!/usr/bin/env bash
# Links bin/ytvid into ~/.local/bin so it can be run from anywhere.
# Because it is a link, running "git pull" later updates the command too.
set -e

SRC="$(cd "$(dirname "$0")" && pwd)/bin/ytvid"
DEST="$HOME/.local/bin"

mkdir -p "$DEST"
chmod +x "$SRC"
ln -sf "$SRC" "$DEST/ytvid"
echo "Installed: $DEST/ytvid"

# PATH check
case ":$PATH:" in
  *":$DEST:"*) ;;
  *)
    echo
    echo "$DEST is not on your PATH. Add it with:"
    echo "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.zshrc && source ~/.zshrc"
    ;;
esac

# Dependency check
echo
command -v yt-dlp >/dev/null 2>&1 && echo "ok       yt-dlp" || echo "missing  yt-dlp   -> brew install yt-dlp"
command -v deno   >/dev/null 2>&1 && echo "ok       deno"   || echo "missing  deno      -> brew install deno   (or: pip3 install deno)"
if command -v ffmpeg >/dev/null 2>&1 || python3 -c 'import imageio_ffmpeg' >/dev/null 2>&1; then
  echo "ok       ffmpeg"
else
  echo "missing  ffmpeg    -> brew install ffmpeg   (or: pip3 install imageio-ffmpeg)"
fi
