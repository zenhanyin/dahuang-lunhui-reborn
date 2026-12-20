"""Generate deterministic, flat-shaded triangle batches. No external packages."""
from math import sin,cos,tau,sqrt,pi
from random import Random
from pathlib import Path
from struct import pack
import json

rng=Random(137)
R=rng.uniform
choice=rng.choice
meshes={}
def batch(name):
    global out
    out=meshes.setdefault(name,bytearray())
def add(p,q): return tuple(a+b for a,b in zip(p,q))
def sub(p,q): return tuple(a-b for a,b in zip(p,q))
def scale(p,k): return tuple(a*k for a in p)
def cross(a,b):
    x,y,z=a;u,v,w=b
    return (y*w-z*v,z*u-x*w,x*v-y*u)
def norm(p): return scale(p,1/max(.000001,sqrt(sum(v*v for v in p))))
def mix(p,q,t): return add(p,scale(sub(q,p),t))
def shade(c,f):
    return tuple(min(255,round(v*f)) for v in (bytes.fromhex(c) if isinstance(c,str) else c))
def tri(a,b,c,color):
    if out is meshes.get('head'):
        a,b,c=[sub(v,(0,1.45,0)) for v in (a,b,c)]
    n=norm(cross(sub(b,a),sub(c,a)))
    col=shade(color,1)
    for p in (a,c,b):
        out.extend(pack('<3f3f4B',*p,*n,*col,255))
def quad(a,b,c,d,col):
    tri(a,b,c,col);tri(c,d,a,col)
def tube(a,b,r,s,col,n=7,grain=0.07):
    axis=norm(sub(b,a))
    x=norm(cross(axis,(0,0,1) if abs(axis[2])<.9 else (1,0,0)))
    z=cross(axis,x)
    ring=[add(scale(x,cos(t*tau/n)),scale(z,sin(t*tau/n))) for t in range(n)]
    for i,v in enumerate(ring):
        w=ring[i-1]
        p,q,u,k=add(a,scale(w,r)),add(a,scale(v,r)),add(b,scale(v,s)),add(b,scale(w,s))
        tone=shade(col,R(1-grain,1+grain))
        quad(p,q,u,k,tone)
        if r: tri(a,q,p,col)
        if s: tri(b,k,u,col)
def box(x,y,z,w,h,d,col,angle=0,tilt=0):
    def at(i,j,k):
        a,b,c=i*w/2,j*h/2,k*d/2
        b,c=b*cos(tilt)-c*sin(tilt),c*cos(tilt)+b*sin(tilt)
        return (x+a*cos(angle)+c*sin(angle),y+b,z+c*cos(angle)-a*sin(angle))
    pts=[at(i,j,k) for i in [-1,1] for j in [-1,1] for k in [-1,1]]
    for ids in [(1,5,7,3),(0,2,6,4),(3,7,6,2),(0,4,5,1),(4,6,7,5),(0,1,3,2)]:
        quad(*(pts[i] for i in ids),col)
def egg(x,y,z,w,h,d,col,n=7,jit=.06):
    rings=[]
    for lat in (-1.57,-.57,.35,1.57):
        ring=[]
        for i in range(n):
            a=i*tau/n+lat*.26
            f=R(1-jit,1+jit)*cos(lat)
            ring.append((x+w*cos(a)*f,y+h*sin(lat),z+d*sin(a)*f))
        if rings:
            prev=rings[-1]
            for i in range(n):
                quad(prev[i-1],ring[i-1],ring[i],prev[i],shade(col,R(.94,1.05)))
        rings.append(ring)
def line(points,radii,c,n=7):
    for j in range(len(points)-1):tube(points[j],points[j+1],radii[j],radii[j+1],c,n)

# The figure faces +Z. Pivot points belong to the mock-up, not an animation rig.
skin='f6ac68';hair='33201c';red='d53218';teal='138782';cloth='ffdda0';boot='67341f'
batch('body')
tube((0,.66,0),(0,1.20,0),.25,.184,cloth,9)
tube((0,.89,0),(0,.953,0),.229,.222,boot,10)
tube((0,1.15,0),(0,1.255,0),.225,.218,red,10)
tube((0,1.24,0),(0,1.285,0),.218,.23,'ed4520',10)
tube((-.18,1.16,.114),(.17,.85,.152),.038,.036,boot,6)
for z in (-1,1):
    for i in (-1,1):
        tube((0,.71,.25*z),(.151*i,.784,.193*z),.02,.024,teal,5)
