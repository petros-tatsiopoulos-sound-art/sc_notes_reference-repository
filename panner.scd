(
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////server////////////////
s.options.memSize=8192*16;
s.options.numWireBufs = 64*4;
s.options.maxNodes = 1024*2;
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////interface////////////////
s.options.numOutputBusChannels=8;
//s.options.numInputBusChannels=2;
//s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL t2");
//ServerOptions.inDevices
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////recording settings////////////////
//s.recChannels=2;
//s.recHeaderFormat="aiff"
//s.recSampleFormat="intemper6"
s.boot;
)

/(
Buffer.freeAll;
~c1=Buffer.readChannel(s,"C:/Users/ptat9/Documents/process.mp3",channels:0);
~c2=Buffer.readChannel(s,"C:/Users/ptat9/Documents/process.mp3",channels:1);
//~c3=Buffer.read(s,"C:/Users/ptat9/Documents/process.mp3");
)//////////////////////////////////////windows
s.scope; s.meter; s.freqscope; s.makeGui(w);
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////def////////////////

(
SynthDef(\pann_def, {
arg pan_angle=0, pan_speed=0.1, level=1, spread=1, m=1, n=1, room=0.1, panmount=1;
var sireborakmouse;
var sigx, sigy, position, flowx, flowy, x, y, z, set, flowz, az, el, rz;
var channel_hat = NamedControl.kr(\out1, [2, 3, 6, 7]);
var channel_tom = NamedControl.kr(\out2, [0, 1, 2, 3, 4, 5]);
var channel_tape = NamedControl.kr(\out3, [0, 1, 2, 3, 4, 5, 6, 7]);
var wrappedOut = { |busArray, signalArray|  [busArray, signalArray].flop.do { |pair| Out.ar(pair[0], pair[1])}};
var panner_1, panner_2, panner_3;


position = exp(Complex(0 ,1) * MouseX.kr(0,2pi));
az = (position.real*pi);
el = (position.imag*0.5pi);
rz = ((n * sin(el)) * sin(n * el));
////////////////////////
set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
		((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) + (Complex(rz,rz).rho));
////////////////////////
x = ((cos(az) * cos(el)) * (Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho));
y = ((sin(az) * cos(el)) * (Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho));
z = ((sin(el)) * (Complex(rz,rz).rho));
////////////////////////
flowx = (2.pow((x * 992) / 992) * pan_speed);
flowy = (2.pow((y * 992) / 992) * pan_speed);
flowz = (2.pow((z * 992) / 992) * pan_speed);

///////////////////////////////////////////////////test
sigx = WhiteNoise.ar(1);
sigy = WhiteNoise.ar(1);
sigx = (1 * PlayBuf.ar(1,~c1.bufnum,(BufRateScale.kr(~c1.bufnum) * 1), startPos: 0, loop:1));
sigy = (1 * PlayBuf.ar(1,~c2.bufnum,(BufRateScale.kr(~c2.bufnum) * 1), startPos: 0, loop:1));
////////////////////////////////////////////////in
//sigx = HPF.ar(LPF.ar(FreeVerb.ar(InFeedback.ar(2), x.wrap2(1).abs, z.wrap2(1).abs), 18000), 110);
//sigy = HPF.ar(LPF.ar(FreeVerb.ar( InFeedback.ar(3), y.wrap2(1).abs, z.wrap2(1).abs), 18000), 110);
//sigx = HPF.ar(LPF.ar(FreeVerb.ar(SoundIn.ar(0), x.wrap2(1).abs, z.wrap2(1).abs), 18000), 110);
//sigy = HPF.ar(LPF.ar(FreeVerb.ar( SoundIn.ar(0), y.wrap2(1).abs, z.wrap2(1).abs), 18000), 110);

//////here an fft difusion could apply with some reverbaration from s2 and shifting the mono in to two sigs for xy on panner
//////or no fft and comment out lateral panning and difuse mono as such on panner to be vector sig to
//////in the sig1 stereo would sufice for xy pan with intermideate render fft or not without external hardware as fx
////////heavy load on server though, if one server is to be applied minimize each code block to keep server stable
////////////////////////////////////pan
panner_1 = PanAz.ar(4, sigx, SinOsc.ar(flowx, (pan_angle + (flowx*pi)), panmount * 1), level:level, width:spread);
panner_2 = PanAz.ar(6, sigy, SinOsc.ar(flowy, (pan_angle + (flowy*pi)), panmount * 1), level:level, width:spread);
panner_3 = PanAz.ar(8, sigy, SinOsc.ar(flowz, (pan_angle + (flowz*0.5pi)), panmount * 1), level:level, width:spread);

////////////////////////////////////////out
wrappedOut.value(out1, LeakDC.ar(panner_1));
wrappedOut.value(out2, LeakDC.ar(panner_2));
wrappedOut.value(out3, LeakDC.ar(panner_2));

}).add;
);
 0.01.wait;
/////////////////////////synth ecaluation//////////////////////////////////////////////////////
(
~pann_def=Synth.new(\pann_def, [\pan_angle, pi.rand2, \pan_speed,0.2, \level, 0.1,
	\spread, 10, \m, 1, \n, 1,  \room, 0.1, \panmount, 1, \out1, [2, 3, 6, 7], \out2, [0, 1, 2, 3, 4, 5],  \out3, [0, 1, 2, 3, 4, 5, 6, 7]])
)
//, \out1, (0..3).rotate(4.rand), \out2,(0..3).rotate(4.rand)
~a1=[0,1];
~a2=[0,1];
(
~steam = Routine({loop{
~pann_def.set(\out1, ~pseq1, \out2, ~pseq2);
~pseq1 =  Pseq(~a1.reverse,inf).asStream;
~pseq2 =  Pseq(~a2.reverse,inf).asStream;
(1).wait;
}});
~steam.play
);

~tseq = Pseq([1,1,1,1],inf).asStream;
~a1=  Pseq([1,1,1,1],inf).asStream;
~a3=  Pseq([0,0,1,0],inf).asStream;
~a2=  Pseq([1,0,0,1],inf).asStream;
