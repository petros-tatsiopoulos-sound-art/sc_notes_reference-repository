
//////////////////////////////////////////////
(
thisThread.randSeed = 1923;
~a=1024.collect{pi.rand2};
~b=1024.collect{0.5pi.rand2};
~theta=1024.collect{|i| ~a.[i]};
~phi=1024.collect{|i| ~b.[i]};
)

/*for particle nest set cloud.do{az++az, el++el, angle1=angle, sph(az,el)++angle;
axis1.do{ az1=az, el1=el;
gravity1.do{az1++az1, el1++el1, angle2=angle1, sph1(az1,el1)/scale++angle1; set=sph+sph1;
axiss2.do{az2=a1, el2=el1;
azimuth=gravity.collect{az2+=az2,el2++el3, sph2(az2,el2)/scale2++angle2; (set+sph2).theta}
angl2++}
};angle1++}
}*//////smae for phi and magnitude 3fold nest

({
var telemouse;
var data = [], window, view, plot0, graph, run=true, ssize=800, indx=0, polytope=1024, axis = 0,k=1;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), s=(2pi - (2pi / ((1 + 2.sqrt)))), cv_temp=992, radia=1, cx,cy,cz;
var theta, phi, az, el, x, y, z, m=3, n=3, space=0.5pi, mx, my, rx, ry, rz, control, angle=0.5pi, t1,t2,t3,set,rset;
//////polytope

data=[];
indx=0;
////////////////////////
data=polytope.collect{
////////////////////////data return
theta = ~theta.[indx];
phi = ~phi.[indx];
//////////////////////////////
az =theta;
el =phi;
//////////////////////////////////////////////////
rx = ((m * cos(az)) + cos(m * az));
ry = ((m * sin(az)) + sin(m * az));
rz = ((n * sin(el)) + sin(n * el));
//rz = (n * sin(el));
////////////////////////
set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)).rho.pow(k)
		+ ((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho).pow(k))
			+ (Complex(rz,rz).rho));

////////////////////////
x = ((cos(az) * cos(el)) * set.clip(0,10)) * 100;
y = ((sin(az) * cos(el)) * set.clip(0,10)) * 100;
z = ((sin(el)) * set.fold(0,1)) * 100;
////////////////////////
indx = indx + 1;
/////////////////////////////////////////////////data clock set
[x,y,z];
};
	data.postln;
////////////////////////window and plotter
window = Window.new("plotnest1", Rect(40, 40, ssize, ssize)).front;
view = UserView.new(window, Rect(0, 0, ssize, ssize)).background_(Color.black);
plot0 = ScatterView3d(view, Rect(0, 0, ssize, ssize), data, [ssize.neg, ssize].asSpec);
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
(1/16).wait;
 }
}).play(AppClock);
////////////////////////
}.defer)
