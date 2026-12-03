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
s.boot;
)

s.scope; s.meter; s.freqscope; s.makeGui(w);

(
Buffer.freeAll;
~c1=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:0);
~c2=Buffer.readChannel(s,"C:/Users/ptat9/Music/free.mp3",channels:1);
);



/*(////mouse example
{
var rate=1;

Out.ar(0,PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate),
	trigger: Impulse.kr(MouseY.kr(1, 16, 2)), startPos:MouseX.kr(0, BufFrames.kr(~c1.bufnum)),loop:1));

Out.ar(1,PlayBuf.ar(1,~c2.bufnum,(BufRateScale.kr(~c2.bufnum) * rate),
	trigger: Impulse.kr(MouseY.kr(1, 16, 2)), startPos:MouseX.kr(0, BufFrames.kr(~c2.bufnum)),loop:1))
}.play;
)*/

(
~stream=(44100/2048/16);
(
SynthDef(\sampl1, {
arg rate=1, pos1=0, pos2=0, trig=1, gain=1, theta=1, release=0.5;
var buffer, buffer1, env, drive=1, repeat=1, control, attack, decay;

control = exp(Complex(0,1)*theta);
attack = (control.real * release);
decay = (control.imag * release);

env= EnvGen.ar(Env.perc(attack, decay, level:gain, curve:4.neg), gate:1, doneAction:2);

/////for file buffer
buffer = (PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig.clip2(16)), startPos: pos1, loop:repeat));
buffer1 = (PlayBuf.ar(1,~c2.bufnum,(BufRateScale.kr(~c2.bufnum) * rate), trigger: Impulse.kr(trig.clip2(16)), startPos: pos2, loop:repeat));

Out.ar(0,Pan2.ar(buffer.fold2(drive), 1, env));
Out.ar(0,Pan2.ar(buffer1.fold2(drive),1.neg, env));
}).add
);
(
SynthDef(\sampl2, {
arg rate=1, pos1=0, pos2=0, trig=1, gain=1, theta=1, release=0.5;
var buffer, buffer1, env, drive=1, repeat=1, control, attack, decay;

control = exp(Complex(0,1)*theta);
attack = (control.real * release);
decay = (control.imag * release);

env= EnvGen.ar(Env.perc(attack, decay, level:gain, curve:4.neg), gate:1, doneAction:2);

/////for file buffer
buffer = (PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig.clip2(16)), startPos: pos1, loop:repeat));
buffer1 = (PlayBuf.ar(1,~c2.bufnum,(BufRateScale.kr(~c2.bufnum) * rate), trigger: Impulse.kr(trig.clip2(16)), startPos: pos2, loop:repeat));

Out.ar(0,Pan2.ar(buffer.fold2(drive), 1, env));
Out.ar(0,Pan2.ar(buffer1.fold2(drive),1.neg, env));
}).add
);
(
SynthDef(\sampl3, {
arg rate=1, pos1=0, pos2=0, trig=1, gain=1, theta=1, release=0.5;
var buffer, buffer1, env, drive=1, repeat=1, control, attack, decay;

control = exp(Complex(0,1)*theta);
attack = (control.real * release);
decay = (control.imag * release);

env= EnvGen.ar(Env.perc(attack, decay, level:gain, curve:4.neg), gate:1, doneAction:2);

/////for file buffer
buffer = (PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * rate), trigger: Impulse.kr(trig.clip2(16)), startPos: pos1, loop:repeat));
buffer1 = (PlayBuf.ar(1,~c2.bufnum,(BufRateScale.kr(~c2.bufnum) * rate), trigger: Impulse.kr(trig.clip2(16)), startPos: pos2, loop:repeat));

Out.ar(0,Pan2.ar(buffer.fold2(drive), 1, env));
Out.ar(0,Pan2.ar(buffer1.fold2(drive),1.neg, env));
}).add
))



