#!/usr/bin/env python3
"""Transcribe an audio slice to a timestamped text file.

    transcribe.py <audio> <out.txt> [model]

Model defaults to `small`; clear studio speech in Arabic transcribes well enough
to pick quotes, and it runs in a couple of minutes on a CI runner.
"""
import sys
from faster_whisper import WhisperModel

src, out = sys.argv[1], sys.argv[2]
model_name = sys.argv[3] if len(sys.argv) > 3 else "small"

model = WhisperModel(model_name, device="cpu", compute_type="int8")
segments, info = model.transcribe(
    src,
    language="ar",
    beam_size=5,
    vad_filter=True,
    vad_parameters={"min_silence_duration_ms": 400},
)

print(f"duration={info.duration:.1f}s language={info.language_probability:.2f}")

lines = []
for s in segments:
    line = f"[{s.start:7.2f} -> {s.end:7.2f}] {s.text.strip()}"
    print(line)
    lines.append(line)

with open(out, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
print(f"wrote {len(lines)} segments to {out}")
