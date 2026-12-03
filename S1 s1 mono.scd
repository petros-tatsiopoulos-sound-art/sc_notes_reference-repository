
(
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////server////////////////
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
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////Boot////////////////
(
s.waitForBoot{
///////////////////////////////////////windows
s.scope; s.meter; s.freqscope; s.makeGui(w);
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////Task////////////////
(
Tdef(\s1, {
(
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////polytope face destribution definitions////////////////////
(~gold = (2pi - (2pi / ((1 + 5.sqrt) / 2))); ~silver = (2pi - (2pi / ((1 + 2.sqrt))))));

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////oscillator wavetable////////////////
///////////////////////exp temperament method ({var steps = 256;~nVals = steps.collect { |i| i.linexp(0, steps-1, 1, 64)};~nVals;}.value);
(~n=1.neg;~array=56.collect{~n=~n+1;2.pow(~n/56)};
~bufferSize = 2048*4;
~signalSize = 1024*4);
(~nr=1.neg;~arrayr=496.collect{~nr=~nr+1;2.pow(~nr/992)};
~bufferSizer = 2048*8;
~signalSizer = 1024*8);

///////////////////////////////////////////////////////////////////////symmetric////////////////
Buffer.freeAll;
( ~wp= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0.5pi];
signal=Signal.sineFill(~signalSize,~array,ph);
wt = signal.asWavetable;
~wp.loadCollection(wt);
////////// signal.plot;
}.value;
);0.01.wait;
( ~w= Buffer.alloc(s,~bufferSizer);
{var signal, wt, ph=[0pi];
signal=Signal.sineFill(~signalSizer,~arrayr,ph);
wt = signal.asWavetable;
~w.loadCollection(wt);
// signal.plot;
}.value;
);0.01.wait;


////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////polytope simplex////////////////
(~dvtn = 0.01pi.rand2;  ~polytope = 3;
//~dvtn =0;
~theta=[45.degrad+~dvtn.rand2, 45.neg.degrad+~dvtn.rand2,
			135.degrad+~dvtn.rand2, 135.neg.degrad+~dvtn.rand2 ,
			~dvtn*pi];
~phi=[35.26439.degrad+~dvtn.rand2, 35.26439.neg.degrad+~dvtn.rand2,
		35.26439.neg.degrad+~dvtn.rand2, 35.26439.degrad+~dvtn.rand2,
			~dvtn*0.5pi]);
0.001.wait;

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////cynth func def////////////////
(
SynthDef(\auto_sdf, {
arg   revm=0.3, revr=1, ton=0, gain=0.25, angle=0, decay=3, limit=2.sqrt,space=0.5pi, m=1, n=1, lyra=1,
			radia=1, fund=440, level=1,  shaper=0.01, expansion=2, pulse_spread=0.01, filter=1;
var thundermouse;
var sigx=0, sigy=0, sigz=0, polytope=~polytope, cv_temp=16256, lf=55, pulse=0, return=0, current=0, amount=3;
var  sig, ph, amp, theta, phi, revma, tone, currentph, wave, pulseph;
var az, el, x, y, z, temper, klang, env, bound, control, freq, fundamental, pulsor_x, pulsor_y, rz, mod;
var  mixl, mixr, mx, my, mix, pulsor_z, tx, ty ,tz, propagation, set, bell;
///////////////////////////////////////////////////////////////////////////////////////////////////////////////control tuning////////////////
fundamental=(fund);
bound = ([1, 1, 1].normalizeSum.sqrt * expansion).[0];
klang =  2.pow(ton  / 12);
freq = (fundamental * klang);

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////modulator////////////////
//mod = (space + LFSaw.ar(fund, mul:angle));////theta lfo
mod = angle;
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////tensor////////////////
control = exp(Complex(0,1)*mod);
mx = control.real;  my = control.imag;
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////IGNITION////////////////
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////envelope////////////////
bell = Osc.ar(~wp.bufnum, (decay * 2 ).reciprocal, mul:1);
env = (bell + EnvGen.ar(Env.perc(0.01, decay, level:(lyra * level), curve:4.neg), doneAction:2));
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////iteration////////////////////
polytope.do{
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////spherical///////////////////
theta = ~theta.[return];
phi = ~phi.[return];
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
az = (mx * theta).wrap2(pi).clip2(space);
el = (my * phi).wrap2(0.5pi).clip2((space / 2));
////////////////////////////////////////////////////////////////////////////////////////////////
rz = ((n * sin(el)) * sin(n * el));
////////////////////////////////////////////////////////////////////////////////////////////////
//set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
//		((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) + (Complex(rz,rz).rho));
////////////////////////////////////////////////////////////////////////////////////////////////
x = ((cos(az) * cos(el)) * (Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho));
y = ((sin(az) * cos(el)) * (Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho));
z = ((sin(el)) * (Complex(sin(el*n),sin(el*n)).rho));
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////temperament////////////////////
tx = 2.pow((x * (cv_temp - radia)).round(1) / cv_temp);
ty = 2.pow((y * (cv_temp - radia)).round(1) / cv_temp);
tz = 2.pow((rz * (cv_temp - radia)).round(1) / cv_temp);
temper = (tx * ty * tz);
tone = (freq * temper);
amp = ( klang.reciprocal / temper)	;
propagation = (x+y+z);
ph = (pi  * temper);
currentph = ph;
pulseph = ph;
currentph = (currentph + (pi / polytope));
//currentph = (currentph + ~gold);
pulseph = (pulseph + (pi / polytope));
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////TOR////////////////////
////////////////////pulse current////////////////////
current = (current + (Osc.ar(~w.bufnum,tone*3 , phase:currentph, mul: amp)));
amount.do{
pulseph	 =(pulseph + (pi / amount));
pulse = (pulse + (Osc.ar(~w.bufnum,tone, phase:pulseph, mul:amp).fold2(shaper)));
};
///////////////////////////////////////////////////////////////signal
wave = BPF.ar(pulse, tone, filter, filter.sqrt.reciprocal * shaper.sqrt.reciprocal);
revma = (current.fold2(pulse_spread) + 0.5);
sig = ((revma * gain) * wave);
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////ENGINE////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////ambisonic bell	///////////////////////////////
sigx = (sigx + LeakDC.ar((sig * x)));  /////////////////////x of sonic mass
sigy = (sigy + LeakDC.ar((sig * y)));    ///////////////////y of soinc mass
sigz = (sigz + LeakDC.ar((sig * z)));   //////////////////////z of soonic mass at energy emit
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////end of iter
return = return +1;
};
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////REVMA////////////////////
//Out.ar(0,Pan2.ar(LeakDC.ar(sigx.fold2(bound) ,mul:(sigz.abs.fold2(0.1*bound)+propagation)).fold2(limit), pos:rz, level:env));
//Out.ar(0,Pan2.ar(LeakDC.ar(sigy.fold2(bound) ,mul:(sigz.abs.fold2(0.1*bound)+propagation)).fold2(limit), pos:rz, level:env));
Out.ar(0, HPF.ar(LeakDC.ar(sigx.fold2(bound) ,mul:env*(sigz.abs.fold2(0.1*bound)+propagation)).fold2(limit),110));
Out.ar(1, HPF.ar(LeakDC.ar(sigy.fold2(bound) ,mul:env*(sigz.abs.fold2(0.1*bound)+propagation)).fold2(limit),110));

					/////incorporate simplex panner
////////////////////////////////////////////////////////////////////////////////////////////////////////output Lx, Ry, ZdifuseLR, PercdifuseLR//////////////////
//Out.ar(0,LeakDC.ar(sigx.fold2(bound) ,mul:env).fold2(limit));
//Out.ar(1,LeakDC.ar(sigy.fold2(bound) ,mul:env).fold2(limit));
//Out.ar(0,Pan2.ar(LeakDC.ar(sigz.fold2(bound), mul:propagation).fold2(limit), pos:rz, level:env));
///////end of synth definition////////////////////////////////////
}).add;
);
 0.1.wait;

////////////////////////////////////////////////////////////////////////////////////////////////////////percussion definition////////////////////////////////////
/*(
SynthDef(\perc, {
arg gain=0.25, angle=0, decay=3, limit=2.sqrt, perc=4, perc_level=1, filter=1, space=pi, m=1, n=1,dif=1, fund=1,pr1,pr2,pr3;
var pulseband, pulseamp,control,mx,my,pulsor_x,pulsor_y,pulsor_z;
var env,az,el, x,y,z, theta,phi, polytope=0, rate=(44100/2048/8);

pulseband = (fund / perc);
pulseamp = perc_level;
control = exp(Complex(0,1)*angle);
mx = control.real;  my = control.imag;
theta = ~theta.[polytope];
phi = ~phi.[polytope];
az = (mx * theta).wrap2(pi);
el = (my * phi).wrap2(0.5pi);
x = (cos(m * az) * cos(n * el));
y = (sin(m * az) * cos(n*el));
z = (sin(n * el));

env= EnvGen.ar(Env.perc(0.01, 1, level:(1 * perc_level), curve:4.neg),gate: 1, doneAction:2);
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////percusive pulse////////////////
pulsor_x=BPF.ar(Osc.ar(~wp.bufnum, rate*dif , phase:0, mul:pulseamp*pr1), (1* pulseband),filter, filter.sqrt.reciprocal);
pulsor_y=BPF.ar(Osc.ar(~wp.bufnum, rate*dif, phase:0.5pi, mul:pulseamp*pr2), (1* pulseband),filter, filter.sqrt.reciprocal);
pulsor_z=Osc.ar(~wp.bufnum, rate*dif, phase:z*pi, mul:pulseamp*pr3);

Out.ar(0,Pan2.ar(HPF.ar(LeakDC.ar(pulsor_x.fold2(limit), mul:x), pos:0, level:env),110));
Out.ar(0,Pan2.ar(HPF.ar(LeakDC.ar(pulsor_y.fold2(limit), mul:y), pos:0, level:env),110));
Out.ar(0,Pan2.ar(HPF.ar(LeakDC.ar(pulsor_z.fold2(limit), mul:z), pos:0, level:env),110));
}).add;
)*/
//////////////////////////////////////////////////////////////////////////////////////////////////////
// 0.1.wait;

(
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////event stream arguments////////////////////
///////////////////////////////////////////////////////////////////////////spat///////////////////////////////////////////////
~stream=(44100/512);////for wave set 1024
~rate_r = 1;~rate_l = 1;~spin_r = 0pi;~spin_l = 0pi;~gate=1;///////////////////////////////////var
~pulsrate_r=~rate_r;~pulsrate_l=~rate_l;~ton=0;///////////////////////////////////var
//~revm = 0.8;~revr = 1;  //////////////////////////////////////////////////////////////////////////reverb
//~pan = 512;  //////////////////////////////////////////////////////////////////////////current pan wrap
~space = 0.5pi;  //////////////////////////////////////////////////////////////////////////spin wrap
~ofset = 0.01pi;  //////////////////////////////////////////////////////////////////////////spin osc
~angle_r = 0.5pi;  //////////////////////////////////////////////////////////////////////////spin agnle/////tune
~angle_l = 0.5pi;  //////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////tonal////////////////////////////////////////////////
~fund = ((~stream *2) * (9/8));    ///////tune//////////////////////////////////////////////////////////////////////////fundamental
~radia = (496*2);  ////////////////////////////////////////////////////////////////////////// tone diviance
~m = 1;  ////////////////////////////////////////////////////////////////////////// theta harmonic
~n = 1;  //////////////////////////////////////////////////////////////////////////phi harmonic
~perc_tone_r = 1;  //////////////////////////////////////////////////////////////////////////tomx tone
~perc_tone_l = ~perc_tone_r * 2;   ///////tune//////////////////////////////////////////////////////////////////////////tomy tone

///////////////////////////////////////////////////////////////////////////////amp///////////////////////////////////////////
~gain_r = 0.75;  //////////////////////////////////////////////////////////////////////////gainright
~gain_l = 0.5;  //////////////////////////////////////////////////////////////////////////gainleft
~level =1;  //////////////////////////////////////////////////////////////////////////gain
~perc_level = 1;  //////////////////////////////////////////////////////////////////////////tom gain
///////////////////////////////////////////////////////////////folds///////////////////////////////////////////////////////////
~limit_distortion = 2.sqrt;    ///////tune//////////////////////////////////////////////////////////////////////////fold limiter
~expansion = 0.5;  //////////////////////////////////////////////////////////////////////////spat fold all
~pulse_spread_r = 1;  //////////////////////////////////////////////////////////////////////////current widthlright
~pulse_spread_l = 1;  //////////////////////////////////////////////////////////////////////////current widthleft
~shaper = 0.001;  //////////////////////////////////////////////////////////////////////////waveshaperfold
~filter_r = 0.01;  //////////////////////////////////////////////////////////////////////////osc resonanceright
~filter_l= 0.01;  //////////////////////////////////////////////////////////////////////////osc resoananceleft

///////////////////////////////////////////////////////////////env///////////////////////////////////////////////////////////
~decay_r = 2;  //////////////////////////////////////////////////////////////////////////env all decayright
~decay_l = 2;  //////////////////////////////////////////////////////////////////////////env all decayleft
~pres=1;
///////////////////////////////////////////////////////////////tempral//////////////////////////////////////////////////////////
~tempo = (~stream/1024);    ///////////////low value is fast////////////////////tempo all
~dif_l =1;        ///////////////////////////////////////////////////////////////////tempo diviance left
~dif_pulse_r = 2;  ///////tune//////////////////////////////////////////////////////////////////////////tempo diviance tomx
~dif_pulse_l = 4;	/////////////////////////////////////////////////////////////////////////tempo diviance tomy
);
//////////////////////test
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,~ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////stream routine////////////////////
(
~stream_e = Routine({loop{
~spin_r = (~angle_r + ~ofset.rand2);
~spin_l = (~angle_l + ~ofset.rand2);
~pulsrate_r = ~rate_r;
~pulsrate_l = ~rate_l;
(~stream/1024).wait;
}});
~stream_e.play
);

//////////////////////////////////////////////////////////////////////////////////////////////////sequncer envent stream patterns
///[1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/2]
~tseq_r = Pseq([1,0,1,1,0,1,1,0,1,1,0,1,1,0,1,1,0,1,1,0,1,1,0,1,0],inf).asStream;
~tseq_r = Pseq([1,1],inf).asStream;
~tseq_l = Pseq([1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,1,1,1,1,1],inf).asStream;
////////percusion
/*~a1=  Pseq([1,1,1,0],inf).asStream;
~a2=  Pseq([0,1,0,1],inf).asStream;
~a3=  Pseq([1,0,0,1],inf).asStream;*/

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////MIDI////////////////////////////////////////
(MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);

(MIDIdef.cc(\knob0, {|val, num, chan|
var hz, state;
state = val.linlin(0, 127, 0, (992*4));
hz = 2.pow(state/992);
hz.postln;
~fund = (~stream * hz)}, 0));

(MIDIdef.cc(\knob1, {|val, num, chan|
var div;
div = val.linlin(0, 127, 0.5, 4).round(0.0001);
div.postln;
~dif_l = div}, 1));

(MIDIdef.cc(\knob2, {|val, num, chan|
var decay, theta;
theta = val.linlin(0, 127, 0, 0.5pi);
decay = exp(Complex(0,1) * theta);
theta.postln;
~decay_r = ((decay.real * 8) + 0.1);
~decay_l = ((decay.imag * 8) + 0.1)}, 2));

(MIDIdef.cc(\knob3, {|val, num, chan|
var gain, theta;
theta = val.linlin(0, 127, 0, 0.5pi);
gain = exp(Complex(0,1) * theta);
theta.postln;
~gain_r = ((gain.real * 1) + 0.0001);
~gain_l = ((gain.imag * 1) + 0.0001)}, 3));

(MIDIdef.cc(\knob4, {|val, num, chan|
var level,state;
level = val.linlin(0, 127, (16256*8).neg, (16256*4));
state = 2.pow(level/16256);
state.postln;
~level = state}, 4));

(MIDIdef.cc(\knob5, {|val, num, chan|
var tone;
tone = val.linlin(0, 127, 0, 16255).round(1).asInteger;
tone.postln;
~radia = tone}, 5));

(MIDIdef.cc(\knob6, {|val, num, chan|
var thetac;
thetac = val.linlin(0, 127, pi.neg, pi);
thetac.postln;
~angle_r = thetac;
~angle_l = thetac}, 6));

(MIDIdef.cc(\knob7, {|val, num, chan|
var harm;
harm = val.linlin(0, 127, 0, 5).round(1).asInteger;
harm.postln;
~m = harm;
~n = (harm + 1)}, 7));

(MIDIdef.cc(\knob8, {|val, num, chan|
var spat;
spat = val.linlin(0, 127, 0.001pi, pi);
spat.postln;
~space = spat}, 8));

(MIDIdef.cc(\knob9, {|val, num, chan|
var limit,state;
limit = val.linlin(0, 127, (16256*5).neg, (16256*2));
state = 2.pow(limit/16256);
state.postln;
~limit_distortion = state}, 9));

(MIDIdef.cc(\knob10, {|val, num, chan|
var drive,state;
drive = val.linlin(0, 127, (16256*6).neg, (16256*1));
state = 	2.pow(drive/16256);
state.postln;
~expansion = state}, 10));

(MIDIdef.cc(\knob11, {|val, num, chan|
var shape,state;
shape = val.linlin(0, 127, (16256*8).neg, (16256*0));
state = 	2.pow(shape/16256);
state.postln;
~shaper = state}, 11));

(MIDIdef.cc(\knob12, {|val, num, chan|
var res,state;
res = val.linlin(0, 127, (16256*8).neg, (16256*3));
state = 	2.pow(res/16256);
state.postln;
~filter_r = state;
~filter_l = state}, 12));


(MIDIdef.cc(\knob13, {|val, num, chan|
var dcn,state;
dcn = val.linlin(0, 127, (16256*8).neg, (16256*0));
state = 	2.pow(dcn/16256);
state.postln;
~pulse_spread_r = state;
~pulse_spread_l = state}, 13));

(MIDIdef.cc(\knob14, {|val, num, chan|
var tempo;
tempo = val.linlin(0, 127, 0.125, 8).round(0.125);
tempo.postln;
~dif_pulse_r = tempo;
~dif_pulse_l = tempo* 2}, 14));

(MIDIdef.cc(\knob15, {|val, num, chan|
var tone,state;
tone = val.linlin(0, 127, (16256*3).neg, (16256*2));
state = 	2.pow(tone/16256);
state.postln;
~perc_tone_r = state;
~perc_tone_l = (~perc_tone_r * 2)}, 15));


(MIDIdef.cc(\knob16, {|val, num, chan|
var level,state;
level = val.linlin(0, 127,0.001, 5);
level.postln;
~perc_level = level}, 16));

(MIDIdef.noteOn(\pad0, {|vel, nn, chan, src, key|
var ton, gate_r, gate_l, a1, a2 ,a3;
ton = (nn - 80);
gate_r=~tseq_r.next;
gate_l=~tseq_l.next;
a1=~a1.next;
a2=~a2.next;
a3=~a3.next;
//ton.postln;
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion, \lyra,gate_r,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
/*Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_l,\angle,~spin_l, \decay,~decay_l, \limit,~limit_distortion, \lyra,gate_l,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_l, \filter,~filter_l]);*/
////set trig on gain
//Synth.new(\perc, [\space,~space, \m,~m, \n,~n, \perc_level,~perc_level, \filter,~filter_r, \dif,~dif_pulse_r, \pr1,a1, \pr2,a2, \pr3,a3,
//\angle,~angle_r, \decay,~decay_r, \limit,~limit_distortion, \fund,~fund, \level,~level, \difpulse,~dif_pulse_r]);
}));


(MIDIdef.cc(\pad17, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=0);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 17));


(MIDIdef.cc(\pad18, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=1);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 18));


(MIDIdef.cc(\pad19, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=2);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 19));


(MIDIdef.cc(\pad20, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=3);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 20));


