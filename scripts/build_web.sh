#!/bin/bash
set -e
cd "$(dirname "$0")/.."

#step 1: verilog -> C++
verilator --cc -O3 -Wno-fatal --Mdir obj_dir --top-module tuner_top rtl/tuner_top.v rtl/autocorrelation.v rtl/slide_score.v rtl/note_detector.v

#step 2: C++ -> WebAssembly
VROOT="$(verilator --getenv VERILATOR_ROOT)"
em++ -O3 -std=c++20 \
    -I obj_dir -I "$VROOT/include" -I "$VROOT/include/vltstd" \
    wasm/wrapper.cpp obj_dir/*.cpp \
    "$VROOT/include/verilated.cpp" "$VROOT/include/verilated_threads.cpp" \
    -sMODULARIZE -sEXPORT_NAME=createTuner -sALLOW_MEMORY_GROWTH \
    -o docs/tuner.js

echo "Done! Made docs/tuner.js and docs/tuner.wasm"