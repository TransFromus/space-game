# Berechnet alle Töne und die Musik des Spiels.
# Aufruf: python3 toene.py ../spiel/klaenge
# musik.wav danach in Ogg umwandeln: ffmpeg -i musik.wav -c:a libvorbis -q:a 4 musik.ogg
import numpy as np, wave, sys
R=44100; rng=np.random.default_rng(3); out=sys.argv[1]
def t(d): return np.arange(int(R*d))/R
def save(n,x,peak=.7):
    x=x/np.max(np.abs(x))*peak
    with wave.open(f'{out}/{n}.wav','wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype('<i2').tobytes())
def lp(x,f):
    X=np.fft.rfft(x); q=np.fft.rfftfreq(len(x),1/R); return np.fft.irfft(X/(1+(q/f)**4),len(x))
def bp(x,a,b): return lp(x,b)-lp(x,a)
def noise(d): return rng.standard_normal(int(R*d))
def tone(f,d,dec): x=t(d); return np.sin(2*np.pi*f*x)*np.exp(-x*dec)
def fade(x,a=.003,b=.02):
    n=int(a*R); m=int(b*R); x=x.copy(); x[:n]*=np.linspace(0,1,n); x[-m:]*=np.linspace(1,0,m); return x
x=t(.22); save('holz',fade(tone(170,.22,28)+.6*tone(310,.22,40)+.5*lp(noise(.22),1800)*np.exp(-x*60)*3))
x=t(.25); save('stein',fade(.5*tone(1250,.25,30)+.35*tone(2130,.25,38)+.8*bp(noise(.25),900,5000)*np.exp(-x*55)))
x=t(.12); save('schritt',fade(lp(noise(.12),420)*np.exp(-x*38)),.5)
x=t(.3); save('bauen',fade(tone(120,.3,18)+.5*tone(240,.3,25)+np.roll(tone(150,.3,22),int(.09*R))*(x>.09)+.3*lp(noise(.3),900)*np.exp(-x*30)*4))
save('abreissen',fade(bp(noise(.35),150,1400)*np.exp(-t(.35)*11)))
def seq(fs,s,d,dec):
    o=np.zeros(int(R*(s*len(fs)+d)))
    for i,f in enumerate(fs):
        a=int(i*s*R); y=tone(f,d,dec)+.3*tone(2*f,d,dec*1.5); o[a:a+len(y)]+=y
    return fade(o)
save('kaufen',seq([523,659,784],.07,.35,9)); save('teil',seq([392,523,659,784,1047],.1,.7,5)); save('knapp',seq([740,740],.16,.14,12),.5)
save('ersticken',fade(np.sin(2*np.pi*np.cumsum(np.linspace(330,70,int(R*.9)))/R)*np.exp(-t(.9)*2)))
save('klick',fade(tone(900,.05,90)),.4)
x=t(.09); save('stimme',fade(np.sin(2*np.pi*430*x+2.5*np.sin(2*np.pi*860*x))*np.exp(-x*22)),.4)
# Endlosschleifen: Jede Frequenz passt genau in die Länge, deshalb knackt der Übergang nicht.
def loopnoise(d,lo,hi):
    n=int(R*d); q=np.fft.rfftfreq(n,1/R); X=np.exp(2j*np.pi*rng.random(len(q)))*((q>lo)&(q<hi))/np.sqrt(np.maximum(q,1)); return np.fft.irfft(X,n)
x=t(2); g=sum(np.sin(2*np.pi*f*x)/k for k,f in enumerate((55,110,165,220),1)); g*=1+.25*np.sin(2*np.pi*8*x); l=loopnoise(2,60,500); save('generator',g+l/np.max(abs(l))*.7,.5)
l=loopnoise(4,25,700); save('triebwerk',l+.15*np.max(abs(l))*np.sin(2*np.pi*40*t(4)))
D=48; x=t(D); m=np.zeros_like(x); q=lambda f:round(f*D)/D
for i,ch in enumerate(([110,164.8,220,261.6,329.6],[87.3,130.8,220,261.6,349.2],[130.8,196,246.9,329.6,392],[98,146.8,196,246.9,293.7])):
    ph=((x-i*12+6)%D)-6; env=np.where((ph>-6)&(ph<18),0,0.)+np.clip(np.minimum((ph+4)/8,(16-ph)/8),0,1); env=env**2*(3-2*env)
    for j,f in enumerate(ch):
        m+=env*(np.sin(2*np.pi*q(f)*x+j)+.6*np.sin(2*np.pi*q(f*1.003)*x+2*j))*(1+.3*np.sin(2*np.pi*round(.1*D+j)/D*x))/(1+j*.5)
save('musik',m,.5)
