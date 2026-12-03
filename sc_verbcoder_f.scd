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
~c1=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:0);
~c2=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:1);
//~c3=Buffer.read(s,"C:/Users/ptat9/Documents/process.mp3");
);
})

(
Tdef(\s, {

~frames=(512);
//((44100/512)*232)
({
 ~n = 18;
~idx = Array.fill(~n, { |i|
((i / (~n - 1)).linexp(0, 1, 1, 232) - 1).round.asInteger
});
~idx.postln;
}.defer);

(
SynthDef(\sampl, {
arg rate=1, pos=0, trig=1, gain=1, theta=0, attack=0.01, decay=4;
var buffer, sample, render, spec, count=(~n-1), re=1.neg, rep, x, y, z, m=0, n=0;
var buffer1, sample1, render1, spec1, sig, sig1;
var env, gate, scale, az, el, ambi, freeze, freeze1, buffeR, buffeR1, runn, runn1;

/////for real time stream
//buffer = (gain * InFeedback.ar(2,1));
//buffer1 = (gain * InFeedback.ar(3,1));
//gate = Trig.kr(Impulse.kr(trig);
//scale = SinOsc.ar((~frames/2), az, 1).abs;
//env=EnvGen.ar(Env.perc(attack, decay), gate, scale, doneAction:2);
/////for file buffer
buffer = (gain * PlayBuf.ar(1,~c1.bufnum, (BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1));
buffer1 = (gain * PlayBuf.ar(1,~c2.bufnum, (BufRateScale.kr(~c2.bufnum) * rate), trigger: Impulse.kr(trig), startPos: pos, loop:1));
buffeR = Buffer.alloc(s, ~c1.duration.calcPVRecSize(~frames, 0.25));
buffeR1 = Buffer.alloc(s, ~c2.duration.calcPVRecSize(~frames, 0.25));

sample = LocalBuf(~frames);
ambi = exp(Complex(0,1)*theta);
az = 	Complex((ambi.real+ambi.imag),ambi.imag).theta;
el = (az/2).rand2;

count.do{
re = (re+1);
rep = (re+1);

render = FFT(sample, in:buffer);
render1 = FFT(sample, in:buffer1);

spec = render.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);
spec1 = render1.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[rep], zeroothers:1);

freeze = PV_RecordBuf(spec, buffeR, run: 1, hop: 0.25, wintype: 0);
freeze1 = PV_RecordBuf(spec1, buffeR1, run: 1, hop: 0.25, wintype: 0);

runn = PV_PlayBuf(sample, buffeR, (BufRateScale.kr(~c1.bufnum) * rate), loop: 1);
runn1 = PV_PlayBuf(sample, buffeR1, (BufRateScale.kr(~c1.bufnum) * rate), loop: 1);

set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
(Complex(sin(el*n),sin(el*n)).rho));

x = (cos(az) * cos(el) * set);
y = (sin(az) * cos(el) * set);
z = (sin(el) * set);

sig = FreeVerb.ar(IFFT.ar(runn),mix:z.clip2(1).abs, room:x.fold2(1).abs);
sig1 = FreeVerb.ar(IFFT.ar(runn1),mix:z.clip2(1).abs, room:y.fold2(1).abs);

Out.ar(0,Pan2.ar(LeakDC.ar(sig.softclip2(1)), x.wrap2(1)));
Out.ar(0,Pan2.ar(LeakDC.ar(sig.softclip2(1)), y.wrap2(1)));
};

}).add
);

6.wait;

~sampl=Synth.new(\sampl).register;

(MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);

(MIDIdef.cc(\knob_theta, {|val, num, chan|
var value, state;
value = val.linlin(0, 127, pi.neg, pi);
~sampl.set(\theta, value)}, 0));
);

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
value = val.linlin(0, 127, (16256*5).neg, (16256*2));
state = 2.pow(value/16256);
state.postln;
~sampl.set(\gain, state)}, 4));

});
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////init////////////////////
Tdef(\s).play;
)

//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);



