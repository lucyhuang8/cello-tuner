import array
import sys
import wave

RATE = 48000
seconds = float(sys.argv[2]) if len(sys.argv) > 2 else 3
# START = 3 * 48000
START = int(seconds * RATE)
LENGTH = RATE

name = sys.argv[1]

with wave.open(f"recordings/{name}.wav") as clip:
    data = clip.readframes(clip.getnframes())
    samples = array.array("h", data)
    middle = samples[START : START + LENGTH]

    with open(f"sim/{name}.mem", "w") as out:
        for s in middle:
            out.write(f"{s & 0xFFFF:04x}\n")

    print(f"{name}: wrote {len(middle)} samples, loudest {max(abs(s) for s in middle)}")