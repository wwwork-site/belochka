"""Percussion stems, with the same sample count and beat grid as score.py."""
import numpy as np, subprocess
from pathlib import Path
R=24000
rng=np.random.default_rng(281)
for k,bpm in enumerate([98,126,84,72,112,94,81,105]):
 beat=60/bpm
 y=np.zeros(round(R*64*beat))
 t=np.arange(int(R*.23))/R
 for i in range(64):
  j=round(R*beat*i)
  y[j:j+len(t)]+=(.7*np.sin(6.283*(76*t+2*(1-np.exp(-30*t))))*np.exp(-19*t) if i%2==0 else .28*rng.normal(size=len(t))*np.exp(-31*t))
  j+=round(beat*R*.5)
  y[j:j+len(t)]+=.21*rng.normal(size=len(t))*np.exp(-54*t)
 path=Path(__file__).resolve().parents[1]/'assets/audio'/('pulse%d.ogg'%k)
 subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis',str(path)],input=np.int16(y*24000).tobytes(),check=True)
