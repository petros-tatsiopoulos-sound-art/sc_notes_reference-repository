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

///////////////////////////////////////////////////////////////fft buffer alloc
~frames=(512 * 2);
/////////////////////////////////////////////////////////////////////render func
(
SynthDef(\render_stereo,
{
/////////////////////////////////////////////////////////////////variables
var buffL, buffR, renderL, renderR, crenderL, crenderR, sigL, sigR, sig;
var re=0, g=(2pi-(2pi/((1+5.sqrt)/2))), si=(2pi-(2pi/((1+2.sqrt))));
var level=2, space=0.5pi, fund=230, limit=1, cv_temp=992, radia=4;
var roomx ,roomy ,roomz, verbx, verby, verbz, m, n, difuse, az, el, th, ph, mx, my;
var rx, ry, rz, angmod, distortion, x, y, z, bound, sigf, current, sigx, sigy, sigz;

///////////////////////////////////////////////////////////////////for file buffer input
buffL = PlayBuf.ar(1, ~cx.bufnum,BufRateScale.kr(~cx.bufnum), loop:0);
buffR = PlayBuf.ar(1, ~cy.bufnum,BufRateScale.kr(~cy.bufnum), loop:0);
// for incoming in signal
//buffL=LeakDC.ar(SoundIn.ar(0));
//buffR=LeakDC.ar(SoundIn.ar(1));
///////////////////////////////////////////////////current sig, values init
distortion = 0.0001;
current = ( Saw.ar(fund, level).fold2(distortion) + (distortion + level));
bound = ([1, 1, 1].normalizeSum.sqrt * 3.sqrt).[0];
m = 1; n = 1;
angmod=(0.5pi);
//////////////////////////////////////////////////////////////render iteration
17.do{
///////////////////////////////////////////////////////////////fft processing
renderL=FFT(LocalBuf(~frames), in:buffL);
renderR=FFT(LocalBuf(~frames), in:buffR);
////////////////////////////////////////////////////////////mod pvcollect function for sig alteration
crenderL= renderL.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re], tobin: ~idx.[re]+25, zeroothers:1);
crenderR = renderR.pvcollect(~frames, { |mag, phase, index|  [mag, phase] }, frombin: ~idx.[re],tobin:  ~idx.[re]+25, zeroothers:1);
///////////////////////////////////////////////////////////////ambi space
th = (angmod + g).wrap2(pi);
ph = (angmod + si).wrap2(0.5pi);
difuse = exp(Complex(0, 1) * ph);
mx = difuse.real;
my = difuse.imag;
/////////////////////////////////////////////////
az = ((mx * pi) + th).wrap2(pi).clip2(space);
el = ((my * 0.5pi) + ph).wrap2(0.5pi).clip2((space / 2));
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
sig = (Mix.ar([IFFT.ar(crenderL), IFFT.ar(crenderR)]) );
sigx= FreeVerb.ar(sig.fold2(bound), mix:verbx.reciprocal.clip(0, 1), room:roomx.reciprocal.clip(0, 1), mul:x);
sigy = FreeVerb.ar(sig.fold2(bound), mix:verby.reciprocal.clip(0, 1), room:roomy.reciprocal.clip(0, 1), mul:y);
sigz = FreeVerb.ar(sig.fold2(bound), mix:verbz.reciprocal.clip(0, 1), room:roomz.reciprocal.clip(0, 1), mul:z);
/////////////////////////////////////////////////out m
//sigf = Mix.ar([sigx, sigy, sigz]).fold2(limit);
//Out.ar(0,LPF.ar(HPF.ar(LeakDC.ar(sigf),110),18000, mul: level));
///////////////////////////////////////////////////xy difuse to stereo
Out.ar(0,Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(sigx),110),18000), pos:x, level:level));
Out.ar(0,Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(sigy),110),18000), pos:y, level:level));
Out.ar(0,Pan2.ar(LPF.ar(HPF.ar(LeakDC.ar(sigz),110),18000), pos:z, level:level));
}
}).add;
)
);

//////
(
///start sound
~rend=Synth.new(\render_stereo);
//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);
)