(MIDIdef.cc(\pad21, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=4);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 21));


(MIDIdef.cc(\pad22, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=5);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 22));


(MIDIdef.cc(\pad23, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=6);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 23));


(MIDIdef.cc(\pad24, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=7);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 24));


(MIDIdef.cc(\pad25, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=8);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 25));


(MIDIdef.cc(\pad26, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=9);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 26));


(MIDIdef.cc(\pad27, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=10);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 27));


(MIDIdef.cc(\pad28, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=11);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 28));


(MIDIdef.cc(\pad29, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=12);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 29));


(MIDIdef.cc(\pad30, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=13);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 30));


(MIDIdef.cc(\pad31, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=14);
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
}, 31));


(MIDIdef.cc(\pad32, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=15);
ton.postln;
Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_r,\angle,~spin_r, \decay,~decay_r, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_r, \filter,~filter_r]);
/*Synth.new(\auto_sdf, [\revm,0.3, \revr,1, \ton,ton,\gain,~gain_l,\angle,~spin_l, \decay,~decay_l, \limit,~limit_distortion,
\space,~space, \m,~m, \n,~n, \radia,~radia, \fund,~fund, \level,~level,\shaper,~shaper, \expansion,~expansion, \pulse_spread,~pulse_spread_l, \filter,~filter_l]);*/
}, 32));
);
});
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////init////////////////////
Tdef(\s1).play);
})

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////pattern settings////////////////////
~eventL.pause;
~eventR.pause;
~eventR.stop;
~eventL.stop;
~stream_s.pause;
~stream_s.stop;
~stream_e.pause;
~stream_e.stop;
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recorder////////////////////
//record duration of buffer file
//s.record(numChannels:2,duration:(60*9)+10);






