///server settings
(
s.options.numOutputBusChannels=2;
s.options.memSize=8192*32;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
//s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL v2 ");
//ServerOptions.inDevices
s.boot;
s.scope;
s.meter;
s.freqscope;
);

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




/////////load buffer sound files for render
(
~cx=Buffer.readChannel(s,,channels:0);
~cy=Buffer.readChannel(s,,channels:0);
);
////
(
/////////////////////////////////////////////////////////////////disperse range array//copilot gen
({
var n = 18;
~idx = Array.fill(n, { |i|
((i / (n - 1)).linexp(0, 1, 1, (512/1)) - 1).round.asInteger
});
~idx.postln;
}.defer);
/////////////////////////////////////////////////////////////fft info
////////////////////bin width=sample rate / fft size (frames)
////////////////////cf= bin * (sample rate / fft size)
///////////////////////////////////////////////////////////////fft buffer alloc
~frames=(512 * 2);
/////////////////////////////////////////////////////////////////////render func
(
SynthDef(\render_stereo,
{
/////////////////////////////////////////////////////////////////variables
arg level=0.5, limit=1, rate=1;
var mouseronda;
var buffL, buffR, renderL, renderR, crenderL, crenderR, sigL, sigR, sig;
var re=0, g=(2pi-(2pi/((1+5.sqrt)/2))), si=(2pi-(2pi/((1+2.sqrt)))), sampler;
var space=0.5pi, fund=230, cv_temp=992, radia=0.5;
var roomx ,roomy ,roomz, verbx, verby, verbz, m, n, difuse, az, el, th, ph, mx, my, f1, f2;
var rx, ry, rz, angmod, distortion, x, y, z, bound, sigf, current, sigx, sigy, sigz, freeze1, freeze2;

///////////////////////////////////////////////////////////////////for file buffer input
buffL = PlayBuf.ar(1, ~cx.bufnum,BufRateScale.kr(~cx.bufnum), loop:0);
buffR = PlayBuf.ar(1, ~cy.bufnum,BufRateScale.kr(~cy.bufnum), loop:0);
////////////////////////for spectral freeze, buffer need and scplugins PV
f1 = Buffer.alloc(s, ~cx.duration.calcPVRecSize(~frames, 0.25));
f2 = Buffer.alloc(s, ~cy.duration.calcPVRecSize(~frames, 0.25));
//////////////////////////////////////////////////////////////////////////////////////////////////// for incoming in signal
////////////////////////////////////, not freeze ready, remove if so anf ifft on crender
//buffL=LeakDC.ar(SoundIn.ar(0));
//buffR=LeakDC.ar(SoundIn.ar(1));
//////////////////////////////////////////////////////////////////////////////////current sig, values init
distortion = 0.0001;
current = ( Saw.ar(fund, level).fold2(distortion) + (distortion + level));
bound = ([1, 1, 1].normalizeSum.sqrt * 5.sqrt).[0];
m = 1; n = 1;
angmod=(0.5pi);
//////////////////////////////////////////////////////////////render iteration
17.do{
sampler = LocalBuf(~frames);
///////////////////////////////////////////////////////////////fft processing
renderL = FFT(sampler, in:buffL, hop:0.25);
renderR = FFT(sampler, in:buffR, hop:0.25);
////////////////////////////////////////////////////////////mod pvcollect function for sig alteration
crenderL= renderL.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[re]+50, zeroothers:1);
crenderR = renderR.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re],tobin:  ~idx.[re]+50, zeroothers:1);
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
rz = ((n * sin(el)) + sin(n * el));
//////////////////////////////////////////////////
x = ((cos(az) * cos(el)) * ((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho))).clip2(1);
y = ((sin(az) * cos(el)) * ((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho))).clip2(1);
z = ((sin(el)) * (Complex(rz, rz).rho)).clip2(1);
/////////////////////////////////////////////////////return
re = re + 1;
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
}
}).add;
)
);

//////
(
///start sound
~rend=Synth.new(\render_stereo,[ \level,0.05, \limit,2, \rate,2]);
//record duration of buffer file
s.record(numChannels:2,duration:(60*21)+0);
)



//////////////////////////rate
{PlayBuf.ar(1,~b, rate: 1)}.play;
{PlayBuf.ar(1, ~b, rate: MouseX.kr(0,1))}.play;
~b = Buffer.readChannel(s,"D:/Recordings/s1s2 take1 SC_261024_120930.wav",channels:0);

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
