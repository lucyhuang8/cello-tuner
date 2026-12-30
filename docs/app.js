const STRINGS = [
    {name: "C", hz: 65.41, cycles: 1},
    {name: "G", hz: 98.00, cycles: 1},
    {name: "D", hz: 146.83, cycles: 1},
    {name: "A", hz: 220.00, cycles: 1}
];

const button = document.getElementById("start");;
const note = document.getElementById("note");
const message = document.getElementById("message");

const canvas = document.getElementById("waves");
const pen = canvas.getContext("2d");

function drawWave(stretch, color, thickness){
    pen.beginPath();
    for (let x=0; x<=640; x++){
        const cycles = (x-320)/(160*stretch);
        const y = 100-60*Math.sin(2*Math.PI*cycles);
        pen.lineTo(x,y);
    }
    pen.strokeStyle = color;
    pen.lineWidth = thickness;
    pen.stroke();
}

function draw(cents){
    const limited = Math.max(-60, Math.min(60, cents));
    const stretch = 1 - limited * 0.01;
    pen.clearRect(0,0,640,200);
    drawWave(1, "lightgray", 10);
    drawWave(stretch, cents===0 ? "green" : "red", 3);
}

const sound = new Float32Array(2048);
let tuner;
let listener;

async function start(){
    button.disabled = true;
    const audio = new AudioContext({sampleRate: 48000});
    const mic = await navigator.mediaDevices.getUserMedia({audio: {echoCancellation: false, noiseSuppression: false, autoGainControl: false},});
    listener = audio.createAnalyser();
    listener.fftSize = 2048;
    audio.createMediaStreamSource(mic).connect(listener);
        await audio.resume();
        tuner = await createTuner();
        tuner._tuner_reset();
        setInterval(listen,100);
}

function listen(){
    listener.getFloatTimeDomainData(sound);
    const loudest = Math.max(...sound.map(Math.abs));
    if(loudest < 0.01){
        message.textContent = "Play an open string.";
        return;
    }
    for (let n = 0; n < 1800; n++){
        tuner._tuner_push(Math.round(sound[n]*32767));
    } tuner._tuner_run();

    const string = STRINGS[tuner._tuner_note()];
    const total = tuner._tuner_total();
    const perfect = 48000 / string.hz * string.cycles;
    const cents = Math.round(1200*Math.log2(perfect/total));

    note.textContent = string.name;
    if (tuner._tuner_flat()){
        message.textContent = `Flat by ${-cents} cents`;
        draw(cents);
    } else if (tuner._tuner_sharp()){
        message.textContent = `Sharp by ${cents} cents`;
        draw(cents);
    } else {
        message.textContent = `In tune!`;
        draw(0);
    }
}

button.onclick = start;