///server////////////////
(
s.options.memSize=8192*16;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////interface////////////////
s.options.numOutputBusChannels=2;
//s.options.numInputBusChannels=2;
s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recording settings////////////////
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="intemper6"
);


(
s.waitForBoot{
(
Buffer.freeAll;
~c1=Buffer.readChannel(s,"C:/Users/ptat9/Documents/SuperCollider/Recordings/SC_261103_200901.wav",channels:0);
~c2=Buffer.readChannel(s,"C:/Users/ptat9/Documents/SuperCollider/Recordings/SC_261103_200901.wav",channels:1);
~c3=Buffer.readChannel(s,"C:/Users/ptat9/Documents/SuperCollider/Recordings/SC_261103_200901.wav",channels:0);
~c4=Buffer.readChannel(s,"C:/Users/ptat9/Documents/SuperCollider/Recordings/SC_261103_200901.wav",channels:1);
//~c3=Buffer.read(s,"C:/Users/ptat9/Documents/process.mp3");
);
})

(
Tdef(\s, {

~frames=(1024);
//((44100/1024)*462)
({
 ~n = 10;
~idx = Array.fill(~n, { |i|
((i / (~n - 1)).linexp(0, 1, 1, 462) - 1).round.asInteger
});
~idx.postln;
}.defer);
//////must be four definitions
(
SynthDef(\sampl, {
arg  theta=0, rate=1, pos=0, trig=1, gain=1, rate1=1, pos1=0, trig1=1, gain1=1, rate2=1, pos2=0, trig2=1, gain2=1, rate3=1, pos3=0, trig3=1, gain3=1;
var buffer, sample, render, spec, count=(~n-1), re=0, rep, x, y, z, m=1, n=1;
var buffer1, sample1, render1, sig, sig1;
var buffer2, buffer3, sample2, sample3, render2, render3, spec1, spec2,spec3;
var az, el, ambi, sig2, sig3;

/////for file buffer
buffer = (gain * PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1));
//buffer1 = (gain1 * PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate1), trigger: Impulse.kr(trig1), startPos: pos1, loop:1));
//buffer2 = (gain2 * PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate2), trigger: Impulse.kr(trig2), startPos: pos2, loop:1));
//buffer3 = (gain3 * PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate3), trigger: Impulse.kr(trig3), startPos: pos3, loop:1));

sample = LocalBuf(~frames);
//ambi = exp(Complex(0,1)*theta);
//az = (ambi.real*pi);
//el = (ambi.imag*0.5pi);

count.do{
rep=re+1;
render = FFT(sample, in:buffer);
//render1 = FFT(sample, in:buffer1);
//render2 = FFT(sample, in:buffer2);
//render3 = FFT(sample, in:buffer3);

spec = render.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);
//spec1 = render1.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);
//spec2 = render2.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);
//spec3 = render3.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);

//x = (cos(m * az) * cos(n * el));
//y = (sin(m * az) * cos(n*el));
//z = (sin(n * el));

sig = IFFT.ar(spec);
//sig1 = IFFT.ar(spec1);
//sig2 = IFFT.ar(spec2);
//sig3 = IFFT.ar(spec3);

Out.ar(0,Pan2.ar(sig,0));
//Out.ar(0,Pan2.ar(sig1,1));
//Out.ar(0,Pan2.ar(sig2, 0));
//Out.ar(0,Pan2.ar(sig3,1));

re = re + 1;
};

}).add
);2.wait;
~sampl=Synth.new(\sampl).register;

(MIDIClient.init;  MIDIIn.connect;

(MIDIdef.cc(\knob_theta, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, pi.neg, pi);
value.postln;
~sampl.set(\theta, value)}, 0));

(MIDIdef.cc(\knob0rate, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.125, 4);
value.postln;
~sampl.set(\rate, value)}, 1));

(MIDIdef.cc(\knob1position, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, ~c1.numFrames);
value.postln;
~sampl.set(\pos, value)}, 2));

(MIDIdef.cc(\knob2triger, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*7).neg, (16256*4));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\trig, state)}, 3));

(MIDIdef.cc(\knob3gain, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*6).neg, (16256*2));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\gain, state)}, 4));

(MIDIdef.cc(\knob0000rate, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.125, 4);
value.postln;
~sampl.set(\rate1, value)}, 5));

(MIDIdef.cc(\knob1111position, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, ~c1.numFrames);
value.postln;
~sampl.set(\pos1, value)}, 6));

(MIDIdef.cc(\knob2222triger, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*7).neg, (16256*4));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\trig1, state)}, 7));

(MIDIdef.cc(\knob3333gain, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*6).neg, (16256*2));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\gain1, state)}, 8));

(MIDIdef.cc(\knob000rate, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.125, 4);
value.postln;
~sampl.set(\rate2, value)}, 9));

(MIDIdef.cc(\knob111position, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, ~c1.numFrames);
value.postln;
~sampl.set(\pos2, value)}, 10));

(MIDIdef.cc(\knob222triger, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*7).neg, (16256*4));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\trig2, state)}, 11));

(MIDIdef.cc(\knob333gain, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*6).neg, (16256*2));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\gain2, state)}, 12));

(MIDIdef.cc(\knob00rate, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0.125, 4);
value.postln;
~sampl.set(\rate3, value)}, 13));

(MIDIdef.cc(\knob11position, {|val, num, chan|
var value;
value = val.linlin(0, 127, 0, ~c1.numFrames);
value.postln;
~sampl.set(\pos3, value)}, 14));

(MIDIdef.cc(\knob22triger, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*7).neg, (16256*4));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\trig3, state)}, 15));

(MIDIdef.cc(\knob33gain, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, (16256*6).neg, (16256*2));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\gain3, state)}, 16));
)
});
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////init////////////////////
Tdef(\s).play;
)

//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);


