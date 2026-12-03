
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

(
s.waitForBoot{
s.scope;
s.meter;
s.freqscope;
s.makeGui(w);
(Tdef(\s1, {
(
////////definitions
(~g = (2pi - (2pi / ((1 + 5.sqrt) / 2)));
~si = (2pi - (2pi / ((1 + 2.sqrt)))));
);
(~n=1.neg;~array=496.collect{~n=~n+1;2.pow(~n/992)};
~np=0;~pharray=496.collect{~np=(~np+~si).wrap2(pi)};
~bufferSize = 2048*4;
~signalSize = 1024*4);//less temperament range eg. 28-56 requires smaller buffer and signal size
///////////////////////asymmetric as ofset
(Buffer.freeAll; ~wr= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[~g];
signal=Signal.sineFill(~signalSize,~array,ph);  wt = signal.asWavetable;  ~wr.loadCollection(wt);//signal.plot;
}.value;
);0.01.wait;
///////////////////////asymmetric as period
(~wp= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=~pharray;
signal=Signal.sineFill(~signalSize,~array,ph);  wt = signal.asWavetable;  ~wp.loadCollection(wt);//signal.plot;
}.value;
);0.01.wait;
///////////////////////symmetric
( ~w= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0.5pi];
signal=Signal.sineFill(~signalSize,~array,ph);  wt = signal.asWavetable;  ~w.loadCollection(wt);// signal.plot;
}.value;
);0.01.wait;
//////polytope simplex
/*(~theta=[45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad];
~phi=[35.26439.degrad,35.26439.neg.degrad,35.26439.neg.degrad,35.264 39.degrad]);*/
(~dvtn = 0.0001pi.rand2;
//~dvtn =0;
~polytope = 3;
~theta=[45.degrad+~dvtn.rand2, 45.neg.degrad+~dvtn.rand2, 135.degrad+~dvtn.rand2, 135.neg.degrad+~dvtn.rand2 , ~dvtn*pi];
~phi=[35.26439.degrad+~dvtn.rand2, 35.26439.neg.degrad+~dvtn.rand2, 35.26439.neg.degrad+~dvtn.rand2, 35.26439.degrad+~dvtn.rand2, ~dvtn*0.5pi]);
0.1.wait;
////////////////////////////////////////////////////osc func def
(
~cynth=(
SynthDef(\auto_sdf, {
arg ton=0, pulserate=1, gain=0.25, angle=0, rez=0.1, decay=3, limit=2.sqrt,
		space=0.5pi, m=1, n=1, perc=4, filter=0.01, radia=1, gate=1, fund=360,
		perc_l=1, odrv=1, revm=0.3, revr=1, drive=100;
var  s, ph, amps, theta, phi, p, coordinate, pulsef, pulseamp, pulseph=0pi, return=0, level=25, rect, polytope=~polytope, cv_temp=992;
var az, el, x, y, z, temper, amp, current, klang, env, mix, bound, mixl, mixr, mx, my, control, freq, fundamental, lf=55;
var sigx=0, sigy=0, sigz=0, pulsor_x, pulsor_y, rx, ry, rz, rm=3, mod;
//////////////////////////////////////////////////control
fundamental=(fund*(9 / 8));
bound = ([1, 1, 1].normalizeSum.sqrt * 2.sqrt).[0];
klang =  2.pow(ton  / 12);
freq = (fundamental * klang);
amp = (klang.reciprocal * level * gain);
rect = (amp * odrv);
pulsef = pulserate.reciprocal;
pulseamp = (pulserate.reciprocal * (fundamental / perc));
///////////////////////////////////////////////////////////I
//angle=LFSaw.kr(pulserate.reciprocal/10, mul:pi).round(pi/496).clip2(space);/// machine automaton pmono
mod = (space + LFSaw.kr(pulserate.reciprocal*0.1, mul:angle));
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
pulsor_x=BPF.ar(Osc.ar(~wr.bufnum, pulsef, phase:(control.real * pi), mul:amp), pulseamp,(rez / level), perc_l).fold2(bound);
pulsor_y=BPF.ar(Osc.ar(~wr.bufnum, pulsef, phase:(control.imag * pi), mul:amp), pulseamp, (rez / level), perc_l).fold2(bound);
/////////////////////////////////////////////////////
pulsor_x = HPF.ar(pulsor_x.fold2(bound), lf);
pulsor_y = HPF.ar(pulsor_y.fold2(bound), lf);
///////////////////////////////////////////////////////////
current = (Saw.ar((fundamental), mul:rect).fold2(odrv / drive)  + (rect+(odrv / drive)));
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
coordinate = (x + y + z);
////////////////////////////////////////////////////////
ph = (0.5pi  * temper);
amps =  (amp  * temper.reciprocal);
////////////////////////////////////////////////////////T
pulseph = (pulseph + (pi / polytope));
p = BPF.ar(Osc.ar(~wp.bufnum, pulsef * fundamental, phase:pulseph, mul:amps), pulsef * fundamental, (rez / level), (amps * perc_l)).fold2(bound);
//////////////////////////////////////////////////
s = BPF.ar((Osc.ar(~w.bufnum, (freq * temper), phase:ph, mul:amps).abs*SinOsc.ar((freq * temper), phase:ph, mul:amps)), (freq * temper), rez);
////////////////////////////////////////////////////////
s = ((s * coordinate) * (p.fold2(filter) + filter.linlin(0,1,1,0)));
//////////////////////////////////////////////////
s = LeakDC.ar(s * current).fold2(limit);
//////////////////////////////////////////////////////E
sigx = sigx + LeakDC.ar((s * x));  //////////////////////////////////////////////////////x of mass
sigy = sigy + LeakDC.ar((s * y));  //////////////////////////////////////////////////////y of mass
sigz = sigz + LeakDC.ar((s * z)) ; /////////////////////////////////////////////////////z of mass emit e
/////////////////////////////////////////////////////
return = return +1};
/////////////////////////////////////////////////////nnoreverb
sigx = HPF.ar(sigx.fold2(bound), lf);
sigy = HPF.ar(sigy.fold2(bound), lf);
sigz = HPF.ar(sigz.fold2(bound), lf);
//////////////////////////////////////////////
//sigx = FreeVerb.ar(HPF.ar(sigx.fold2(bound), lf), mix:revm, room:revr);
//sigy = FreeVerb.ar( HPF.ar(sigy.fold2(bound), lf), mix:revm, room:revr);
//sigz = FreeVerb.ar(HPF.ar(sigz.fold2(bound), lf), mix:revm, room:revr);
////////////////////////////////////////////////////////R
/////////////////////////////mix
//mixl = [LeakDC.ar(sigx.fold2(bound)), LeakDC.ar(pulsor_x.fold2(bound))];
//mixr = [LeakDC.ar(sigy.fold2(bound)), LeakDC.ar(pulsor_y.fold2(bound))];
//Out.ar(0,LeakDC.ar(Mix.ar(mixl) ,mul:env));
//Out.ar(1,LeakDC.ar(Mix.ar(mixr) ,mul:env));
/////////////////////////////mix=[mixl,mixr];
///////////////////////////////////////////////////////mix=[mixl,mixr];
////////////////////////////////////////when with freeverb run slow else s crash/// 70%+ crash at tempo 0.5 with l and r pattern, set in balance
//Out.ar(0,LeakDC.ar(FreeVerb.ar(Mix.ar(mixl),mix:(bound / rm), room:2.pow((rx * (cv_temp/2)) / cv_temp)) ,mul:env));
//Out.ar(1,LeakDC.ar(FreeVerb.ar(Mix.ar(mixr),mix:(bound / rm), room:2.pow((ry * (cv_temp/2)) / cv_temp)) ,mul:env));
//Out.ar(0,Pan2.ar(LeakDC.ar(FreeVerb.ar(sigz.fold2(limit),mix:(bound / rm) ,room:2.pow((rz * (cv_temp/2)) / cv_temp))), pos:my, level:env));
Out.ar(0,LeakDC.ar(sigx.fold2(bound) ,mul:env));
Out.ar(1,LeakDC.ar(sigy.fold2(bound) ,mul:env));
Out.ar(0,Pan2.ar(LeakDC.ar(sigz.fold2(bound)), pos:rz, level:env));
Out.ar(0,Pan2.ar(LeakDC.ar(pulsor_x.fold2(bound), mul:perc_l), pos:rx, level:env));
Out.ar(0,Pan2.ar(LeakDC.ar(pulsor_y.fold2(bound),  mul:perc_l), pos:ry, level:env));
/////////////////////////////////////////////////////
});
);
~cynth.add;
);
0.1.wait;
//////~sdf=Synth.new(\auto_sdf);
(
///event stream pattern definition
~m = 1;
~n = 2;
~pulsrate = 1;
~space = 0.5pi;
~rate_r = 1;
~rate_l = 1;
~gate_r = 1;
~gate_l = 1;
~spin_r = 0.501pi;
~spin_l = 0.499pi;

~fund = (220 * (9/8));
~revm = 0.8;
~revr = 1;

~ofset_r = 0.001pi;
~ofset_l = 0.001pi;

~gain_r = 0.4;
~gain_l = 0.35;

(
~perc_tone_r = 2;
~perc_tone_l = 8;
~perc_level = 32;
~gain_perc_r = (~gain_r * (~perc_tone_r * ~perc_level));
~gain_perc_l = (~gain_l * (~perc_tone_l *~perc_level ));
);

~resonance_r = 0.001;
~resonance_l = 0.0001;

~decay_r = 2;
~decay_l = 2;

~limit_distortion_r = 2;
~limit_distortion_l = 2;
~overdrive = 1;
~drive = 50;

~filter_r = 0.001;
~filter_l = 0.001;

~radia_r =1;
~radia_l =1;

~tempo = 1;    ///low value is fast
~dif_l =1;
~dif_pulse = 1;
);
(
(
~eventR = Pdef(\auto_pdf1,
//Pmono(\auto_sdf,
Pbind(\instrument, \auto_sdf,
		\dur, Pfunc{~rate_r}, \fund, Pfunc{~fund}, \perc_l, Pfunc{~gain_perc_r}, \odrv, Pfunc{~overdrive},
		//\ton, Pseq([2,7,10,10,12,12,10,10,9,7],inf),  ////pentatonic
         \ton, Pseq([2, 7,10,10,12,12,10,10,12,12,10,10, 9, 9, 7, 7],inf),
		\angle, Pfunc{~spin_r},  \pulserate,Pfunc{~pulsrate},  \decay,Pfunc{~decay_r}, \gain,Pfunc{~gain_r},
		\rez, Pfunc{~resonance_r},  \limit,Pfunc{~limit_distortion_r},  \space,Pfunc{~space},  \m,Pfunc{~m},
		\n, Pfunc{~n}, \perc,Pfunc{~perc_tone_r},  \filter,Pfunc{~filter_r},  \radia,Pfunc{~radia_r}, \gate,Pfunc{~gate_r},
		\revr,Pfunc{~revr}, \revm,Pfunc{~revm}, \drive,Pfunc{~drive}
))
);
(
~eventL = Pdef(\auto_pdf2,
//Pmono(\auto_sdf,
Pbind(\instrument, \auto_sdf,
		\dur, Pfunc{~rate_l}, \fund,Pfunc{~fund},  \perc_l, Pfunc{~gain_perc_l}, \odrv, Pfunc{~overdrive},
	   //\ton, Pseq([10.neg, 5.neg, 2.neg, 2, 2.neg, 5.neg],inf), /////////////////////////////////////quatr
    	//\ton, Pseq([5.neg, 2.neg, 2, 2.neg],inf), ///////////////////////////////////tri loop
	   //\ton, Pseq([5.neg, 2.neg, 2],inf), ///////////////////////////////////////tri
     //  \ton, Pseq([5.neg, Rest(1/4), 2.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2.neg, 2],inf),
		 \ton, Pseq([5.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2, Rest(1/4), 2, Rest(1/4), 5.neg, 2],inf),
    	//\ton, Pseq([5.neg, 2],inf).asStream; ////////////////////////////////di
	  //\ton, Pseq([17.neg, 10.neg],inf),//////////////lower oct
	   //\ton, Pseq([17.neg, 14.neg, 10.neg],inf),//////////////lower oct
		\angle, Pfunc{~spin_l},  \pulserate,Pfunc{~pulsrate}, \decay,Pfunc{~decay_l},  \gain,Pfunc{~gain_l},
		\rez, Pfunc{~resonance_l},  \limit,Pfunc{~limit_distortion_l},  \space,Pfunc{~space},  \m,Pfunc{~m},
		\n, Pfunc{~n}, \perc,Pfunc{~perc_tone_l},  \filter,Pfunc{~filter_l}, \radia,Pfunc{~radia_l}, \gate,Pfunc{~gate_l},
		\revr,Pfunc{~revr}, \revm,Pfunc{~revm}, \drive,Pfunc{~drive}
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
///////////////////////////////////////////////////event stream routine
((
~tseq = Pseq([1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/2],inf).asStream;
///////////////////////////////////////////////
~stream_s = Routine({loop{
~gain_perc_r = (~gain_r * (~perc_tone_r * ~perc_level));
~gain_perc_l = (~gain_l * (~perc_tone_l *~perc_level ));
~ton_r = ~sseq_r.next;
~ton_l = ~sseq_l.next;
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
angle_r = ~ofset_r;
angle_l =  ~ofset_l;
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