(~s1= Pseq([1,0],inf).asStream;~s2= Pseq([1,0],inf).asStream;~s3= Pseq([1,0],inf).asStream;
~p1=1;~p2=1;~p3=1;~p4=1;
~p11=1;~p22=1;~p33=1;~p44=1;
~p111=1;~p222=1;~p333=1;~p444=1;
~rate=1;~trig=1;~pos1=0;~pos2=0;~theta=0pi;~gain=1;~release=0.5;
~trig1=1;~pos11=0;~pos12=0;~theta1=0pi;~gain1=1;
~trig2=1;~pos21=0;~pos22=0;~theta2=0pi;~gain2=1;
MIDIClient.init;  MIDIIn.connect;
//MIDIFunc.trace(true);

(MIDIdef.cc(\knob0, {|val, num, chan|
var rate, state;
state = val.linlin(0, 127, (992*3).neg, (992*3));
rate = 2.pow(state/992);
rate.postln;
~rate = rate}, 0));


(MIDIdef.cc(\knob1, {|val, num, chan|
var trig, state;
state = val.linlin(0, 127, (992*7).neg, (992*5));
trig = (2.pow(state/992) * ~stream);
trig.postln;
~trig = trig}, 1));

(MIDIdef.cc(\knob2, {|val, num, chan|
var pos1,pos2;
pos1 = val.linlin(0, 127, 0, ~c1.numFrames);
pos2 = val.linlin(0, 127, 0, ~c2.numFrames);
[pos1,pos2].postln;
~pos1 = pos1; ~pos2=pos2}, 2));

(MIDIdef.cc(\knob3, {|val, num, chan|
var angle, state;
angle = val.linlin(0, 127, 0,0.5pi);
angle.postln;
~theta = angle}, 3));

(MIDIdef.cc(\knob4, {|val, num, chan|
var gain, state;
state = val.linlin(0, 127, (992*5).neg, (992*4));
gain = 2.pow(state/992);
gain.postln;
~gain=gain}, 4));


(MIDIdef.cc(\knob5, {|val, num, chan|
var trig, state;
state = val.linlin(0, 127, (992*7).neg, (992*5));
trig = (2.pow(state/992) * ~stream);
trig.postln;
~trig1 = trig}, 5));

(MIDIdef.cc(\knob6, {|val, num, chan|
var pos1,pos2;
pos1 = val.linlin(0, 127, 0, ~c1.numFrames);
pos2 = val.linlin(0, 127, 0, ~c2.numFrames);
[pos1,pos2].postln;
~pos11 = pos1; ~pos12=pos2}, 6));

(MIDIdef.cc(\knob7, {|val, num, chan|
var angle, state;
angle = val.linlin(0, 127, 0,0.5pi);
angle.postln;
~theta1 = angle}, 7));

(MIDIdef.cc(\knob8, {|val, num, chan|
var gain, state;
state = val.linlin(0, 127, (992*5).neg, (992*4));
gain = 2.pow(state/992);
gain.postln;
~gain1=gain}, 8));


(MIDIdef.cc(\knob9, {|val, num, chan|
var trig, state;
state = val.linlin(0, 127, (992*7).neg, (992*5));
trig = (2.pow(state/992) * ~stream);
trig.postln;
~trig2 = trig}, 9));

(MIDIdef.cc(\knob10, {|val, num, chan|
var pos1,pos2;
pos1 = val.linlin(0, 127, 0, ~c1.numFrames);
pos2 = val.linlin(0, 127, 0, ~c2.numFrames);
[pos1,pos2].postln;
~pos21 = pos1; ~pos22=pos2}, 10));

(MIDIdef.cc(\knob11, {|val, num, chan|
var angle, state;
angle = val.linlin(0, 127, 0,0.5pi);
angle.postln;
~theta2 = angle}, 11));

(MIDIdef.cc(\knob12, {|val, num, chan|
var gain, state;
state = val.linlin(0, 127, (992*5).neg, (992*4));
gain = 2.pow(state/992);
gain.postln;
~gain2=gain}, 12));

(MIDIdef.cc(\knob13, {|val, num, chan|
var decay, state;
state = val.linlin(0, 127, (992*2).neg, (992*2));
decay = 2.pow(state/992);
decay.postln;
~release=decay}, 13));

~notes = Array.newClear(128);
(MIDIdef.noteOn(\pad0, {|vel, nn, chan, src, key|
var ton,g1,g2,g3,s1,s2,s3;
ton = (nn - 80);
g1=~s1.next;
g2=~s2.next;
g3=~s3.next;
//ton.postln;
s1=Synth.new(\sampl1, [\rate,~rate, \trig,~trig, \pos1,~pos1, \pos2,~pos2, \theta, ~theta, \gain,(~gain*g1), \release,~release]);
s2=Synth.new(\sampl2, [\rate,~rate, \trig,~trig1, \pos1,~pos11, \pos2,~pos12, \theta, ~theta1, \gain,(~gain*g2), \release,~release]);
s3=Synth.new(\sampl3, [\rate,~rate, \trig,~trig2, \pos1,~pos21, \pos2,~pos22, \theta, ~theta2, \gain,(~gain*g3), \release,~release]);
}));


(MIDIdef.cc(\pad17, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=0);
Synth.new(\sampl1, [\rate,~rate, \trig,~trig, \pos1,~pos1, \pos2,~pos2, \theta, ~theta, \gain,~gain, \release,~release]);
}, 17));


