(
s.waitForBoot{
	(
Tdef(\vis, {
~rate=64;
///////////////////////////////////
(~cb0 = Bus.control(s, 1); ~cb1 = Bus.control(s, 1));
////////////////////////////////////
({
Out.ar(0, SinOsc.ar(~rate,0pi,2pi));
//Out.ar(1, SinOsc.ar(0.1,0.5pi));
Out.kr(~cb0.index, InFeedback.ar(0));
Out.kr(~cb1.index,  InFeedback.ar(1));
}.play);0.1.wait;
//////////////////////////////////////////////
({
var telemouse;
var data = [], window, view, plot0, graph, run=true, size=500, indx=0, polytope=5, axis = 0;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), s=(2pi - (2pi / ((1 + 2.sqrt)))), cv_temp=992, radia=1;
var theta, phi, az, el, x, y, z, m=2, n=1, space=0.5pi, mx, my, rx, ry, rz, control, angle=0.5pi, t1,t2,t3;
//////polytope
(~theta=[45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad,45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad];
~phi=[35.26439.degrad,35.26439.neg.degrad,35.26439.neg.degrad,35.26439.degrad,35.26439.neg.degrad,35.26439.degrad,35.26439.degrad,35.26439.neg.degrad]);
				// (~theta=[0, 025pi,0.25pi.neg,0,0.75pi, 0.75pi.neg];
				// ~phi=[0.5pi.neg,0pi,0pi,0.5pi,0pi,0pi]);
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
////////////////////////
}.defer)});
Tdef(\vis).play)
});


		