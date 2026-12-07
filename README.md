# ytvid

Download YouTube videos as MP4 on macOS.

`ytvid` is a small shell script built on top of [yt-dlp](https://github.com/yt-dlp/yt-dlp). Given a YouTube link, it downloads the video and audio, merges them into one MP4, and saves the result in `~/Downloads` unless another folder is chosen. Progress is shown step by step, with spinners during the waiting phases.

Only download videos that you have the right to save, such as your own uploads, Creative Commons content, or material where the creator allows offline use.

## 1. Requirements

Three tools are needed. Each one is installed once.

| Tool | Purpose | Install |
|---|---|---|
| yt-dlp | Downloads from YouTube | `brew install yt-dlp` |
| ffmpeg | Merges video and audio | `brew install ffmpeg` |
| deno | JavaScript runtime that yt-dlp needs for YouTube | `brew install deno` |

If Homebrew fails while building ffmpeg or deno (for example with an SSL error), use pip instead:

```bash
pip3 install imageio-ffmpeg
pip3 install deno
```

The script finds the pip copy of ffmpeg on its own.

Check that everything works:

```bash
yt-dlp --version
deno --version
python3 -c "import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())"
```

The last command is only needed when ffmpeg was installed through pip. When ffmpeg came from Homebrew, `ffmpeg -version` is the right check.

## 2. Install the script

Clone the repository and run the installer:

```bash
git clone https://github.com/bk973/ytvid.git
cd ytvid
./install.sh
```

The installer links `bin/ytvid` into `~/.local/bin`, then reports whether `~/.local/bin` is on your PATH and whether yt-dlp, deno and ffmpeg are present. When the PATH message appears, run the command it prints, then open a new Terminal window.

Run `ytvid --help` to confirm that the installation worked.

To update later, run `git pull` inside the cloned folder. The command is a link to the repository file, so no reinstall is needed.

## 3. Usage

Always put the link in single quotes. Without quotes, zsh treats the `?` in the address as a wildcard and reports `no matches found`.

```bash
ytvid 'https://www.youtube.com/watch?v=VIDEO_ID'
```

Short links work as well:

```bash
ytvid 'https://youtu.be/VIDEO_ID'
```

### Options

| Option | Meaning | Default |
|---|---|---|
| `-o`, `--output DIR` | Folder where the video is saved | `~/Downloads` |
| `-r`, `--res HEIGHT` | Maximum video height in pixels | `720` |
| `-h`, `--help` | Show the help text | |

```bash
ytvid -r 1080 'https://youtu.be/VIDEO_ID'
ytvid -o ~/Movies/Learning 'https://youtu.be/VIDEO_ID'
ytvid -o ~/Desktop -r 480 'https://youtu.be/VIDEO_ID'
```

The output folder is created when it does not exist.

### Choosing a permanent download folder

To avoid typing `-o` every time, set the `YTVID_DIR` variable once in `~/.zshrc`:

```bash
echo 'export YTVID_DIR="$HOME/Movies/Learning"' >> ~/.zshrc
source ~/.zshrc
```

The folder is chosen in this order: the `-o` option, then `YTVID_DIR`, then `~/Downloads`.

### Behaviour worth knowing

- The finished file is named after the video title.
- When a file with the same name already exists in the folder, the script reports it and stops.
- A pasted link that contains backslashes (added by the terminal) is cleaned automatically.
- A failed download can be resumed by running the same command again with the same output folder. Finished parts are kept and only the missing part is downloaded.
- While a download runs, the parts live in a hidden folder named `.work-VIDEOID` inside the output folder. The script deletes it after a successful merge. Press `Cmd + Shift + .` in Finder to see hidden folders.

## 4. How it works

1. **Reads the video details** (title and ID) so the file can be named and resumed.
2. **Downloads the video** stream, preferring H.264 up to the chosen height, because QuickTime and iOS play it natively.
3. **Downloads the audio** stream using the best audio-only format that the video offers. Earlier versions asked for fixed format numbers, which some videos do not provide.
4. **Merges both** into one MP4 with ffmpeg. AAC audio is copied unchanged. Opus audio is converted to AAC at 160 kbps, since MP4 files play Opus poorly.

Each download is tried up to three times, with a short countdown between attempts, to cope with temporary HTTP 503 errors.

## 5. Troubleshooting

| Problem | Fix |
|---|---|
| `zsh: no matches found` | Put the URL in single quotes. |
| `command not found: ytvid` | Check the PATH steps in section 2, then open a new Terminal window. Also confirm that `chmod +x` was run. |
| `CERTIFICATE_VERIFY_FAILED` | Run `pip3 install --upgrade certifi yt-dlp`, or switch to the Homebrew version of yt-dlp. A VPN or antivirus with web scanning can cause the same error, so pause it and retry. |
| Repeated `HTTP Error 503` | Install deno (section 1) and update yt-dlp. When errors persist, wait 20 to 30 minutes or use another network, then run the same command again to resume. |
| `Requested format is not available` | Update yt-dlp with `brew upgrade yt-dlp` (or `yt-dlp -U`). The script prints the audio formats it could see, which helps with diagnosis. |
| Warning about a missing JavaScript runtime | Install deno and open a new Terminal window. |
| Video plays but has no sound | Run the script again with a fresh download. Files created by hand with `-f 136+139` or video-only `.f136.mp4` files have no usable audio. |
| Audio sounds thin | The low-bitrate stream (format 139) was used in an earlier manual download. The script prefers the best stream available. |
| QuickTime will not open the file | No H.264 stream existed at that height, so another codec was used. Open the file in VLC, or try a different height. |
| ffmpeg not found | Run `brew install ffmpeg`, or `pip3 install imageio-ffmpeg` when Homebrew fails. |

YouTube changes its systems often. When downloads that used to work start failing, updating yt-dlp is the first step.

## 6. Uninstall

```bash
rm ~/.local/bin/ytvid
```

The cloned folder can then be deleted as well.

Downloaded videos are not touched.

## License

MIT. See `LICENSE`.
