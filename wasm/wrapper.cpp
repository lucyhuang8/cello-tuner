#include "Vtuner_top.h"
#include "verilated.h"
#include <emscripten.h>
#include <pthread.h>
#include <sched.h>

static Vtuner_top tuner; // my tuner

double sc_time_stamp() { return 0;} 

static void tick(){
    tuner.clk = 0;
    tuner.eval();
    tuner.clk = 1;
    tuner.eval();
}

extern "C" {
    int pthread_getaffinity_np(pthread_t thread, size_t, cpu_set_t*){
        return 1;
    }
    int pthread_setaffinity_np(pthread_t thread, size_t, const cpu_set_t*){
        return 1;
    }
    int sched_getcpu() {return 0;}

    EMSCRIPTEN_KEEPALIVE void tuner_reset(){
        tuner.sample_valid = 0;
        tuner.rst = 1;
        tick();
        tick();
        tuner.rst = 0;
    } 
    EMSCRIPTEN_KEEPALIVE void tuner_push(int value){
        tuner.sample = value;
        tuner.sample_valid = 1;
        tick();
        tuner.sample_valid = 0;
    }
    EMSCRIPTEN_KEEPALIVE int tuner_run(){
        for (int n=0; n<1000000; n++){
            if (tuner.done){
                tick();
                return 1;
            }
            tick();
        }
        return 0;
    }
    
    EMSCRIPTEN_KEEPALIVE int tuner_note() { return tuner.note; }
    EMSCRIPTEN_KEEPALIVE int tuner_total() { return tuner.total; }
    EMSCRIPTEN_KEEPALIVE int tuner_flat() { return tuner.flat; }
    EMSCRIPTEN_KEEPALIVE int tuner_sharp() { return tuner.sharp; }
}