(MIDIdef.cc(\pad18, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=1);
Synth.new(\sampl2, [\rate,~rate, \trig,~trig1, \pos1,~pos11, \pos2,~pos12, \theta, ~theta1, \gain,~gain1, \release,~release]);
}, 18));


(MIDIdef.cc(\pad19, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=2);
Synth.new(\sampl3, [\rate,~rate, \trig,~trig2, \pos1,~pos21, \pos2,~pos22, \theta, ~theta2, \gain,~gain2, \release,~release]);
}, 25));


(MIDIdef.cc(\pad20, {|val, num, chan, sec|
var ton, gate;
if(val > 0, ton=1);
Synth.new(\sampl3, [\rate,~rate, \trig,~trig2, \pos1,~pos21, \pos2,~pos22, \theta, ~theta2, \gain,~gain2, \release,~release]);
}, 26));


(MIDIdef.cc(\pad21, {|val, num, chan, sec|
var ton, r1;
~p1=val.clip(0,1);
r1= [~p1,~p2,~p3,~p4].postln;
~s1= Pseq(r1,inf).asStream;
}, 19));

(MIDIdef.cc(\pad22, {|val, num, chan, sec|
var ton, r1;
~p2=val.clip(0,1);
r1= [~p1,~p2,~p3,~p4].postln;
~s1= Pseq(r1,inf).asStream;
}, 20));

(MIDIdef.cc(\pad23, {|val, num, chan, sec|
var ton, r1;
~p3=val.clip(0,1);
r1= [~p1,~p2,~p3,~p4].postln;
~s1= Pseq(r1,inf).asStream;
}, 27));

(MIDIdef.cc(\pad24, {|val, num, chan, sec|
var ton, r1;
~p4=val.clip(0,1);
r1= [~p1,~p2,~p3,~p4].postln;
~s1= Pseq(r1,inf).asStream;
}, 28));



(MIDIdef.cc(\pad25, {|val, num, chan, sec|
var ton, r1;
~p11=val.clip(0,1);
r1= [~p11,~p22,~p33,~p44].postln;
~s2= Pseq(r1,inf).asStream;
}, 21));

(MIDIdef.cc(\pad26, {|val, num, chan, sec|
var ton, r1;
~p22=val.clip(0,1);
r1= [~p11,~p22,~p33,~p44].postln;
~s2= Pseq(r1,inf).asStream;
}, 22));

(MIDIdef.cc(\pad27, {|val, num, chan, sec|
var ton, r1;
~p33=val.clip(0,1);
r1= [~p11,~p22,~p33,~p44].postln;
~s2= Pseq(r1,inf).asStream;
}, 29));

(MIDIdef.cc(\pad28, {|val, num, chan, sec|
var ton, r1;
~p44=val.clip(0,1);
r1= [~p11,~p22,~p33,~p44].postln;
~s2= Pseq(r1,inf).asStream;
}, 30));



(MIDIdef.cc(\pad29, {|val, num, chan, sec|
var ton, r1;
~p111=val.clip(0,1);
r1= [~p111,~p222,~p333,~p444].postln;
~s3= Pseq(r1,inf).asStream;
}, 23));

(MIDIdef.cc(\pad30, {|val, num, chan, sec|
var ton, r1;
~p222=val.clip(0,1);
r1= [~p111,~p222,~p333,~p444].postln;
~s3= Pseq(r1,inf).asStream;
}, 24));

(MIDIdef.cc(\pad31, {|val, num, chan, sec|
var ton, r1;
~p333=val.clip(0,1);
r1= [~p111,~p222,~p333,~p444].postln;
~s3= Pseq(r1,inf).asStream;
}, 31));

(MIDIdef.cc(\pad32, {|val, num, chan, sec|
var ton, r1;
~p444=val.clip(0,1);
r1= [~p111,~p222,~p333,~p444].postln;
~s3= Pseq(r1,inf).asStream;
}, 32));

)



/*(/////freeze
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
