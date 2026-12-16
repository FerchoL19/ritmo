# Genera los sonidos propios de Ritmo en Resources/Sounds (WAV mono 44,1 kHz).
# Uso: python3 scripts/make-sounds.py  (desde la carpeta del proyecto)
import math
import os
import struct
import wave

RATE = 44100
PEAK = 0.7
OUT = "Resources/Sounds"

BELL_PARTIALS = [(1.0, 1.0), (2.0, 0.45), (2.76, 0.22), (5.4, 0.08)]


def bell(freq, start, decay, length):
    samples = [0.0] * int(length * RATE)
    first = int(start * RATE)
    for i in range(first, len(samples)):
        t = (i - first) / RATE
        attack = min(1.0, t / 0.004)
        envelope = attack * math.exp(-t / decay)
        samples[i] = envelope * sum(gain * math.sin(2 * math.pi * freq * ratio * t) for ratio, gain in BELL_PARTIALS)
    return samples


def beep(freq, start, duration, length):
    samples = [0.0] * int(length * RATE)
    first = int(start * RATE)
    count = int(duration * RATE)
    for n in range(count):
        t = n / RATE
        fade = min(1.0, t / 0.005, (duration - t) / 0.005)
        samples[first + n] = fade * (math.sin(2 * math.pi * freq * t) + 0.25 * math.sin(2 * math.pi * freq * 3 * t))
    return samples


def mix(*tracks):
    length = max(len(track) for track in tracks)
    return [sum(track[i] for track in tracks if i < len(track)) for i in range(length)]


def save(name, samples):
    peak = max(abs(s) for s in samples) or 1.0
    frames = b"".join(struct.pack("<h", int(s / peak * PEAK * 32767)) for s in samples)
    with wave.open(os.path.join(OUT, f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(frames)
    print(f"{name}.wav  {len(samples) / RATE:.2f} s")


os.makedirs(OUT, exist_ok=True)

save("Ritmo-Campanas", mix(
    bell(1046.5, 0.00, 0.55, 1.7),
    bell(1318.5, 0.16, 0.55, 1.7),
    bell(1568.0, 0.32, 0.75, 1.7),
))

save("Ritmo-DingDong", mix(
    bell(659.3, 0.00, 0.7, 1.9),
    bell(523.3, 0.45, 0.9, 1.9),
))

save("Ritmo-Alarma", mix(*[
    beep(1000, group * 0.75 + n * 0.15, 0.08, 1.5)
    for group in range(2)
    for n in range(4)
]))
