#!/usr/bin/env python3
"""Generates the original exercise cue sounds (simple sine tones).
Run from the project root:  python3 tool/generate_sounds.py
All sounds are original, generated here, and free of licensing issues."""
import math
import struct
import wave

RATE = 44100
AMP = 0.35  # moderate volume, never startling


def tone(freq, ms, decay=False):
    n = int(RATE * ms / 1000)
    fade = int(RATE * 0.008)  # 8 ms fade in/out avoids clicks
    out = []
    for i in range(n):
        env = 1.0
        if i < fade:
            env = i / fade
        elif i > n - fade:
            env = max(0.0, (n - i) / fade)
        if decay:
            env *= math.exp(-3.0 * i / n)
        out.append(AMP * env * math.sin(2 * math.pi * freq * i / RATE))
    return out


def silence(ms):
    return [0.0] * int(RATE * ms / 1000)


def write(name, samples):
    with wave.open(f"assets/sounds/{name}.wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples))


# Get ready: one soft preparation tone
write("prepare", tone(440, 300))
# Squeeze start: "tut tut tut" - three short beeps
write("squeeze", tone(880, 70) + silence(70) + tone(880, 70) + silence(70) + tone(880, 70))
# Relax start: one lower, softer tone that fades away
write("relax", tone(523, 350, decay=True))
# Final squeeze: three rising beeps (clearly different from normal squeeze)
write("final", tone(880, 70) + silence(70) + tone(1047, 70) + silence(70) + tone(1319, 120))
# Session complete: short success melody C-E-G-C
write(
    "success",
    tone(523, 140) + tone(659, 140) + tone(784, 140) + tone(1047, 380, decay=True),
)
print("sounds written")
