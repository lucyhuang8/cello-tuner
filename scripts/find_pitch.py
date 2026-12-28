import sys

RATE = 48000
WINDOW = 1000

name = sys.argv[1]

audio = []
for line in open(f"sim/{name}.mem"):
    value = int(line, 16)
    if value >= 32768:
        value -= 65536
    audio.append(value)

def score(slide):
    total = 0
    for i in range(WINDOW):
        total += abs(audio[i] - audio[i+slide])
    return total

best_slide = 150
for slide in range(150, 801):
    if score(slide) < score(best_slide): best_slide = slide

for slide in (100, 150, 218, 300, 436, 654):
    print(f"slide {slide}: score {score(slide)}")

print (f"best slide = {best_slide}, pitch = {RATE / best_slide:.1f} Hz")

import matplotlib.pyplot as plt
slides = list(range(50, 801))
scores = [score(s) for s in slides]

fig, (top, bottom) = plt.subplots(2,1,figsize=(10,7))
top.plot(audio[0:700], label = name)
top.plot(audio[best_slide:best_slide+700], "--", label=f"copy, slid by {best_slide}")
top.set_xlabel("sample")
top.legend()

bottom.plot(slides,scores)
bottom.axvline(best_slide, color="red", linestyle=":")
bottom.set_xlabel("slide")
bottom.set_ylabel("score (lower=better match)")

plt.tight_layout()
plt.show()