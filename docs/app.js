const STRINGS = [
    {name: "C", hz: 65.41, cycles: 1},
    {name: "G", hz: 98.00, cycles: 1},
    {name: "D", hz: 146.83, cycles: 2},
    {name: "A", hz: 220.00, cycles: 3}
];

const button = document.getElementById("start");;
const note = document.getElementById("note");
const message = document.getElementById("message");

const canvas = document.getElementById("waves");
const pen = canvas.getContext("2d");
pen.scale(2,2);

const shape = new Float32Array(100);
const goal = new Float32Array(100);
let goalStretch = 1;
let nowStretch = 1;
let waveColor = "#FF3131";

function saveShape(period, loudest){
    let start = 50;
    for (let n=50; n<period+50; n++){
        if (Math.abs(sound[n]) >  Math.abs(sound[start])) start = n;
    }
    const reach = Math.round(period/25);
    for (let i=0; i<100; i++){
        const middle = Math.round(start+i/100*period);
        let sum = 0;
        for (let n=middle-reach; n<=middle+reach; n++){
            sum+=sound[n];
        }
        goal[i] = sum / (2*reach+1) / loudest;
    }
    const gap = goal[99] - goal[0];
    for (let i=0; i<100; i++){
        goal[i] -= gap * i / 99;
    }
}

function drawWave(stretch, color, thickness){
    pen.beginPath();
    for (let x=0; x<=1000; x++){
        const cycles = (x-500)/(250*stretch);
        const spot = (cycles - Math.floor(cycles)) * 100;
        const left = Math.floor(spot) % 100;
        const mix = spot - Math.floor(spot);
        const height = shape[left] * (1-mix) + shape[(left+1)%100] * mix;
        pen.lineTo(x, 140-120*height);
        // const y = 100-60*Math.sin(2*Math.PI*cycles);
        // const place = cycles - Math.floor(cycles);
        // const y = 100 - 80 * shape[Math.floor(place * 160)];
        // pen.lineTo(x,y);
    }
    pen.strokeStyle = color;
    pen.lineWidth = thickness;
    pen.lineJoin = "round";
    pen.stroke();
}

function draw(cents){
    const limited = Math.max(-60, Math.min(60, cents));
    goalStretch = 1 - limited * 0.01;
    waveColor = cents === 0 ? "#39FF14" : "#FF3131";
    message.style.color = waveColor;
    // pen.clearRect(0,0,1000,280);

    // const color = cents === 0 ? "#39FF14" : "#FF3131";
    // drawWave(1, "white", 6);
    // drawWave(stretch, color, 3);
    // message.style.color = color

    // drawWave(1, "white", 10);
    // drawWave(stretch, cents===0 ? "#39FF14" : "#FF3131", 3);
}

function animate(){
    for (let i=0; i<100; i++){
        shape[i] += (goal[i] - shape[i]) * 0.05;
    }
    nowStretch += (goalStretch - nowStretch) * 0.05;

    pen.clearRect(0,0,1000,280);
    drawWave(1, "white", 6);
    drawWave(nowStretch, waveColor, 3);
    requestAnimationFrame(animate);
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
        animate();
}

function listen(){
    listener.getFloatTimeDomainData(sound);
    const loudest = Math.max(...sound.map(Math.abs));
    if(loudest < 0.01){
        message.style.color = "";
        message.textContent = "Play an open string.";
        return;
    }
    for (let n = 0; n < 1800; n++){
        tuner._tuner_push(Math.round(sound[n]*32767));
    } tuner._tuner_run();

    const string = STRINGS[tuner._tuner_note()];
    const total = tuner._tuner_total();
    saveShape(total / string.cycles, loudest);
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