//////recorder
(
{Out.ar(2,SoundIn.ar(0,mul:4))}.play;
s.record(bus:2, numChannels:1,duration:(60*8));
)
////playback
(
~c1=Buffer.readChannel(s,,channels:0);
~c2=Buffer.readChannel(s,,channels:1);
);
(
{Out.ar(0,PlayBuf.ar(1,~c1.bufnum,BufRateScale.kr(~c1.bufnum),loop:0))}.play;
{Out.ar(1,PlayBuf.ar(1,~c2.bufnum,BufRateScale.kr(~c2.bufnum),loop:0))}.play;
s.record(numChannels:2,duration:(60*8));
///




/*(////verb
/////////////////////////////////////////////////////////////////////render func
bound = ([1, 1, 1].normalizeSum.sqrt * 5.sqrt).[0];
m = 1; n = 1;
angmod=(0.5pi);
//////////////////////////////////////////////////////////////render iteration
////////////////////////////////////////////////////////spectral freeze
freeze1 = PV_RecordBuf(crenderL, f1, run: 1, hop: 0.25, wintype: 0);
freeze2 = PV_RecordBuf(crenderR, f2, run: 1, hop: 0.25, wintype: 0);
freeze1 = PV_PlayBuf(sampler, f1, LFSaw.ar(rate,add:0.5).round(1), loop: 0);
freeze2 = PV_PlayBuf(sampler, f2, LFSaw.ar(rate,add:0.5).round(1), loop: 0);
///////////////////////////////////////////////////////////////ambi space
th = (angmod + g).wrap2(pi);
ph = (angmod + si).wrap2(0.5pi);
difuse = exp(Complex(0, 1) * ph);
mx = difuse.real;
my = difuse.imag;
/////////////////////////////////////////////////
az = (mx  + th).wrap2(pi).clip2(space);
el = (my  + ph).wrap2(0.5pi).clip2((space / 2));
/////////////////////////////////////////////////
rx = ((m * cos(az)) * cos(m * az));
ry = ((m * sin(az)) * sin(m * az));
rz = ((n * sin(el)) * sin(n * el));
//////////////////////////////////////////////////
x = (cos(m * az) * cos(n * el));
y = (sin(m * az) * cos(n*el));
z = (sin(n * el));
/////////////////////////////////////////////////////return
r = re + 1;
///////////////////////////////////////////////////////value temperament
roomx = 2.pow((x * (cv_temp / radia)) / cv_temp);
roomy = 2.pow((y * (cv_temp / radia)) / cv_temp);
roomz = 2.pow((z * (cv_temp / radia)) / cv_temp);
verbx = 2.pow((rx * (cv_temp / radia)) / cv_temp);
verby = 2.pow((ry * (cv_temp / radia)) / cv_temp);
verbz = 2.pow((rz * (cv_temp / radia)) / cv_temp);
/////////////////////////////////////////////////////resynthesis
sig = (Mix.ar([IFFT.ar(freeze1), IFFT.ar(freeze2)]) );
sigx= FreeVerb.ar(sig.fold2(bound), mix:verbx.reciprocal.fold(0, 1), room:roomx.reciprocal.clip(0, 1), mul:x);
sigy = FreeVerb.ar(sig.fold2(bound), mix:verby.reciprocal.fold(0, 1), room:roomy.reciprocal.clip(0, 1), mul:y);
sigz = FreeVerb.ar(sig.fold2(bound), mix:verbz.reciprocal.fold(0, 1), room:roomz.reciprocal.clip(0, 1), mul:z);
/////////////////////////////////////////////////out m
//sigf = Mix.ar([sigx, sigy, sigz]).fold2(limit);
//Out.ar(0,LPF.ar(HPF.ar(LeakDC.ar(sigf),110),18000, mul: level));
///////////////////////////////////////////////////xy difuse to stereo
Out.ar(0,Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(sigx),110),18000), pos:mx, level:1 * level));
Out.ar(0,Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(sigy),110),18000), pos:my, level:1 * level));
Out.ar(0,Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(sigz),110),18000), pos:my, level:1 * level));
)*/



//////////////////////////freeze
/*(
(
~fftsize = 1024; ~hop = 0.25; ~win = 0;
~f = Buffer.alloc(s, ~b.duration.calcPVRecSize(~fftsize, ~hop));
//~b.numChannels;
//~f = { Buffer.alloc(s, ~b.duration.calcPVRecSize(~fftsize, ~hop)) } ! 2;
//~f.do(_.plot(minval: 0, maxval: 100));
)

( { var sig, chain, localbuf;
sig = PlayBuf.ar(1, ~b, BufRateScale.kr(~b), doneAction: 2);
localbuf = { LocalBuf.new(~fftsize) } ! 2;
chain = FFT(localbuf, sig, ~hop, ~win);
chain = PV_RecordBuf(chain,~f, run: 1, hop: 0.25, wintype: ~win); 0;
}.play; )


( x = { var sig, chain, localbuf;
localbuf = { LocalBuf.new(~fftsize) } ! 2;
chain = PV_PlayBuf(localbuf, ~f, LFSaw.ar(32,add:0.5).round(1), loop: 1);
sig = IFFT(chain, ~win); }.play; )

x.set(\rate, 0);
x.set(\rate, 1);
x.set(\rate, -2);
x.release(2);
)*/

