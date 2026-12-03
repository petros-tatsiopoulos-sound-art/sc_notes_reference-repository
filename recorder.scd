
(
s.options.numOutputBusChannels=2;
//s.options.numInputBusChannels=2;
//s.options.sampleRate = 44100;
//s.options.device= ("ASIO : ASIO4ALL v2");
//ServerOptions.inDevices
s.boot;
s.scope;
s.meter;
s.freqscope;
//s.recChannels=2;
);


(
{Out.ar(2,SoundIn.ar(0,mul:1))}.play;
s.record(bus:2, numChannels:1,duration:(60*4));
)






////playback
(
~c1=Buffer.readChannel(s,,channels:0);
~c2=Buffer.readChannel(s,,channels:1);
);
(
{Out.ar(0,PlayBuf.ar(1,~c1.bufnum,BufRateScale.kr(~c1.bufnum),loop:0))}.play;
{Out.ar(1,PlayBuf.ar(1,~c2.bufnum,BufRateScale.kr(~c2.bufnum),loop:0))}.play;
//s.record(numChannels:2,duration:(60*8));
)
