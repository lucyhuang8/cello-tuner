# cello-tuner
Not all cellists have perfect pitch, and even the ones who do might enjoy spicing up their tuning routine! This tuner is designed for cellists of all ages and levels. Instead of a needle as commonly seen in traditional tuners, it shows the correct note's wave in the background, with your own wave on top. Tune the string following the directions (loosen/tighten) until the two line up. Try it here: https://lucyhuang8.github.io/cello-tuner/

As a cellist myself, I wanted to build a tuner that makes tuning fun and visual. Continuously, as an electrical engineer, I work with waves all the time. Thus, I built this tuner to bring these two elements together: a digital logic design with Verilog that listens to a note and displays the correct corresponding wave.

# how it works
Each musical note is a wave that repeats. If you know how many audio samples go by before it repeats, you can determine the pitch:
    pitch = 48000 samples per second / samples per cycle
    ex. for A string: 48000 / 220 = 218 (approx)

-- First Try -- 
Initially I just looked at the zero crossing (when it changes from negative to positive since 0 is silence and a positive would indicate noise), however real cello sounds don't follow a smooth curve but rather bumps. Some of these bumps were large enough to dip below 0 and come back up and each time that happened, the counter believed a new cycle had started, resulting in 27, 84, 107 to repeatedly be detected. When we add these up, we see they add to 218. This indicates there are several "cycles" starting for it to be one real full cycle.

-- Second Try --
By sliding the wave, I found that for every four, the pattern would repeat, making it the true "one cycle" mark. This was calculated by sliding a copy of the sound along itself and calculating the sum of absolute differences.

On my recording of the open A string, the Python version found 219.2 Hz, about 6.5 cents below a perfect 220 Hz. Since it can only slide by whole samples, which are about 8 cents apart at this pitch, so making it more precise is one of my next steps.

-- Third Try --
Sliding by whole samples was too rough for strings A and D (not out of tune notes were being reported as out of tune). To fix this, I tried measuring several cycles at once and then dividing (2 cycles for D and 3 cycles for A). My "in tune" A had originally measured 6.5 cents flat but now only 4 cents flat which remains in the 5-cent limit bounds of in-tune vs. out-of-tune. 

# Verilog to browser
Verilator: Verilog --> C++
Emscripten: C++ --> WebAssembly (runs in browser)
No FPGA board needed.

# project layout
|folder|what it is|
|---|---|
|`docs/`|the web page (coming soon)|
|`recordings/`|16 clips of my cello: bowed in tune, 15 cents flat, 15 cents sharp, and plucked|
|`rtl/`|Verilog design|
|`scripts/`|Python tools for converting clips and plotting graphs|
|`sim/`|testbenches for design converts audio to numbers|
|`wasm/`|connects Verilog to web page (coming soon)

# run
Tools needed to run:
- Icarus Verilog
- Python 3

```
iverilog -g2012 -o sim/slide_score.vvp rtl/slide_score.v sim/slide_score_tb.v
vvp sim/slide_score.vvp
```

# project status
- [x] Period counter (12/27/26)
- [x] Cello recordings and test data (12/28/26)
- [x] Pitch finder in Python (12/28/26)
- [x] Slide scoring in Verilog to match Python (12/28/26)
- [x] Full pitch detector in Verilog (12/29/26)
- [x] Note name, flat or sharp readout (12/29/26)
- [x] Web page (12/30/26)
