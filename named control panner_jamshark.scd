////This operation of splitting up the channels needs to be done multiple times. For convenience, you could write a function for it:

var wrappedOut = { |busArray, signalArray|
	// magic trick to expand to the larger of the two arrays
	[busArray, signalArray].flop.do { |pair|
		Out.ar(pair[0], pair[1])
	}
};
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////Then:

SynthDef.new(\oa, {
	arg rotation1 = 1, rotation2 = 1, rotation3 = 1, rotation4 = 1, rotation5 = 1, rotation6 = 1, rotation7 = 1, rotation8 = 1, n=1, cutt = 496;
	var out = NamedControl.kr(\out, [0, 1, 2, 3]);  // multiple buses!

	... the rest as is, until...

		wrappedOut.value(out, LeakDC.ar(LPF.ar(osc1 * env * (2/3), cutt)));

	...
})
So it looks almost exactly like what you wrote initially, just substituting a different operation in place of Out.ar.



//////////////////////////////////////////////////////////////////////////////////////////////////Then:

Synth.new(\oa, [\n, 13.neg, \out, (0..3).rotate(4.rand)])
Last… semiquaver is right that 61 lines of copy-paste num == xx is rather excessive, especially when there’s a clear pattern. Just one minor modification to his suggestion, below, to avoid n == 0. Also, you could use the noteNum filter to remove all of the if statements.

// also I need to fix your spacing and indentation
// your code is hard to read!
MIDIdef.noteOn(\synhtone, { |val, num, chan, src|
	[val, num, chan, src].postln;
	if(num < 49) {
		num = num - 1
	};
	Synth(\oa, [n: num - 48, out: (0..3).rotate(4.rand)]);
}, noteNum: (36..96))
///////////////////////////////////////////////////////////////////////////////////////////////////////hjh


/////////////////on pattern init

/*(
a=Pxrand([0,1,2,3],inf).collect([0,1,2,_].rotate(4.rand));
x=a.asStream;
9.do({x.next.postln;});
)*/

/*Thor_Madsen
Sep 2023
Maybe like this?:

(
a = Pfunc{ [0, 1, 2, 3].scramble };
x = a.asStream;
9.do({x.next.postln;});
)*/

//Yes, this, or:

Pn(Pshuf([0, 1, 2, 3], 1), inf).clump(4).collect([_]) (the collect bit is needed for event usage).

hjh