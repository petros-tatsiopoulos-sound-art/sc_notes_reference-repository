
(
s.waitForBoot({
Tdef(\vis, {
///////////////////////////////////
(~cb0 = Bus.control(s, 1); ~cb1 = Bus.control(s, 1));
////////////////////////////////////
({
Out.ar(0, SinOsc.ar(0.05,0pi,pi));
//Out.ar(1, SinOsc.ar(0.5,0.5pi));
Out.kr(~cb0.index, InFeedback.ar(0));
//Out.kr(~cb1.index,  InFeedback.ar(1));
}.play);0.1.wait;
//////////////////////////////////////////////
({
var data = [], window, view, graph, run=true, size=500, indx=0;
var polytope=4, axis = 0, pindx=0, lines, laz, lel, lx, ly, lz;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), si=(2pi - (2pi / ((1 + 2.sqrt))));
var cv_temp=992, radia=2, point, paz, pel, control;
var theta, phi, az, el, x, y, z, m=1, n=1, space=0.5pi;
var mx, my, rx, ry, rz, angle, t1, t2, t3, scale , scalel;
Window.closeAll;
//////polytope
(~theta=[45.degrad, 45.neg.degrad,135.degrad,135.neg.degrad];
~phi=[35.26439.degrad,35.26439.neg.degrad,35.26439.neg.degrad,35.26439.degrad]);
////////////////////////data routine
graph = Routine({loop{
angle = ((~cb0.getSynchronous + 0)  * 0.5pi);
control = exp(Complex(0,1) * angle);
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
rx = ((m * cos(theta)) * cos(m * phi));
ry = ((m * sin(theta)) * sin(m * phi));
rz = ((n * sin(theta)) * sin(n * phi));
////////////////////////
az = ((mx * pi) + theta).wrap2(pi).clip2(( space));
el = ((my * 0.5pi) + phi).wrap2(0.5pi).clip2(( (space / 2)));
//////////////////////////////////////////////////
indx = indx + 1;
/////////////////////////////////////////////////data clock set
data = data ++ [[az, el]];
};
AppClock.sched(0, { view.refresh}); (120.reciprocal).wait;
}});
graph.play;
////////////////////////window and plotter
window = Window.new("plotnest1", Rect(40, 40, 500, 500)).front;
view = UserView.new(window, Rect(0, 0, 500, 500)).background_(Color.black);
//////
view.animate;
////////////////////////////////////////////////////////////////////////draw function
view.drawFunc = {
pindx = 0;
Pen.translate((500 / 2) , (500 / 2));
Pen.width = 0.5.rand;
Pen.strokeColor = Color.white;
Pen.fillColor =  Color.white;
////////////////////////
polytope.do{
paz =  data.[pindx].[0];
pel =  data.[pindx].[1];
laz =  data.[(pindx+1).wrap(0,3)].[0];
lel =  data.[(pindx+1).wrap(0,3)].[1];
//////////////////////////////////////////////////
z = ((sin(n * pel)) * 500).clip2(350);
lz = ((sin(n * lel)) * 500).clip2(350);
scale = (250 / (z + 1000));
scalel = (250 / (lz + 1000));
x = (((cos(m * paz) * cos(n * pel)) * 500).clip2(350) * scale);
y = (((sin(m * paz) * cos(n * pel)) * 500).clip2(350) * scale);
lx = (((cos(m * laz) * cos(n * lel)) * 500).clip2(350) * scalel);
ly = (((sin(m * laz) * cos(n * lel)) * 500).clip2(350) * scalel);
////////////////////////
t1 = 2.pow(((x / 500) * radia  * cv_temp) / cv_temp);
t2 = 2.pow(((y / 500) * radia * cv_temp) / cv_temp);
t3 = 2.pow(((z / 500) * radia * cv_temp) / cv_temp);
////////////////////////
point = Point(x, y);
lines =  Point(lx, ly);
Pen.addRect(Rect(point.x, point.y, 1, 1));
////////////////////////
Pen.moveTo(point);
Pen.lineTo(lines);
////////////////////////
//Pen.strokeColor = Color.new(t1.reciproca, t2.reciprocal, t3.reciprocal);
Pen.fillStroke;
////////////////////////
pindx = pindx +1;
};
////////////////////////
};{ while { run } { view.refresh; (60.reciprocal).wait } }.fork(AppClock);
////////////////////////////////////////////////////////////////////////
/*Routine({loop{
{
axis = axis + 0.001pi;
view.refresh;
data = (data + axis)
}.defer;
(1.reciprocal).wait;
 }
}).play(AppClock);*/
////////////////////////
}.defer)
});Tdef(\vis).play}));
