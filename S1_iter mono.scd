
///////perfect number generator
/*(~primes=[2,3,5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71];
({
var n=1.neg,c;
	~ps=8.collect{n=n+1; c=(2.pow(~primes.[n])-1).asInteger;
		if(c.isPrime,2.pow(~primes.[n]-1)*(2.pow(~primes.[n])-1),nil)}.reject(_.isNil);
	~ps.asFloat;
}.value)
);*/
////////oscillator wavetable
//exp temperament method ({var steps = 256;~nVals = steps.collect { |i| i.linexp(0, steps-1, 1, 64)};~nVals;}.value);
///server settings
(
s.options.numOutputBusChannels=3;
//s.options.numInputBusChannels=2;
s.options.memSize=8192*16;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
//s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="intemper6"
);
(s.waitForBoot{
s.scope;
s.meter;
s.freqscope;
s.makeGui(w);
(Tdef(\s1, {
(
(~n=1.neg;~array=496.collect{~n=~n+1;2.pow(~n/992)};
~bufferSize = 2048*4;
~signalSize = 1024*4);//less temperament range eg. 28-56 requires smaller buffer and signal size
//////
(Buffer.freeAll; ~w= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0.5pi];
signal=Signal.sineFill(~signalSize,~array,ph);  wt = signal.asWavetable;  ~w.loadCollection(wt); //signal.plot;
}.value;
);
//////polytope
/*(~theta = [45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad];
~phi = [35.26439.degrad,35.26439.neg.degrad,35.26439.neg.degrad,35.26439.degrad]);*/
/////////cube
(~theta = [45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad, 45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad];
~phi = [35.26439.degrad,35.26439.neg.degrad,35.26439.neg.degrad,35.26439.degrad, 35.26439.neg.degrad,35.26439.degrad,35.26439.degrad,35.26439.neg.degrad]);
/////dodecahedron
/*(~theta = [ 0.7854,0.7854,-0.7854,-0.7854,2.3562,2.3562,-2.3562,-2.3562,
            1.5708,1.5708,-1.5708,-1.5708,1.2000,1.9416,-1.2000,-1.9416,0,0,pi,pi ];

~phi = [ 0.6155,-0.6155,0.6155,-0.6155,0.6155,-0.6155,0.6155,-0.6155,
          1.0172,-1.0172,1.0172,-1.0172,0,0,0,0,
				0.3649,-0.3649,0.3649,-0.3649 ]);*/
///random, g,s distribution or animated, for latter set through arg on Select.kr on synthdef or controlbus
/*(~theta=[pi.rand2, pi.rand2,pi.rand2,pi.rand2];
~phi=[0.5pi.rand2,0.5pi.rand2,0.5pi.rand2,0.5pi.rand2]);*/
////////definitions
(~g = (2pi - (2pi / ((1 + 5.sqrt) / 2)));
~s = (2pi - (2pi / ((1 + 2.sqrt)))));
);
0.1.wait;
////////////////////////////////////////////////////osc func def
(
SynthDef(\auto_sdf, {
arg ton=0, pulserate=1, gain=0.25, angle=0, rez=0.1, decay=3, limit=2.sqrt, space=0.5pi, m=1, n=1, perc=4, filter=0.01, radia=1, gate=1;
var  s, ph, amps, theta, phi, p, coordinate, pulsef, pulseamp, pulseph=0pi, return=0, level=50, polytope=8, cv_temp=992;
var az, el, x, y, z, temper, amp, current, klang, env, mix, bound, mixl, mixr, mx, my, control, freq, fundamental=(440), lf=55;
var sigx=0, sigy=0, sigz=0, pulsor_x, pulsor_y, rx, ry, rz, rm=3, mod;

//////////////////////////////////////////////////control
bound = ([1, 1, 1].normalizeSum.sqrt * 3.sqrt).[0];
klang =  2.pow(ton  / 12);
freq = (fundamental * klang);
amp = (klang.reciprocal * level * gain);
pulsef = pulserate.reciprocal;
pulseamp = (pulserate.reciprocal * (fundamental / perc));
///////////////////////////////////////////////////////////I
//angle=LFSaw.kr(pulserate.reciprocal/10, mul:pi).round(pi/496).clip2(space);/// machine automaton pmono
mod = (0.5pi + SinOsc.kr(pulserate.reciprocal, mul:angle));
///////////////////////////////////////////////////////////
control = exp(Complex(0,1)*mod);
mx = control.real;
my = control.imag;
rx = ((m * cos(control.theta)) * cos(m * control.theta));
ry = ((m * sin(control.theta)) * sin(m * control.theta));
rz = ((n * sin(control.theta)) * sin(n * control.theta));
///////////////////////////////////////////////////////////I
//env = EnvGen.ar(Env.perc(0.01, decay, level:gain, curve:4.neg), gate:Trig.ar(Impulse.ar(pulsef)), doneAction:0); ///pmono stream
env = EnvGen.ar(Env.perc(0.01, decay, level:gain, curve:4.neg), gate:1, doneAction:2);  ///pbind window
///////////////////////////////////////////////////////////
pulsor_x=BPF.ar(Osc.ar(~w.bufnum, pulsef, phase:(control.real * pi), mul:amp), pulseamp, rez/2, bound).fold2(bound);
pulsor_y=BPF.ar(Osc.ar(~w.bufnum, pulsef, phase:(control.imag * pi), mul:amp), pulseamp, rez/2, bound).fold2(bound);
/////////////////////////////////////////////////////
pulsor_x = HPF.ar(pulsor_x.fold2(bound), lf);
pulsor_y = HPF.ar(pulsor_y.fold2(bound), lf);
///////////////////////////////////////////////////////////
current = (Saw.ar((fundamental), mul:(gain)).fold2(0.01) + (gain+1));
/////////////////////////////////////////////////////////
polytope.do{
/////////////////////////////////////////////////////
theta = ~theta.[return];
phi = ~phi.[return];
/////////////////////////////////////////////////
az = ((mx * pi) + theta).wrap2(pi).clip2(space);
el = ((my * 0.5pi) + phi).wrap2(0.5pi).clip2((space / 2));
//////////////////////////////////////////////////
x = (cos(m * az) * cos(n * el));
y = (sin(m * az) * cos(n*el));
z = (sin(n * el));
/////////////////////////////////////////////////
temper = (2.pow((x * (cv_temp / radia)) / cv_temp) * 2.pow((y * (cv_temp / radia)) / cv_temp) * 2.pow((z * (cv_temp / radia)) / cv_temp));
////////////////////////////////////////////////
coordinate = (x * y * z);
////////////////////////////////////////////////////////
ph = (0.5pi  * temper);
amps =  (amp * temper.reciprocal);
////////////////////////////////////////////////////////T
pulseph = (pulseph + (pi / polytope));
p = BPF.ar(Osc.ar(~w.bufnum, pulsef * fundamental, phase:pulseph, mul:amp), pulseamp, rez/2, coordinate).fold2(bound);
//////////////////////////////////////////////////
s = BPF.ar((Osc.ar(~w.bufnum, (freq * temper), phase:ph, mul:amps).abs*SinOsc.ar((freq * temper), phase:ph, mul:amps)), (freq * temper), rez);
////////////////////////////////////////////////////////
s = ((s * coordinate.sign) * (p.fold2(filter) + filter.linlin(0,1,1,0)));
//////////////////////////////////////////////////
s = LeakDC.ar(s * current);
//////////////////////////////////////////////////////E
sigx = sigx + LeakDC.ar((s * x));  //////////////////////////////////////////////////////x of mass
sigy = sigy + LeakDC.ar((s * y));  //////////////////////////////////////////////////////y of mass
sigz = sigz + LeakDC.ar((s * z)) ; /////////////////////////////////////////////////////z of mass emit e
/////////////////////////////////////////////////////
return = return +1};
/////////////////////////////////////////////////////
sigx = HPF.ar(sigx.fold2(bound), lf);
sigy = HPF.ar(sigy.fold2(bound), lf);
sigz = HPF.ar(sigz.fold2(bound), lf);
////////////////////////////////////////////////////////R
mixl = [LeakDC.ar(sigx.fold2(limit)), LeakDC.ar(pulsor_x.fold2(limit))];
mixr = [LeakDC.ar(sigy.fold2(limit)), LeakDC.ar(pulsor_y.fold2(limit))];
/////////////////////////////mix=[mixl,mixr];
///////////////////////////////////////////////////////mix=[mixl,mixr];
////////////////////////////////////////when with freeverb run slow else s crash/// 70%+ crash at tempo 0.5 with l and r pattern, set in balance
//Out.ar(0,LeakDC.ar(FreeVerb.ar(Mix.ar(mixl),mix:(bound / rm), room:2.pow((rx * (cv_temp/2)) / cv_temp)) ,mul:env));
//Out.ar(1,LeakDC.ar(FreeVerb.ar(Mix.ar(mixr),mix:(bound / rm), room:2.pow((ry * (cv_temp/2)) / cv_temp)) ,mul:env));
//Out.ar(0,Pan2.ar(LeakDC.ar(FreeVerb.ar(sigz.fold2(limit),mix:(bound / rm) ,room:2.pow((rz * (cv_temp/2)) / cv_temp))), pos:my, level:env));
Out.ar(0,LeakDC.ar(Mix.ar(mixl) ,mul:env));
Out.ar(1,LeakDC.ar(Mix.ar(mixr) ,mul:env));
Out.ar(0,Pan2.ar(LeakDC.ar(sigz.fold2(limit)), pos:rz, level:env));
/////////////////////////////////////////////////////
}).add;
);
4.wait;
//////~sdf=Synth.new(\auto_sdf);
(
///event stream pattern definition
~ton = 0;
~m = 2;
~n = 2;
~pulsrate = 1;
~space = 0.5pi;
~rate_r = 1;
~rate_l = 1;
~gate_r = 1;
~gate_l = 1;

~spin_r = 0.501pi;
~spin_l = 0.499pi;

~gain_r = 0.33;
~gain_l = 0.26;

~resonance_r = 0.01;
~resonance_l = 0.01;

~decay_r = 2;
~decay_l = 2;

~limit_distortion_r = 1;
~limit_distortion_l = 1;

~perc_tone_r = 4;
~perc_tone_l = 2;

~filter_r = 0.001;
~filter_l = 0.001;

~radia_r =1;
~radia_l =1;

~tempo = 1;    ///low value is fast
~dif_l =1;
~dif_pulse = 1;
);
///
(
(
~eventR = Pdef(\auto_pdf1,
//Pmono(\auto_sdf,
Pbind(\instrument, \auto_sdf,
		\dur,Pfunc{~rate_r},
	//	\ton,Pseq([2,7,10,10,12,12,10,10,9,7],inf),  ////pentatonic
		\ton,Pseq([2, 7,10,10,12,12,10,10,12,12,10,10, 9, 9, 7, 7],inf),
		\angle,Pfunc{~spin_r},  \pulserate,Pfunc{~pulsrate},  \decay,Pfunc{~decay_r}, \gain,Pfunc{~gain_r},
		\rez,Pfunc{~resonance_r},  \limit,Pfunc{~limit_distortion_r},  \space,Pfunc{~space},  \m,Pfunc{~m},
		\n,Pfunc{~n}, \perc,Pfunc{~perc_tone_r},  \filter,Pfunc{~filter_r},  \radia,Pfunc{~radia_r}, \gate,Pfunc{~gate_r}
))
);
(
~eventL = Pdef(\auto_pdf2,
//Pmono(\auto_sdf,
Pbind(\instrument, \auto_sdf,
		\dur,Pfunc{~rate_l},
		//\ton,Pseq([17.neg, 14.neg, 10.neg],inf), //octave lower
	//	\ton,Pseq([17.neg, 10.neg],inf), //octave lower
	//    \ton,Pseq([5.neg, 2],inf),
		//				\ton,Pseq([5.neg, 2.neg, 2, 2.neg],inf),
	//	\ton,Pseq([10.neg, 5.neg, 2.neg, 2, 2.neg, 5.neg],inf),
		\ton,Pseq([5.neg, 2.neg, 2],inf),///triplet
		\angle,Pfunc{~spin_l},  \pulserate,Pfunc{~pulsrate}, \decay,Pfunc{~decay_l},  \gain,Pfunc{~gain_l},
		\rez,Pfunc{~resonance_l},  \limit,Pfunc{~limit_distortion_l},  \space,Pfunc{~space},  \m,Pfunc{~m},
		\n,Pfunc{~n}, \perc,Pfunc{~perc_tone_l},  \filter,Pfunc{~filter_l}, \radia,Pfunc{~radia_l}, \gate,Pfunc{~gate_l}
))
);
);
0.1.wait;
/////////////////////////////////////////////////////////MIDI
(MIDIClient.init;  MIDIIn.connectAll;
(MIDIdef(\knob1, {|val, num, chan, sec|
var tempo;
tempo = val.linlin(0, 127, 0.25, 2);
tempo.postln;
~tempo = tempo}, 1));
(MIDIdef(\pad0, {|val, num, chan, sec|
var ton;
if(val > 0, ton = 0);
ton.postln;
~ton = ton}, 1));
);
(
////event stream routine
((
~tseq = Pseq([1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/2],inf).asStream;
~stream_s = Routine({loop{
~rate_r =( ~tseq.next * ~tempo);
~rate_l = ( ~tseq.next * ~tempo * ~dif_l);
~pulsrate = ( ~tseq.next * ~tempo * ~dif_pulse);
(~tseq.next * ~tempo).wait;
}});
);
~stream_s.play;
);
~eventR.play;
~eventL.play;
/////////////////////////////////////////
((
~stream_e = Routine({loop{
var angle_r, angle_l;
angle_r = ( 0.001pi.rand2);
angle_l =  ( 0.001pi.rand2);
~spin_r = angle_r;
~spin_l = angle_l;
(1/32).wait;
}});
);
~stream_e.play)
)
});
Tdef(\s1).play);
})

~eventL.pause;
~eventR.pause;
~eventR.stop;
~eventL.stop;
~stream_s.pause;
~stream_s.stop;
~stream_e.pause;
~stream_e.stop;



//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);






