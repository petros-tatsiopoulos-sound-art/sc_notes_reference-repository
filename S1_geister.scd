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
s.options.numOutputBusChannels=2;
//s.options.numInputBusChannels=2;
s.options.memSize=8192*8;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
//s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="int16"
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
//////////////////////////////////////////
(Buffer.freeAll; ~w= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0.5pi];
signal=Signal.sineFill(~signalSize,~array,ph);  wt = signal.asWavetable;  ~w.loadCollection(wt); //signal.plot;
}.value;
);
/////////////////////////////////////////add wavetables (sinefill) to make complex waves
//////////////////////////////////////////polytope
(~theta=[45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad];
~phi=[35.26439.degrad,35.26439.neg.degrad,35.26439.neg.degrad,35.26439.degrad]);
///random, g,s distribution or animated, for latter set through arg on Select.kr on synthdef or controlbus
/*(~theta=[pi.rand2, pi.rand2,pi.rand2,pi.rand2];
~phi=[0.5pi.rand2,0.5pi.rand2,0.5pi.rand2,0.5pi.rand2]);*/
////////////////////////////////////////////definitions
(~g = (2pi - (2pi / ((1 + 5.sqrt) / 2)));
~s = (2pi - (2pi / ((1 + 2.sqrt)))));
);
0.1.wait;
////////////////////////////////////////////////////osc func def
(
SynthDef(\auto_sdf, {
arg ton=0, pulserate=1, gain=0.25, angle=0, rez=0.1, decay=3, limit=2.sqrt, space=0.5pi, m=1, n=1, perc=4, filter=0.01, radia=1, odrv=1;
var  s1, s2, s3, s4, ph1, ph2, ph3, ph4, amp, theta1, phi1, theta2, phi2, theta3, phi3, theta4, phi4, p1, p2, p3, p4, level=50;
var az1, el1, az2, el2, az3, el3, az4, el4, x1, y1, z1, x2, y2, z2, x3, y3, z3, x4, y4, z4, t1, t2, t3, t4, amp1, amp2, amp3, amp4;
var current, klang, klang_amp, env, mix, bound, mixl, mixr, mx, my, control, fundamental, freq, sigx, sigy, sigz ,cv_temp, pulsor_x, pulsor_y;
var coordinate1, coordinate2, coordinate3, coordinate4, sign1, sign2, sign3, sign4, polytope=1, return=0, rect;
//////////////////////////////////////////////////control
bound = ([1, 1, 1].normalizeSum.sqrt * 2.sqrt).[0];
cv_temp = 992;
klang =  2.pow(ton  / 12);
klang_amp = klang.reciprocal;
fundamental = (440);
freq = (fundamental * klang);
amp = (klang_amp * level * gain);
rect = (amp * odrv);
//angle=LFSaw.kr(pulserate.reciprocal/10, mul:pi).round(pi/496).clip2(space);/// machine automaton pmono
control = exp(Complex(0,1)*angle);
mx = control.real;
my = control.imag;
//mx = ((m * cos(control.theta)) * cos(m * control.theta));///////cardioid//my = ((m * sin(control.theta)) * sin(m * control.theta));
////sphx = (mx * cos(n * (re.theta / 2)));///// spherical harmonic////sphy = (my * cos(n * (re.theta / 2)));////sphz = (sin(n * (re.theta / 2)));
//env = EnvGen.ar(Env.perc(0.01, decay, level:gain, curve:4.neg), gate:Trig.ar(Impulse.ar(pulserate.reciprocal)), doneAction:0);env=gain; ///pmono stream
env = EnvGen.ar(Env.perc(0.01, decay, level:gain, curve:4.neg), doneAction:2);  ///pbind window

polytope.do{
//////////////////////////////////////////////////spat
theta1 = ~theta.[0];   phi1 = ~phi.[0];
theta2 = ~theta.[1];   phi2 = ~phi.[1];
theta3 = ~theta.[2];   phi3 = ~phi.[2];
theta4 = ~theta.[3];   phi4 = ~phi.[3];
/////////////////////////////////////////////////
az1 = ((mx * pi) + theta1).wrap2(pi).clip2(( space));   el1 = ((my * 0.5pi) + phi1).wrap2(0.5pi).clip2(( (space / 2)));
az2 = ((mx * pi) + theta2).wrap2(pi).clip2(( space));   el2 = ((my * 0.5pi) + phi2).wrap2(0.5pi).clip2(( (space / 2)));
az3 = ((mx * pi) + theta3).wrap2(pi).clip2(( space));   el3 = ((my * 0.5pi) + phi3).wrap2(0.5pi).clip2(( (space / 2)));
az4 = ((mx * pi) + theta4).wrap2(pi).clip2(( space));   el4 = ((my * 0.5pi) + phi4).wrap2(0.5pi).clip2(( (space / 2)));
//////////////////////////////////////////////////
x1 = (cos(m * az1) * cos(n * el1));   y1 = (sin(m * az1) * cos(n*el1));   z1 = (sin(n * el1));
x2 = (cos(m * az2) * cos(n * el2));   y2 = (sin(m * az2) * cos(n*el2));   z2 = (sin(n * el2));
x3 = (cos(m * az3) * cos(n * el3));   y3 = (sin(m * az3) * cos(n*el3));   z3 = (sin(n * el3));
x4 = (cos(m * az4) * cos(n * el4));   y4 = (sin(m * az4) * cos(n*el4));   z4 = (sin(n * el4));
/////////////////////////////////////////////////
t1 = (2.pow((x1 * radia * cv_temp) / cv_temp) * 2.pow((y1 * radia * cv_temp) / cv_temp) * 2.pow((z1 * radia * cv_temp) / cv_temp));
t2 = (2.pow((x2 * radia * cv_temp) / cv_temp) * 2.pow((y2 * radia * cv_temp) / cv_temp) * 2.pow((z2 * radia * cv_temp) / cv_temp));
t3 = (2.pow((x3 * radia * cv_temp) / cv_temp) * 2.pow((y3 * radia * cv_temp) / cv_temp) * 2.pow((z3 * radia * cv_temp) / cv_temp));
t4 = (2.pow((x4 * radia * cv_temp) / cv_temp) * 2.pow((y4 * radia * cv_temp) / cv_temp) * 2.pow((z4 * radia * cv_temp) / cv_temp));
////////////////////////////////////////////////
coordinate1 = (x1 + y1 + z1);
coordinate2 = (x2 + y2 + z2);
coordinate3 = (x3 + y3 + z3);
coordinate4 = (x4 + y4 + z4);
////////////////////////////////////////////////////////T
ph1 = (0.5pi  * t1);
ph2 = (0.5pi  * t2);
ph3 = (0.5pi  * t3);
ph4 = (0.5pi  * t4);
amp1 =  (amp * t1.reciprocal);
amp2 =  (amp * t2.reciprocal);
amp3 =  (amp * t3.reciprocal);
amp4 =  (amp * t4.reciprocal);
/////////////////////////////////////////////////////
pulsor_x=BPF.ar(Osc.ar(~w.bufnum, pulserate.reciprocal, phase:(control.real * pi), mul:amp), pulserate.reciprocal * (fundamental / perc), rez/2).fold2(bound);
pulsor_y=BPF.ar(Osc.ar(~w.bufnum, pulserate.reciprocal, phase:(control.imag * pi), mul:amp), pulserate.reciprocal * (fundamental / perc), rez/2).fold2(bound);
p1 = BPF.ar(Osc.ar(~w.bufnum, pulserate.reciprocal, phase:0pi, mul:amp), pulserate.reciprocal * (fundamental / perc), rez/2, coordinate1).fold2(bound);
p2 = BPF.ar(Osc.ar(~w.bufnum, pulserate.reciprocal, phase:0.25pi, mul:amp), pulserate.reciprocal * (fundamental / perc), rez/2, coordinate2).fold2(bound);
p3 = BPF.ar(Osc.ar(~w.bufnum, pulserate.reciprocal, phase:0.5pi, mul:amp), pulserate.reciprocal * (fundamental / perc), rez/2, coordinate3).fold2(bound);
p4 = BPF.ar(Osc.ar(~w.bufnum, pulserate.reciprocal, phase:0.75pi, mul:amp), pulserate.reciprocal * (fundamental / perc), rez/2, coordinate4).fold2(bound);
///////////////////////////////////////////////////////////I
current = (Saw.ar((fundamental), mul:(rect)).fold2(odrv / 100) + (rect+(odrv * (odrv / 100))));
//////////////////////////////////////////////////
s1 = BPF.ar((Osc.ar(~w.bufnum, (freq * t1), phase:ph1, mul:amp1).abs*SinOsc.ar((freq * t1), phase:ph1, mul:amp1)), (freq * t1), rez);
s2 = BPF.ar((Osc.ar(~w.bufnum, (freq * t2), phase:ph2, mul:amp2).abs*SinOsc.ar((freq * t2), phase:ph2, mul:amp2)), (freq * t2), rez);
s3 = BPF.ar((Osc.ar(~w.bufnum, (freq * t3), phase:ph3, mul:amp3).abs*SinOsc.ar((freq * t3), phase:ph3, mul:amp3)), (freq * t3), rez);
s4 = BPF.ar((Osc.ar(~w.bufnum, (freq * t4), phase:ph4, mul:amp4).abs*SinOsc.ar((freq * t4), phase:ph4, mul:amp4)), (freq * t4), rez);
//////////////////////////////////////////////////
s1 = ((s1 * coordinate1.sign) * (p1.fold2(filter) + filter.linlin(0,1,1,0)));
s2 = ((s2 * coordinate2.sign) * (p2.fold2(filter) + filter.linlin(0,1,1,0)));
s3 = ((s3 * coordinate3.sign) * (p3.fold2(filter) + filter.linlin(0,1,1,0)));
s4 = ((s4 * coordinate4.sign) * (p4.fold2(filter) + filter.linlin(0,1,1,0)));
//////////////////////////////////////////////////
s1 = LeakDC.ar(s1 * current);
s2 = LeakDC.ar(s2 * current);
s3 = LeakDC.ar(s3 * current);
s4 = LeakDC.ar(s4 * current);
//////////////////////////////////////////////////////E
sigx = LeakDC.ar((s1 * x1) + (s2 * x2) + (s3 * x3) + (s4 * x4));  ///x of mass
sigy = LeakDC.ar((s1 * y1) + (s2 * y2) + (s3 * y3) + (s4 * y4));  ///y of mass
sigz = LeakDC.ar((s1 * z1) + (s2 * z2) + (s3 *z3) + (s4 * z4)) ; //z of mass towards collapse and emit e
/////////////////////////////////////////////////////
sigx = LPF.ar(HPF.ar(sigx.fold2(bound), 110), 17000);
sigy = LPF.ar(HPF.ar(sigy.fold2(bound), 110), 17000);
sigz = LPF.ar(HPF.ar(sigz.fold2(bound), 110), 17000);
/////////////////////////////////////////////////////
pulsor_x = LPF.ar(HPF.ar(pulsor_x.fold2(bound), 55), 17000);
pulsor_y = LPF.ar(HPF.ar(pulsor_y.fold2(bound), 55), 17000);
////////////////////////////////////////////////////////R
mixl = [LeakDC.ar(sigx.fold2(limit)), LeakDC.ar(pulsor_x)];
mixr = [LeakDC.ar(sigy.fold2(limit)), LeakDC.ar(pulsor_y)];
///////////////////////////////////////////////////////mix=[mixl,mixr];
Out.ar(0,LeakDC.ar(Mix.ar(mixl) ,mul:env));
Out.ar(1,LeakDC.ar(Mix.ar(mixr) ,mul:env));
Out.ar(0,Pan2.ar(LeakDC.ar(sigz).fold2(limit), pos:my, level:env));

return = return +1;
}
}).add;
);
0.1.wait;
//////~sdf=Synth.new(\auto_sdf);
(
///event stream pattern definition
~ton = 0;
~m = 1;
~n = 2;
~pulsrate = 1;
~space = 0.25pi;
~rate_r = 1;
~rate_l = 1;
~spin_r = 0.501pi;
~spin_l = 0.499pi;

~gain_r = 0.25;
~gain_l = 0.14;

~resonance_r = 0.1;
~resonance_l = 0.3;

~decay_r = 5;
~decay_l = 5;

~limit_distortion_r = 0.6;
~limit_distortion_l = 0.5;

~perc_tone_r = 2;
~perc_tone_l = 4;
~filter_r = 0.00001;
~filter_l = 0.00001;

~tempo = 1;    ///low value is fast
~dif_l =0.99;
~dif_pulse = 4;
~radia =1;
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
		\n,Pfunc{~n}, \perc,Pfunc{~perc_tone_r},  \filter,Pfunc{~filter_r},  \radia,Pfunc{~radia},
))
);
(
~eventL = Pdef(\auto_pdf2,
//Pmono(\auto_sdf,
Pbind(\instrument, \auto_sdf,
		\dur,Pfunc{~rate_l},
		//\ton,Pseq([17.neg, 14.neg, 10.neg],inf), //octave lower
	//	\ton,Pseq([17.neg, 10.neg],inf), //octave lower
	    \ton,Pseq([5.neg, 2],inf),
	//	\ton,Pseq([10.neg, 5.neg, 2.neg, 2, 2.neg, 5.neg],inf),
	//	\ton,Pseq([5.neg, 2.neg, 2],inf),///triplet
		\angle,Pfunc{~spin_l},  \pulserate,Pfunc{~pulsrate}, \decay,Pfunc{~decay_l},  \gain,Pfunc{~gain_l},
		\rez,Pfunc{~resonance_l},  \limit,Pfunc{~limit_distortion_l},  \space,Pfunc{~space},  \m,Pfunc{~m},
		\n,Pfunc{~n}, \perc,Pfunc{~perc_tone_l},  \filter,Pfunc{~filter_l}, \radia,Pfunc{~radia},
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
angle_r = (0.5pi + 0.001pi.rand2);
angle_l =  (0.5pi + 0.001pi.rand2);
~spin_r = angle_r;
~spin_l = angle_l;
(1/16).wait;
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





//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);

/*(
////for pmono usage___event gate cycle on streamline
//////scheduling
~crate = 2pi;
~rate = (~crate / 24);
~seq = Pseq([~rate,~rate],inf).asStream;
~prate = (~crate / 2);

////event cycle routine
((
~stream_e = Routine({loop{
~ton=~tseq.next;
~crate.wait;
}});
)
~stream_e.play;
~stream_e.pause;
~stream_e.stop;
))*/






