# chromium-v4l2-arm64

Chromium for **linux/arm64** built with Chromium's own **V4L2 hardware video
decoder** (`use_v4l2_codec=true`), the same decoder path ChromeOS uses on ARM
Chromebooks. Target: MediaTek MT8183 (Lenovo Chromebook "fennel") running
Ubuntu + KDE Wayland with the mainline `mtk-vcodec-dec` stateless driver and Panfrost.

* Cross-compiled on GitHub-hosted x86-64 runners. A build takes ~10-15 h, so the
  workflow runs in chained stages (< 6 h each) that pass the build tree on as
  an artifact. The stage that finishes publishes a GitHub release.
* Runs weekly and rebuilds when a new Linux stable version is out, or start it
  by hand: `gh workflow run build [-f version=X.Y.Z.W] [-f force=true]`.
* `patches/apply.py`: on non-ChromeOS Linux, Chromium looks for decoders at
  `/dev/videoN` and `/dev/mediaN`, but its GPU sandbox only allows the ChromeOS
  names (`/dev/video-dec*`). The patch also allows `/dev/video0-15` and `/dev/media0-15`.
* Widevine *support* is compiled in. The proprietary CDM is **not** included.
  Like the Brave setup on the laptop, `install.sh` links
  `/opt/chromium-v4l2/WidevineCdm -> /var/lib/widevine/WidevineCdm` (installed by the
  Asahi Linux widevine-installer), and the launcher writes a component hint file
  pointing there. `install-widevine.sh` runs the Asahi installer if needed.

## Install on the laptop

```sh
gh release download -R sujithifi/chromium-v4l2-arm64 --pattern '*.tar.xz'
tar xf chromium-v4l2-*-linux-arm64.tar.xz && cd chromium-v4l2-*-linux-arm64
sudo ./install.sh
sudo ./install-widevine.sh   # only if /var/lib/widevine doesn't exist yet
chromium-v4l2
```

Check `chrome://media-internals` while a video plays: `kVideoDecoderName`
should be `V4L2VideoDecoder`. The MT8183 hardware decodes **H.264 only**, so for
YouTube install an extension that forces H.264 (e.g. "enhanced-h264ify").
Extra flags can go in `~/.config/chromium-v4l2-flags.conf`, e.g.
`--enable-features=RenderableMM21` to try zero-copy display of the tiled frames.
DRM (Widevine L3) content: the CDM only decrypts, and the clear H.264 stream
goes to the normal decoder, so it should be hardware decoded too (check
media-internals). Hardware-*protected* playback (L1, ChromeOS-only) is not available.
