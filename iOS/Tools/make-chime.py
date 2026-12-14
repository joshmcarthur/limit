#!/usr/bin/env python3
"""Synthesise the limit-drop chime: two soft, falling notes (A5 then E5), about 0.5 s.

    python3 Tools/make-chime.py out.wav
    afconvert -f caff -d LEI16 out.wav App/Resources/Chime.caf

Android uses the .wav as it is: android/app/src/main/res/raw/limit_chime.wav.

Written from scratch, so there is no sound licence to track.
"""
import math
import struct
import sys
import wave

RATE = 44100
NOTES = [(880.0, 0.00), (659.25, 0.20)]  # (Hz, start s)
LENGTH = 0.55
PEAK = 0.35  # quiet: this plays over the car's audio


def sample(t: float) -> float:
    total = 0.0
    for hz, start in NOTES:
        if t < start:
            continue
        age = t - start
        attack = min(age / 0.012, 1.0)
        total += attack * math.exp(-age * 9.0) * (math.sin(2 * math.pi * hz * age) + 0.2 * math.sin(4 * math.pi * hz * age))
    return total


def main(path: str) -> None:
    n = int(RATE * LENGTH)
    raw = [sample(i / RATE) for i in range(n)]
    scale = PEAK / max(abs(x) for x in raw)
    fade = int(RATE * 0.03)
    with wave.open(path, "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        for i, x in enumerate(raw):
            gain = min(1.0, (n - i) / fade)
            out.writeframes(struct.pack("<h", int(x * scale * gain * 32767)))


if __name__ == "__main__":
    main(sys.argv[1])
