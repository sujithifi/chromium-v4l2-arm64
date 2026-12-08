#!/usr/bin/env python3
"""Source tweaks applied to a Chromium checkout (argv[1] = path to src/).

On mainline (non-ChromeOS) Linux, Chromium probes V4L2 decoders as
/dev/videoN and stateless request devices as /dev/mediaN, but the GPU and
hardware-video-decoding sandboxes only whitelist the ChromeOS udev names
(/dev/video-dec*, /dev/media-dec*). Allow /dev/video0-15 and /dev/media0-15
on non-ChromeOS builds so the sandboxed GPU process can open the decoder.
"""
import pathlib, sys

src = pathlib.Path(sys.argv[1])
ANCHOR = '  static const char kDevImageProc0Path[] = "/dev/image-proc0";\n'

def block(acc):
    return (
        "#if !BUILDFLAG(IS_CHROMEOS)\n"
        "  // chromium-v4l2-arm64: mainline Linux probes /dev/videoN and /dev/mediaN.\n"
        "  for (int i = 0; i < 16; i++) {\n"
        f"    permissions{acc}push_back(BrokerFilePermission::ReadWrite(\n"
        '        base::StringPrintf("/dev/video%d", i)));\n'
        f"    permissions{acc}push_back(BrokerFilePermission::ReadWrite(\n"
        '        base::StringPrintf("/dev/media%d", i)));\n'
        "  }\n"
        "#endif\n"
    )

for rel, acc in [
    ("content/common/gpu_pre_sandbox_hook_linux.cc", "->"),
    ("media/gpu/sandbox/hardware_video_decoding_sandbox_hook_linux.cc", "."),
]:
    p = src / rel
    text = p.read_text()
    if "chromium-v4l2-arm64" in text:
        print(f"already patched: {rel}")
        continue
    if text.count(ANCHOR) != 1:
        sys.exit(f"anchor not found exactly once in {rel}")
    if "base/strings/stringprintf.h" not in text:
        text = text.replace('#include "build/build_config.h"\n',
                            '#include "base/strings/stringprintf.h"\n#include "build/build_config.h"\n', 1)
    p.write_text(text.replace(ANCHOR, block(acc) + ANCHOR))
    print(f"patched: {rel}")
