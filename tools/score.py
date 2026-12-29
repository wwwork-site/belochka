"""Render eight original cyclical miniatures. Python 3, numpy, scipy and ffmpeg."""
from pathlib import Path
import numpy as np, subprocess
from scipy.signal import butter,sosfilt
R=24000
rng=np.random.default_rng(218)
out=Path(__file__).resolve().parents[1]/'assets/audio'
def render(name,y):
    pcm=np.int16(y/np.max(abs(y))*28600)
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(R),'-ac',str(y.shape[1]),'-i','-','-c:a','libvorbis','-q:a','4',str(out/(name+'.ogg'))],input=pcm.tobytes(),check=True)
def band(t,lo,hi):
    return sosfilt(butter(3,[lo,hi],fs=R,btype='bandpass',output='sos'),rng.normal(size=len(t)))
def mix(y,start,x,pan=0):
    i=int(R*start)%len(y)
    x=x[:,None]*np.sqrt([[1-pan,1+pan]])
    n=min(len(y)-i,len(x))
    y[i:i+n]+=x[:n]
    if n<len(x): y[:len(x)-n]+=x[n:]
def note(start,pitch,kind,amp,d,pan=0):
    t=np.arange(int(d*R))/R
    w=2*np.pi*440*2**((pitch-69)/12)*t
    if kind=='pipe':
        u=w+.09*np.sin(32*t)
        x=(np.sin(u)+.15*np.sin(2*u)+.04*band(t,900,3200))*(1-np.exp(-27*t))*np.sin(np.pi*t/d)**.55
    elif kind=='bass':
        x=(np.sin(w)+.21*np.sin(w*2.004)+.11*np.sin(w*3))*np.exp(-2*t)
    elif kind=='bell':
        x=(np.sin(w)+.4*np.sin(2.007*w)*np.exp(-4*t)+.2*np.sin(4.2*w)*np.exp(-9*t))*np.exp(-2.9*t)
    else:
        x=(np.sin(w)+.39*np.sin(w*2)*np.exp(-5*t)+.12*np.sin(3*w))*np.exp(-5*t)
    x*=amp*np.minimum(1,t*250)*np.minimum(1,(d-t)*9)
    mix(y,start,x,pan)
    for delay,g in [(.17,.12),(.32,.09),(.48,.06)]:mix(y,start+delay,x*g,-pan)
chords=[[48,55,60,64,67],[45,52,57,60,64],[41,48,57,60,65],[43,50,55,59,62],[40,47,55,59,64],[38,45,53,57,62]]
for k,(bpm,key,progress,motif) in enumerate([
 (98,2,'01230253',[0,4,7,9,7,4,2,0]),
 (126,5,'20230153',[4,7,12,9,7,4,5,2]),
 (84,0,'15230423',[7,9,12,14,12,7,4,2]),
 (72,-2,'14205123',[9,12,7,4,2,4,0,-3]),
 (112,3,'20310453',[12,9,4,7,5,4,2,0]),
 (94,-3,'51423152',[2,5,9,7,4,0,-1,2]),
 (81,5,'20351403',[12,14,16,12,7,9,5,4]),
 (105,2,'01235423',[0,4,7,12,16,14,9,7])]):
    beat=60/bpm
    y=np.zeros((round(R*64*beat),2))
    for bar in range(16):
        c=np.array(chords[int(progress[bar%8])])+key
        s=bar*4*beat
        for j in [0,2]:note(s+j*beat,c[j//2]-12,'bass',.35,2*beat)
        for j,a in enumerate([[1,2,3,4,1,3,2,3],[1,3,4,3,2,4,3,4],[1,2,4,3,2,1,3,4],[1,4,2,3,1,2,3,4]][k%4]):
            if k%4==3 and j%2:continue
            note(s+(j*.5+.065*(j%2))*beat,c[a],'bell' if k>=2 else 'pluck',.19,1.6,(-1)**j*.45)
        if bar%4!=3:
            for j,off in enumerate([0,.75,1.5,2.5]):
                if j==1 and bar%2: continue
                p=72+key+motif[(j+4*bar+2*(bar//8))%8]
                note(s+off*beat,p,'bell' if k%4==3 or bar%4==2 else 'pipe',.24,(.65 if j<3 else 1.35)*beat,.14)
        else:note(s,c[3]+12,'pipe',.22,2*beat)
        if k in [0,1,4,7]:
            for off in [1,3]:
                t=np.arange(3600)/R
                mix(y,s+beat*off,band(t,2600,7000)*np.exp(-35*t)*.08,-.5)
    render('trail%d'%k,y)
    t=np.arange(12*R)/R
    x=band(t,110,430 if k!=2 else 1900)*(.2+.07*np.sin(np.pi*t/3))
    y=np.column_stack((x,np.roll(x,1800)))
    for i in range(16 if k%4==3 else 6):
        a=np.arange(int(.19*R))/R
        f=(3900 if k%4==3 else 1750)+rng.uniform(-280,280)
        sound=np.sin(2*np.pi*(f*a+(65 if k%4==3 else 2700)*a*a))*np.sin(np.pi*a/.19)**2
        if k%4==3:sound*=np.sin(112*a)**4
        mix(y,i*.75 if k%4==3 else [1,1.24,1.6,6,6.2,9][i],sound*.055,rng.uniform(-.7,.7))
    render('air%d'%k,y)
