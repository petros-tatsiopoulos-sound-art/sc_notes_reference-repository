
//////////////////////////////////////////////
(
~count=1024;
thisThread.randSeed = 1923;
~a=~count.collect{pi.rand2};
~b=~count.collect{0.5pi.rand2};
~theta=~count.collect{|i| ~a.[i]};
~phi=~count.collect{|i| ~b.[i]};
)

~theta=[1.57079633, -1.57079633,  1.57079633, -1.57079633,
  0.55357436,  2.58801829, -0.55357436, -2.58801829,
  0.00000000,  3.14159265,  0.00000000,  3.14159265];

~phi=[1.01722197,  1.01722197, -1.01722197, -1.01722197,
  0.00000000,  0.00000000,  0.00000000,  0.00000000,
  0.55357436,  0.55357436, -0.55357436, -0.55357436];

/*for particle nest set cloud.do{az++az, el++el, angle1=angle, sph(az,el)++angle;
axis1.do{ az1=az, el1=el;
gravity1.do{az1++az1, el1++el1, angle2=angle1, sph1(az1,el1)/scale++angle1; set=sph+sph1;
axiss2.do{az2=a1, el2=el1;
azimuth=gravity.collect{az2+=az2,el2++el3, sph2(az2,el2)/scale2++angle2; (set+sph2).theta}
angl2++}
};angle1++}
}*//////smae for phi and magnitude 3fold nest

////

({
var telemouse;
var data = [], window, view, plot0, graph, run=true, ssize=1000, indx=0, polytope=512, axis = 0,k=1;
var g=(2pi - (2pi / ((1 + 5.sqrt) / 2))), s=(2pi - (2pi / ((1 + 2.sqrt)))), cv_temp=992, radia=1, cx,cy,cz;
var theta, phi, az, el, x, y, z, m=0, n=1, space=0.5pi, mx, my, cth, cel, sth, sel, control, angle=0.5pi, t1,t2,t3,set,rset;
var sx1, sy1, sz1, s1=1000, naz1, nel1, sx2, sy2, sz2, s2=10, naz2, nel2, coordinates=[],s0=200;

////////////////////////
Routine({loop{
//s1=29.rand;
//s2=199.rand;
//////polytope
indx=0;
data=[];
coordinates=[];
polytope.do{
////////////////////////data return
//theta = ~theta.[indx];
//phi = ~phi.[indx];
theta = ~theta.[indx];
phi = ~phi.[indx];
//////////////////////////////
az = theta;
el = phi;
//////////////////////////////////////////////////
cth = ((m * cos(az)) + cos(m * az));
cel = ((n * cos(el)) + cos(n * el));
sth = ((m * sin(az)) + sin(m * az));
sel = ((n * sin(el)) + sin(n * el));
////////////////////////
set = (((Complex(cos(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
		((Complex(sin(az*m),cos(az*m)).rho * Complex(cos(el*n),cos(el*n)).rho)) +
		(Complex(sin(el*n),sin(el*n)).rho));
////////////////////////
x = ((cos(az)*cos(el)) * set) * s0;
y = ((sin(az)*cos(el)) * set) * s0;
z = (sin(el)*set) * s0;
//x = ((cth *  cel) * set) * s0;
//y = ((sth *  cel) * set) * s0;
//z = (sel * set ) * s0;
//////////////////////////////////////////sat
naz1= (az + az.rand2);
nel1= (el + el.rand2);
////////////////////////
sx1 = x + (cos(naz1)*cos(nel1)*s1);
sy1 = y + (sin(naz1)*cos(nel1)*s1);
sz1 = z + (sin(nel1)*s1);
////////////////////////
naz2= (naz1 + pi.rand2);
nel2= (nel1 + 0.5pi.rand2);
////////////////////////
sx2 = sx1 + (cos(naz2)*cos(nel2)*s2);
sy2 = sy1 + (sin(naz2)*cos(nel2)*s2);
sz2 = sz1 + (sin(nel2)*s2);
////////////////////////
indx = indx + 1;
/////////////////////////////////////////////////data clock set
data=data++[[x,y,z]];
};
s1=(s1-1).wrap(0.1,1000);
s2=10;
coordinates=coordinates++data;
//view.refresh;
(1/32).wait;
}}).play(AppClock);

////////////////////////window and plotter..
window = Window.new("plotnest1", Rect(40, 40, ssize, ssize)).front;
view = UserView.new(window, Rect(0, 0, ssize, ssize)).background_(Color.black);
plot0 = ScatterView3d(view, Rect(0, 0, ssize, ssize), coordinates, [ssize.neg, ssize].asSpec);
////////////////////////
plot0.drawMethod = \fillRect;
plot0.symbolColor = Color.white;
plot0.symbolSize = 1.5;
plot0.background = Color.black;
////////////////////////
Routine({loop{
{
plot0.data=coordinates;
axis = axis + 0.05;
plot0.rot(axis, axis, axis);
view.refresh;
}.defer;
(1/16).wait;
 }
}).play(AppClock);
////////////////////////
}.defer)