////////////////////////////////////////////////////////////////////saw current//////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//current = (Saw.ar((fundamental), mul:rect).fold2(odrv / drive)  + (rect+(odrv / drive)));
///////////////////////////////////////////////////////////////output compensation////////////////////////////////////////////////////////////////////////////////////////////////
//////pulsor_x = HPF.ar(pulsor_x.fold2(bound), lf);  pulsor_y = HPF.ar(pulsor_y.fold2(bound), lf);
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////mix
//mixl = [LeakDC.ar(sigx.fold2(bound)), LeakDC.ar(pulsor_x.fold2(bound))];
//mixr = [LeakDC.ar(sigy.fold2(bound)), LeakDC.ar(pulsor_y.fold2(bound))];
//Out.ar(0,LeakDC.ar(Mix.ar(mixl) ,mul:env));
//Out.ar(1,LeakDC.ar(Mix.ar(mixr) ,mul:env));
///////////////////////////////////////////////////////mix=[mixl,mixr];
/////////////////////////////////////////////////////////////////when with freeverb run slow else s crash/// 70%+ crash at tempo 0.5 with l and r pattern, set in balance
//Out.ar(0,LeakDC.ar(FreeVerb.ar(Mix.ar(mixl),mix:(bound), room:2.pow((rx * (cv_temp/2)) / cv_temp)) ,mul:env));
//Out.ar(1,LeakDC.ar(FreeVerb.ar(Mix.ar(mixr),mix:(bound), room:2.pow((ry * (cv_temp/2)) / cv_temp)) ,mul:env));
//Out.ar(0,Pan2.ar(LeakDC.ar(FreeVerb.ar(sigz.fold2(limit),mix:(bound) ,room:2.pow((rz * (cv_temp/2)) / cv_temp))), pos:my, level:env));
///////no reverb and eq synth runs at 20% to 30% at tempo 1, with and tempo 0.75 server close to craasah 95-105%
////////////////////////////these runs are without ouput on percusive pulses
/////not recomended apply externaly or via secondary server or tape
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////signal ouput compensation//////////////////////////////////////////////////////////
//sigx = HPF.ar(sigx, lf);
//sigy = HPF.ar(sigy, lf);
//sigz = HPF.ar(sigz, lf);
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////reverb and mix
//sigx = FreeVerb.ar(HPF.ar(sigx.fold2(bound), lf), mix:revm, room:revr);
//sigy = FreeVerb.ar( HPF.ar(sigy.fold2(bound), lf), mix:revm, room:revr);
//sigz = FreeVerb.ar(HPF.ar(sigz.fold2(bound), lf), mix:revm, room:revr);

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////chords
//\ton, Pseq([2,7,10,10,12,12,10,10,9,7],inf),  ////pentatonic
// \ton, Pseq([5.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2, Rest(1/4), 2, Rest(1/4), 5.neg, 2],inf),
//\ton, Pseq([10.neg, 5.neg, 2.neg, 2, 2.neg, 5.neg],inf), /////////////////////////////////////quatr
//\ton, Pseq([5.neg, 2.neg, 2, 2.neg],inf), ///////////////////////////////////tri loop
//\ton, Pseq([5.neg, 2.neg, 2],inf), ///////////////////////////////////////tri
//\ton, Pseq([5.neg, Rest(1/4), 2.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2.neg, Rest(1/4), 2, Rest(1/4), 5.neg, Rest(1/4), 2.neg, 2],inf),
//\ton, Pseq([5.neg, 2],inf).asStream; ////////////////////////////////di
//\ton, Pseq([17.neg, 10.neg],inf),//////////////lower oct
//\ton, Pseq([17.neg, 14.neg, 10.neg],inf),//////////////lower oct


