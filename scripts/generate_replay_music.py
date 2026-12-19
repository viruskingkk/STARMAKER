"""Generate original instrumental preview cues. Requires numpy and ffmpeg."""
from pathlib import Path
import argparse, subprocess
import numpy as np

def render(role, variant, target):
    rate=22050
    duration=16
    mix=np.zeros(rate*duration,dtype=np.float64)
    rng=np.random.default_rng(800+role*13+variant)
    # MIDI notes, eight bars in a distinct progression for each genre.
    progressions=[
        [[60,64,67],[57,60,64],[53,57,60],[55,59,62]],
        [[50,53,57],[46,50,53],[55,58,62],[48,52,55]],
        [[57,60,64],[53,57,60],[48,52,55],[55,59,62]],
        [[62,66,69],[59,62,66],[55,59,62],[57,61,64]]]
    if variant:progressions[role]=progressions[role][2:]+progressions[role][:2]
    chords=progressions[role]
    patterns=[[0,2,1,2,0,1,2,1],[0,1,2,1,0,2,1,0]]
    def add(note,start,length,amp,voice):
        n=min(int(length*rate),len(mix)-int(start*rate))
        if n<=0:return
        t=np.arange(n)/rate
        f=440*2**((note-69)/12)
        phase=2*np.pi*f*t
        if voice=="pad":
            wave=np.sin(phase)+.24*np.sin(phase*2.003)+.15*np.sin(phase*.997)
            env=np.minimum(1,t*8)*np.minimum(1,(length-t)*5)
        elif voice=="bass":
            wave=np.sin(phase)+.25*np.sin(phase*2)+.12*np.sin(phase*3)
            env=np.minimum(1,t*70)*np.exp(-t*2.8)*np.minimum(1,(length-t)*18)
        elif voice=="lead":
            wave=np.sin(phase+.25*np.sin(phase*2))+.2*np.sin(phase*3)
            env=np.minimum(1,t*35)*np.exp(-t*2.1)*np.minimum(1,(length-t)*13)
        else:
            wave=rng.normal(0,1,n)
            env=np.exp(-t*40)*np.minimum(1,t*180)
        offset=int(start*rate)
        mix[offset:offset+n]+=amp*wave*env
    for bar in range(8):
        chord=chords[bar%4]
        start=bar*2
        for note in chord:add(note,start,1.98,.045 if role!=1 else .06,"pad")
        for beat in range(4):
            add(chord[0]-12,start+beat*.5,.46,.11,"bass")
            if role in [0,3] and beat%2==1:add(60,start+beat*.5,.13,.035,"noise")
        for eighth in range(8):
            idx=patterns[variant][(eighth+bar+role)%8]
            note=chord[idx]+(12 if role in [0,3] else 0)
            if (eighth+role)%3!=0 or role==0:
                add(note,start+eighth*.25,.29,.075 if role==0 else .055,"lead")
    # Gentle ending fade and headroom.
    mix[:220]*=np.linspace(0,1,220)
    mix[-int(rate*.7):]*=np.linspace(1,0,int(rate*.7))
    pcm=(np.clip(mix,-.95,.95)*32767).astype("<i2")
    target.parent.mkdir(parents=True,exist_ok=True)
    subprocess.run(["ffmpeg","-loglevel","error","-y","-f","s16le","-ar",str(rate),"-ac","1","-i","-","-c:a","libvorbis","-q:a","4",str(target)],input=pcm.tobytes(),check=True)

if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("output",type=Path)
    out=ap.parse_args().output
    for role in range(4):
        for variant in range(2):
            render(role,variant,out/f"cue_{role}_{variant}.ogg")
