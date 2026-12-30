#!/usr/bin/env python3
"""Transcribe a 16 kHz mono WAV to a timestamped text file.

    transcribe.py <wav> <out.txt> [model]

Decoding is done by ffmpeg beforehand — passing a numpy array keeps faster-whisper
off PyAV, whose API drifts between releases.
"""
import sys
import wave

import numpy as np
from faster_whisper import WhisperModel

src, out = sys.argv[1], sys.argv[2]
model_name = sys.argv[3] if len(sys.argv) > 3 else "small"
offset = float(sys.argv[4]) if len(sys.argv) > 4 else 0.0

with wave.open(src, "rb") as w:
    if w.getframerate() != 16000 or w.getnchannels() != 1:
        raise SystemExit(f"need 16 kHz mono wav, got {w.getframerate()} Hz / {w.getnchannels()} ch")
    raw = w.readframes(w.getnframes())
    audio = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768.0

model = WhisperModel(model_name, device="cpu", compute_type="int8")
segments, info = model.transcribe(
    audio,
    language="ar",
    beam_size=5,
    vad_filter=True,
    vad_parameters={"min_silence_duration_ms": 400},
)

print(f"duration={info.duration:.1f}s")

lines = []
for s in segments:
    line = f"[{s.start + offset:7.2f} -> {s.end + offset:7.2f}] {s.text.strip()}"
    print(line)
    lines.append(line)

with open(out, "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
print(f"wrote {len(lines)} segments to {out}")