a=(-.249,1.21,-.196);b=(.205,.653,-.26)
tube(a,b,.077,.078,'eba439',9)
for f in [0,.24,.72,.96]:
    tube(mix(a,b,f),mix(a,b,f+.045),.084,.084,'995220',9)
batch('head')
egg(0,1.442,0,.238,.218,.211,skin,10,.01)
egg(0,1.543,-.041,.263,.214,.23,hair,10)
for i in (-1,1):
    egg(.225*i,1.44,0,.05,.072,.048,skin)
    egg(i*.093,1.459,.205,.031,.043,.022,'311d13')
    tube((i*.048,1.504,.201),(i*.15,1.542,.158),.013,.022,hair,5)
    for j in range(2):
        tube((i*.096,1.419-j*.031,.199),(i*.19,1.437-j*.031,.139),.012,.007,red,5)
    tube((i*.18,1.63,.098),(i*.211,1.4,.083),.085,.01,hair)
for i in range(-2,3):
    tube((i*.078,1.644,.108),(.076*i-.033,1.542+.044*abs(i),.228-.019*abs(i)),.082,.006,'41251a',5)
egg(0,1.763,-.116,.117,.073,.101,'ffdda0')
egg(-.109,1.768,-.101,.048,.054,.054,'ffb839')
for i in [-1,1]:
    tube((-.154,1.765,-.098),(-.154,1.79,-.098+i*.032),.009,.005,red,4)
    tube((-.091,1.77,-.125),(-.393,1.72+i*.055,-.24),.017,.035,'ffe3b5',4)
batch('tail')
line([(0,0,0),(0,.09,-.142),(.05,-.072,-.30),(.119,-.324,-.375)],[.07,.121,.093,.002],hair)
for i in (-1,1):
    batch('leg'+str(i))
    tube((0,0,0),(i*.023,-.365,0),.116,.104,'403762')
    tube((i*.023,-.335,0),(i*.023,-.579,0),.076,.062,skin)
    tube((i*.023,-.522,0),(i*.023,-.70,0),.088,.079,boot)
    egg(i*.023,-.704,.043,.096,.078,.152,boot,7,.015)
    batch('arm'+str(i))
    tube((0,0,0),(i*.093,-.298,0),.102,.123,cloth,8)
    tube((i*.062,-.19,0),(i*.085,-.267,0),.123,.126,teal,8)
    for z in (-1,1):
        for k in (-1,1):
            tube((i*.085,-.248,z*.129),(i*.085+k*.04,-.209,z*.12),.012,.013,cloth,4)
    tube((i*.093,-.293,0),(i*.139,-.484,.025),.071,.048,skin)
    egg(i*.139,-.502,.037,.063,.08,.065,skin)
batch('silk')
for side in [-1,1]:
    line([(0,0,0),(.17,.02,-.24),(.32,.018*side,-.477),(.43,-.06+side*.07,-.728),(.57,-.079+side*.139,-.9)],[.066,.083,.071,.062,.003],red if side==1 else 'bc2216',5)

wood='85422a';light='cc7940';gold='f6b542';cream='ffdfa0'
stone=['b1a18b','b19d80','bda98e','c9b596','aa9985']
greens=['659238','729637','7f9f31','94ae38','adc443','547828']
def rock(x,y,z,w,h,d):
    box(x,y,z,w,h,d,choice(stone),R(-.037,.037))
def bush(x,z,r):
    egg(x,r*.3,z,r,r*.7,r*.91,choice(greens),6,.20)

batch('field')
box(0,-.20,0,70,.40,65,'dbac76')
# small strokes and embedded flat pebbles
for i in range(850):
    x,z=R(-14,14),R(-10,12)
    c=choice(['edbe78','c89760','f5c986','d09b61'])
    tri((x,.009,z),(x+.09,.009,z+.045),(x+R(.12,.36),.009,z-.04),c)
for i in range(115):
    x,z=R(-10,10),R(-6,9)
    if abs(x)<2.55 or (abs(x)<6 and abs(z-3)<1.7):continue
    egg(x,-.054,z,R(.35,1.38),.096,R(.31,1.05),'a4ae4e',7,.27)
    for j in range(5):
        a,b=x+R(-.39,.39),z+R(-.36,.36)
        for k in range(3):
            tri((a-.04,0,b),(a+k*.075-.068,R(.11,.29),b+.02),(a+.035,0,b),choice(greens))
        if i%3==0: egg(a,.21,b,.063,.054,.056,choice(['ffb0a0','fff8d2','fc8957']),4)
