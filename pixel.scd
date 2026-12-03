
(
s.waitForBoot{
	(
Tdef(\vis, {
///////////////////////////////////
Buffer.freeAll;
~rate = 512;
(~cb0 = Bus.control(s, 1); ~cb1 = Bus.control(s, 1); ~cb2 = Bus.control(s, 1));
(~n=1.neg;~array=992.collect{~n=~n+1;2.pow(~n/992)};
~bufferSize = 2048*8;
~signalSize = 1024*8);
( ~wa= Buffer.alloc(s,~bufferSize);
{var signal, wt, ph=[0.5pi];
signal=Signal.sineFill(~signalSize,~array,ph);
//signal.plot;
wt = signal.asWavetable;
~wa.loadCollection(wt)}.value);
////////////////////////////////////
~tseq = Pseq([1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/4, 1/2, 1/2],inf).asStream;
//////////////////////////////////////////////
({
var sph, freq1, freq2, freq3;
sph= Spherical(7, MouseX.kr(pi.neg,pi), MouseY.kr(0.5pi.neg, 0.5pi));
freq1=2.pow((sph.x*56)/56);
freq2=2.pow((sph.y*56)/56);
freq3=2.pow((sph.z*56)/56);
Out.kr(~cb0.index, Osc.ar(~wa.bufnum, freq1, mul:500*freq1.reciprocal).abs);
Out.kr(~cb1.index, Osc.ar(~wa.bufnum, freq2, mul:500*freq2.reciprocal).abs);
Out.kr(~cb2.index, Osc.ar(~wa.bufnum, freq3, mul:500*freq3.reciprocal).abs);
//Out.kr(~cb1.index,  InFeedback.ar(0));
}.play);0.1.wait;
//////////////////////////////////////////////
({
var data = [], window, view, w, ny, nx, vx ,vy, presence=1, run=true;
var color, pixel=40, row, rad, lx, ly, c1, c2, c3;
var mousehilma;

window = Window.new("pixel", Rect(1000, 500, 200, 200)).front;
view = UserView.new(window, Rect(0, 0, 200, 200)).background_(Color.black);

w = (view.bounds.width / pixel);
h = (view.bounds.height / pixel);

ny = (view.bounds.height / 2).neg;
nx = (view.bounds.width / 2).neg;

ny = 	h.asInteger.collect{ ny = (ny + pixel)};
nx = 	w.asInteger.collect{ nx = (nx + pixel)};

vx = Pseq(nx, inf).asStream;
vy = Pseq(ny.stutter(nx.size), inf).asStream;

view.drawFunc = {
Pen.translate((view.bounds.height / 2) , (view.bounds.width / 2));
//ly = pixel.neg;
//h.do{
//lx =  pixel.neg;
//w.do{
//rad = ~cb1.getSynchronous;
rad=1;
//presence = ~cb0.getSynchronous.round(1);
c1 = ~cb0.getSynchronous;
c2 = ~cb1.getSynchronous;
c3 = ~cb2.getSynchronous;
color = Color.new(c1, c2, c3, 1);
Pen.fillColor = color;
//Pen.fillRect(Rect( (vx.next + lx).clip2(view.bounds.width / 2),  (vy.next + ly).clip2(view.bounds.width / 2), (pixel * rad), (pixel * rad)));
Pen.fillRect(Rect( (vx.next),  (vy.next), (pixel * rad), (pixel * rad)));
//lx = (lx +1)};
//ly = (ly+1)}
};{ while { run } { view.refresh; (~rate.reciprocal * ~tseq.next).wait } }.fork(AppClock);

////////////////////////
}.defer)});
Tdef(\vis).play)
});


////other array deforms
// .reverse   // backwards
// .rotate    // cyclic shift
// .scramble  // random order
// .mirror    // reflect
// .stutter   // repeat each element
// .clump     // group into chunks
// .flat      // flatten nesting
// .flop      // transpose arrays




/*view.drawFunc = {
presence = ~cb0.getSynchronous;
Pen.translate((view.bounds.width / 2) , (view.bounds.height / 2));
ny = (view.bounds.height / 2).neg;
h.do {
nx = (view.bounds.width / 2).neg;
vy = ny;
w.do {
vx = nx;
color = Color.new(1,1,1,presence);
Pen.fillColor = color;
Pen.fillRect(Rect(vx, vy, pixel, pixel));
nx = (nx + pixel) };
ny = (ny + pixel) };
};{ while { run } { view.refresh; (16.reciprocal).wait } }.fork(AppClock);*/
/////////////////////animation notes
/*(
500.do {
    ...
    Pen.fillRect(Rect(vx, vy, 5, 5));
    nx = nx + 1;
}

////////////////////////data routine
graph = Routine({loop{
control = exp(Complex(0,1) * (angle + ~cb0.getSynchronous));
mx = control.real;
my = control.imag;
data=[];
indx=0;
////////////////////////
polytope.do{
////////////////////////data return
theta = ~theta.[indx];
phi = ~phi.[indx];
//////////////////////////////
az = (mx *  theta).wrap2(pi).clip2(space);
el = (my *  phi).wrap2(0.5pi).clip2(space/2);
//////////////////////////////////////////////////
rx = ((m * cos(az)) * cos(m * az));
ry = ((m * sin(theta)) * sin(m * az));
rz = ((n * sin(el)) * sin(n * el));
////////////////////////
x = (cos(m * az) * cos(n * el));
y = (sin(m * az) * cos(n*el));
z = (sin(n * el));
/////////////////////////////////////////////////
t1 = 2.pow((x * radia  * (cv_temp/radia)) / cv_temp);
t2 = 2.pow((y * radia * (cv_temp/radia)) / cv_temp);
t3 = 2.pow((z * radia * (cv_temp/radia)) / cv_temp);
////////////////////////
indx = indx + 1;
/////////////////////////////////////////////////data clock set
data = data ++ [((500) * [x, y, rz]).clip2(250)];
};
AppClock.sched(0, {plot0.data = data; view.refresh}); (160.reciprocal).wait;
}});
graph.play;
////////////////////////window and plotter
window = Window.new("plotnest1", Rect(40, 40, 500, 500)).front;
view = UserView.new(window, Rect(0, 0, 500, 500)).background_(Color.black);
plot0 = ScatterView3d(view, Rect(0, 0, 500, 500), data, [-500, 500].asSpec);
////////////////////////
plot0.drawMethod = \fillRect;
plot0.symbolColor = Color.white;
plot0.symbolSize = 2;
plot0.background = Color.black;
////////////////////////
Routine({loop{
{
axis = axis + 0.05;
plot0.rot(axis, axis, axis);
view.refresh;
}.defer;
(~rate.reciprocal).wait;
 }
}).play(AppClock);
)*/