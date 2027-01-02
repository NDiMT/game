#!/usr/bin/env python3
# ears.py folder   what a phone's small speaker leaves of every sound: loudness of the loudest 50 ms, all of it and only above 350 Hz (dB). Make the files with: godot --headless --path . -- blank=1 dry=1 new=1 waves=<folder>/ "do=wait 20; quit"
import wave,numpy as np,glob,os,sys
for p in sorted(glob.glob(sys.argv[1]+'/*.wav')):
    w=wave.open(p); r=w.getframerate(); d=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(float)/32768
    S=np.fft.rfft(d); f=np.fft.rfftfreq(len(d),1/r); h=np.fft.irfft(S*(1/(1+(350/np.maximum(f,1))**6)),len(d)); n=min(len(d),int(r*.05)); k=np.ones(n)/n
    l=lambda x:10*np.log10(np.convolve(x*x,k,'valid').max()+1e-9); print(f"{os.path.basename(p)[:-4]:10s} all {l(d):6.1f}  phone {l(h):6.1f}")
