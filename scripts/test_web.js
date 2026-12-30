const fs = require("fs");
const createTuner = require("../docs/tuner.js");
const names = ["C", "G", "D", "A"];

async function main(){
    const tuner = await createTuner();
    tuner._tuner_reset();
    for (const clip of process.argv.slice(2)){
        const lines = fs.readFileSync(`sim/${clip}.mem`, "utf8").trim().split(/\s+/);
        
        for (let n=0; n<1800; n++){
            let value = parseInt(lines[n], 16);
            if (value >= 32768) value -= 65536;
            tuner._tuner_push(value);
        }

        const ok = tuner._tuner_run();
        console.log(`${clip}: finished ${ok}, note ${names[tuner._tuner_note()]}, total ${tuner._tuner_total()}, flat ${tuner._tuner_flat()}, sharp ${tuner._tuner_sharp()}`);
    }
}

main();