for i in range(72):
    x,z=R(-17,17),R(-14,15)
    if abs(x)<9 and abs(z)<8:continue
    r=R(.87,2.5)
    egg(x,.05,z,r,1.16*r,r*.91,choice(['858b68','888467','9f9a79']),6,.28)
    bush(x+.42,z+.77,r*.88)
for side in [-1,1]:
    for j in range(28):
        x,z=side*R(8.7,10.6),R(-9,9)
        bush(x,z,R(.42,1.36))
        if j%4==0:
            tube((x,0,z),(x,3,z),.29,.19,wood)
            for k in range(4):egg(x+R(-1,1),R(1.8,3.1),z+R(-1,1),1.52,1.25,1.41,choice(greens),7,.24)
for j in range(44):
    bush(R(-13,13),choice([-1,1])*R(8.4,11),R(.45,1.93))
# terrace and six steps
batch('stone')
rock(0,.43,-5.65,6.39,.86,3.67)
for i in range(6):
    y=.15*(i+1)
    for k in range(5):
        rock((k-2)*.80,y/2,-1.05-i*.50,.798,y,.505)
    for s in [-1,1]:
        rock(s*2.31,y/2+.145,-1.05-i*.5,.586,y+.29,.51)
        rock(s*2.31,y+.29,-1.05-i*.5,.649,.09,.5)
for s in [-1,1]:
    for j in range(7):
        rock(s*(2.96+.73*j),.34,-3.92,.721,.67,.60)
        rock(s*(2.96+.73*j),.713,-3.92,.76,.13,.64)
    for x,z in [(2.32,-.8),(2.32,-3.64)]:
        y=.15 if z> -2 else .9
        rock(x*s,y+.23,z,.7,.56,.7)
        rock(x*s,y+.55,z,.81,.12,.81)
        tube((x*s,y+.59,z),(x*s,y+.84,z),.24,.036,'838679',6)
for j in range(7):
    x=-3.52-abs(j-3)*.165
    z=.28+j*.71
    for k in [0,1]:
        rock(x,.16+k*.303,z,.52,.286,.70)
    rock(x,.66,z,.651,.114,.718)
    egg(x+.14,.695,z+.21,.15,.091,.17,choice(greens),5)
# B: raised lip, ogee braces, buttress roots
batch('relief')
for i in range(6):
    y=.15*(i+1)
    for k in range(5):
        box((k-2)*.8,y-.025,-.802-i*.50,.785,.065,.049,'e2caa1',0,.49)
        box((k-2)*.8,y-.076,-.802-i*.50,.788,.046,.036,'746551')
for j in range(7):
    x=-3.52-abs(j-3)*.165
    z=.28+j*.71
    box(x+.301,.542,z,.064,.102,.70,'726452')
    box(x+.317,.70,z,.058,.079,.69,'e4d1a8',0,.04)
# bird insignia
def bird(x,y,z,s,col):
    for t in [-1,1]:
        line([(x,y,z),(x+t*s*.39,y+.28*s,z),(x+t*s*.85,y+.31*s,z)],[.112*s,.133*s,.02*s],col,5)
        for j in range(3):
            tube((x+t*.15*s,y+.02*s,z),(x+t*(.68-j*.11)*s,y+(.12-j*.12)*s,z),.062*s,.032*s,col,4)
    tube((x,y-.35*s,z),(x,y+.37*s,z),s*.12,s*.083,col,6)
    for t in (-1,1):
        tube((x,y-.21*s,z),(x+t*.2*s,y-.48*s,z),.05*s,.093*s,col,4)
batch('gate')
for i in range(15):
    box((i-7)*.44,2.28,-6.17,.43,2.83,.24,choice(['99482b','ab4c29','a84724']))
for i in [-1,1,-3,3]:
    x=i*1.094
    box(x,2.38,-5.884,.277,3,.33,'ac3920')
    for y in [1.04,3.23,3.61]:
        box(x,y,-5.884,.384,.146,.39,light)
for y in [1.05,3.31,3.65]:
    box(0,y,-5.83,6.91,.169,.293,wood)
for r,z,c in [(.969,-5.78,gold),(.89,-5.69,'67351f')]:
    tube((0,2.185,z-.18),(0,2.185,z),r,r,c,16)
bird(0,2.22,-5.608,.866,gold)
for s in [-1,1]:
    x=s*2.85
    tube((x,0,-1.92),(x,2.94,-1.92),.065,.05,wood)
    tube((x-.53,2.82,-1.92),(x+.53,2.82,-1.92),.046,.045,light)
    box(x,2.19,-1.878,.82,1.22,.042,'fff0c1')
    bird(x,2.28,-1.84,.372,'315382')
    for j in range(5):box(x+(j-2)*.164,1.59,-1.878,.149,R(.14,.38),.042,'fff0c1')
    for j in range(4):
        box(s*(1.21+j*.51),3.4,-5.23,.167,.17,1.91,wood,0,.28)
