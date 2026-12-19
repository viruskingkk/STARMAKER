"""Generate 20 original instrumental demos with numpy and ffmpeg."""
from pathlib import Path
import argparse, subprocess
import numpy as np

# Root, tempo, mode, arrangement
SETTINGS=[
 (60,104,0,0),(57,88,1,1),(62,112,0,2),(55,96,1,3),(65,120,0,0),
 (59,82,1,1),(64,108,1,2),(58,100,0,3),(61,116,0,2),(56,90,1,0),
 (67,124,0,3),(63,84,1,1),(62,98,0,0),(57,110,1,2),(65,92,0,1),
 (60,118,1,3),(64,86,0,1),(58,106,1,0),(63,114,0,2),(55,94,0,3),(62,102,1,1),(59,110,0,0),(65,96,1,3),(60,120,0,2),(57,84,1,1),(64,126,0,2),(56,98,1,3),(67,108,0,0),(61,92,1,1),(63,116,0,2),(58,88,1,3),(62,104,0,0)]
SCALES=[[0,2,4,5,7,9,11],[0,2,3,5,7,8,10]]
PROGS=[[0,4,5,3],[0,5,2,6],[0,3,4,0],[0,6,5,4],[0,2,3,4]]
def render(index,target):
    root,bpm,mode,style=SETTINGS[index]
    rate=22050
    duration=24
    mix=np.zeros((rate*duration,2),dtype=np.float64)
    rng=np.random.default_rng(81000+index*91)
    beat=60/bpm
    scale=SCALES[mode]
    def pitch(degree,octave=0):
        return root+scale[degree%7]+12*(degree//7+octave)
    def add(note,start,length,amp,voice,pan=0):
        off=int(start*rate)
        if off<0 or off>=len(mix):return
        n=min(int(length*rate),len(mix)-off)
        if n<2:return
        t=np.arange(n)/rate
        f=440*2**((note-69)/12)
        phase=2*np.pi*f*t
        if voice=="keys":
            wave=np.sin(phase)+.30*np.sin(phase*2.002)+.12*np.sin(phase*3.01)
            env=np.minimum(1,t*65)*np.exp(-t*2.7)
        elif voice=="synth":
            wave=np.sin(phase+.38*np.sin(phase*2))+ .20*np.sin(phase*3)
            env=np.minimum(1,t*30)*np.exp(-t*1.5)
        elif voice=="pad":
            wave=np.sin(phase)+.21*np.sin(phase*1.003)+.13*np.sin(phase*2)
            env=np.minimum(1,t*5)*np.minimum(1,(length-t)*5)
        elif voice=="bass":
            wave=np.sin(phase)+.35*np.sin(phase*2)+.12*np.sin(phase*3)
            env=np.minimum(1,t*80)*np.exp(-t*3.5)
        elif voice=="kick":
            wave=np.sin(2*np.pi*(48*t+28*(1-np.exp(-t*32))/32))
            env=np.exp(-t*17)*np.minimum(1,t*150)
        else:
            noise=rng.normal(0,1,n)
            wave=noise-np.roll(noise,1)
            env=np.exp(-t*(28 if voice=="snare" else 60))*np.minimum(1,t*200)
        env*=np.minimum(1,np.maximum(0,(length-t)*15))
        signal=amp*wave*env
        mix[off:off+n,0]+=signal*np.sqrt((1-pan)/2)
        mix[off:off+n,1]+=signal*np.sqrt((1+pan)/2)
    prog=PROGS[index%len(PROGS)]
    motif=[int(x) for x in rng.choice([0,1,2,3,4,5,6],size=8,p=[.19,.12,.22,.08,.21,.10,.08])]
    bar=0
    while bar*4*beat<duration:
        start=bar*4*beat
        degree=prog[bar%4]
        for k,d in enumerate([degree,degree+2,degree+4]):
            add(pitch(d,-1),start,4*beat*.98,.043 if style!=1 else .06,"pad",[-.6,0,.6][k])
        for k in range(4):
            at=start+k*beat
            if k in ([0,2] if style in [1,3] else [0,1,2,3]):
                add(pitch(degree,-2),at,beat*.90,.14,"bass",0)
            if style!=1:
                if k in [0,2]:add(36,at,.23,.17,"kick")
                if k in [1,3]:add(45,at,.18,.055,"snare",.1)
                add(60,at+beat*.5,.11,.025,"hat",-.5)
        for k in range(8):
            if style==1 and (k+bar)%3==0:continue
            if style==3 and (k+bar)%4==3:continue
            d=motif[(k+bar*3)%8]
            if bar%4==3:d=(d+2)%7
            note=pitch(d,1 if style in [0,2] else 0)
            at=start+k*beat*.5
            voice="synth" if style in [0,2] else "keys"
            add(note,at,beat*.66,.085,voice,(-.18 if k%2 else .18))
            add(note,at+beat*.75,beat*.44,.018,voice,-.55 if k%2 else .55)
        bar+=1
    mix[:440]*=np.linspace(0,1,440)[:,None]
    fade=int(rate*.9)
    mix[-fade:]*=np.linspace(1,0,fade)[:,None]
    peak=np.max(np.abs(mix))
    pcm=(mix/max(1,peak/.85)*32767).astype("<i2")
    target.parent.mkdir(parents=True,exist_ok=True)
    subprocess.run(["ffmpeg","-loglevel","error","-y","-f","s16le","-ar",str(rate),"-ac","2","-i","-","-c:a","libvorbis","-q:a","4",str(target)],input=pcm.tobytes(),check=True)

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("output",type=Path)
    out=parser.parse_args().output
    for i in range(len(SETTINGS)):render(i,out/f"song_{i:02}.ogg")