for side in [-1,1]:
    for j in range(51):
        x=(j-25)*.154
        box(x,4.111,-6.61+side*.86,.163,R(.17,.34),R(1.72,2.02),choice(['cc8337','d89643','f3b85a','e7aa4f']),0,.397*side)
tube((-4,4.56,-6.61),(4,4.56,-6.61),.14,.14,wood)
batch('relief')
for j in range(21):
    x=(j-10)*.334
    box(x,3.49,-4.65,.184,.184,1.16,'743b22',0,.376)
    box(x,3.32,-4.11,.192,.193,.117,gold,0,.376)
# local stall eave and posts
batch('stall')
for x in [3.56,6.57]:
    for z in [.34,2.18]:
        tube((x,0,z),(x,2.53,z),.081,.064,wood)
        for y in [.18,1.94,2.21]:tube((x,y,z),(x,y+.099,z),.096,.096,'ecc170')
box(5.06,.428,1.87,3.19,.812,.86,'80411e')
for j in range(14):box(3.578+j*.229,.445,2.308,.219,.837,.058,choice(['b46a32','cc8746','a55d29']))
box(5.056,.87,1.87,3.38,.123,1.086,light)
for j in range(4):
    x=3.87+j*.771
    tube((x,.902,1.88),(x,1.245,1.88),.225,.35,'c47a30',9)
    for k in range(3):
        tube((x,.965+k*.112,1.88),(x,1.01+k*.112,1.88),.27+k*.049,.283+k*.049,'f5b651',9)
    for k in range(9):
        egg(x+R(-.206,.206),R(1.23,1.357),1.88+R(-.162,.162),.111,.118,.111,['b52415','f7b636','83a934','dd4924'][j],5)
batch('canopy')
for j in range(9):
    c=['ad4428','e2a550'][j%2];x=3.32+j*.436
    box(x,2.488,.912,.439,.094,2.01,c,0,.235)
    box(x,2.107,1.86,.44,.282,.069,c)
    tube((x-.216,1.977,1.86),(x+.216,1.977,1.86),.045,.045,'ffda86')
batch('trunk')
o=(-4.93,0,-.02)
def t(x,y,z):return add(o,(x,y,z))
line([o,t(-.33,1,.13),t(-.18,2,.26),t(.47,2.9,0),t(.66,4.1,0)],[1.08,.79,.58,.44,.244],'814628',9)
for j in range(10):
    a=tau*j/10
    def rad(d,h,off=0):return t(cos(a+off)*d,h,sin(a+off)*d)
    line([t(-.24,1.24,.122),rad(.92,.448),rad(1.71,.174,.16),rad(2.17,.022,.26)],[.41,.336,.205,.019],choice(['925633','a05c32','774527']))
    line([t(.06,2.14,.1),rad(1.26,2.779),rad(1.96,3.73,.19)],[.372,.26,.102],wood)
    batch('relief')
    line([rad(.668,1.032),rad(1.04,.69),rad(1.69,.295,.16),rad(2.16,.04,.26)],[.216,.254,.158,.011],'ab7042',6)
    batch('trunk')
batch('crown')
for j in range(23):
    a=j*2.4; r=sqrt(j/22)*1.97
    x,y,z=t(r*cos(a)-.32,5.45-.63*r+R(-.31,.19),r*sin(a)-.31)
    egg(x,y,z,1.36,.934,1.11,choice(greens),8,.208)
    for k in range(6):
        egg(x+cos(k)*1.04,y+R(-.48,.43),z+sin(k),.599,.50,.643,choice(greens),5,.25)
    if j%2==0:
        for k in range(4):
            tube((x+.105*k,y-.64,z+.67),(x+.105*k,y-R(1.14,1.48),z+.683),.101,.029,'ffefa5',5)
# packed arrays: single surface per component, no per-prop scene nodes
path=Path(__file__).parent/'game'
with (path/'village.bin').open('wb') as f:
    for key,buf in meshes.items():
        count=len(buf)//28
        print(key,count//3)
        f.write(pack('<I',len(key))+key.encode('ascii')+pack('<I',count))
        for start,size in [(0,12),(12,12),(24,4)]:
            f.write(b''.join(buf[i+start:i+start+size] for i in range(0,len(buf),28)))
