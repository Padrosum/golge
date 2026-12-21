import numpy as n,wave
from PIL import Image
n.random.seed(57)
def noise(x,y=None):
 return n.array(Image.fromarray(n.random.randn(y or x,x).astype('f')).resize((1024,1024),Image.Resampling.BICUBIC))
y,x=n.indices((1024,1024))
for kind in ['wall','floor','steel','pipe','pool']:
 a=sum(noise(i)*w for i,w in zip([5,14,36,98,321,1024],[9,6,5,6,8,11]))
 stain=noise(160,6)*5+noise(38,3)*9
 pit=n.maximum(0,noise(230)+noise(970)*.6-1.45)*55
 h=a-pit
 c=n.ones((1024,1024,3))*[117,119,108]
 if kind=='wall':
  joint=(x%512<4)|(y%512<4)|(((x+62)%256-128)**2+((y+62)%256-128)**2<66)
  h=h+stain*.26-joint*65
  c[y>642]=[44,75,72]
  c[(y>617)&(y<636)]=[178,137,70]
  c+=(stain-35*(y/1024)**7)[:,:,None]
 if kind=='floor':
  c[:]=[66,69,65]
  h-=((x%256<3)|(y%256<3))*55
 if kind in ['steel','pipe']:
  c[:]=[59,67,69] if kind=='steel' else [152,54,24]
  rust=a+noise(20)*16>27
  c[rust]=[99,57,33]
  h=h*.42+rust*17
 if kind=='pool':
  c[:]=[25,39,40]
  h=noise(32,70)*6+noise(92,190)*2
 def save(k,b):Image.fromarray(n.uint8(n.clip(b,0,255))).save(kind+k+'.png')
 save('',c+h[:,:,None]*.75)
 dy,dx=n.gradient(h)
 v=n.stack([-dx,dy,n.full_like(dx,48 if kind!='pool' else 96)],2)
 save('_n',128+127*v/n.linalg.norm(v,axis=2)[:,:,None])
 save('_r',n.clip(136+a*2 if kind!='floor' else 85+a*3,30,240))
def sound(name,d,f):
 t=n.arange(0,d,1/24000)
 z=n.random.randn(len(t))
 s=lambda hz:n.sin(t*hz*6.283185)
 r=n.convolve(z,n.ones(90)/9,'same')
 data=f(t,s,r,z)*n.minimum(1,t*150)*n.minimum(1,(d-t)*30)
 with wave.open(name+'.wav','wb') as w:
  w.setparams((1,2,24000,0,'NONE',''))
  w.writeframes(n.int16(n.tanh(data)*28000).tobytes())
sound('hum',16,lambda t,s,r,z:(.13*s(48)+.08*s(72.25)+.085*r+.013*z)*(.8+.2*s(.25))+.045*s(131)*s(.125))
sound('step',.44,lambda t,s,r,z:(r+.2*z+s(81))*n.exp(-15*t)+.12*z*n.exp(-((t-.12)*20)**2))
sound('clang',2,lambda t,s,r,z:r*n.exp(-21*t)+(.38*s(146)+.15*s(437)+.1*s(782))*n.exp(-2.6*t))
sound('alarm',2,lambda t,s,r,z:(s(304)+s(307)+.3*s(608))*.13*n.sin(t*n.pi/2)**4)
sound('hiss',3,lambda t,s,r,z:(.25*r+.1*z)*n.exp(-1.3*t))
sound('pulse',1,lambda t,s,r,z:(s(56)+.13*r)*(.45*n.exp(-((t-.09)*27)**2)+.28*n.exp(-((t-.29)*24)**2)))
sound('scream',3,lambda t,s,r,z:(s(49)+s(51)+.47*s(86)+.44*r+.13*z+.17*n.sin(6.28*(880*t-78*t*t)))*.41*n.minimum(1,30*t)*n.exp(-1.3*t))
sound('drone',12,lambda t,s,r,z:.16*(s(41)+s(41.25)+s(62)+.42*s(82.5)+.17*s(185)*s(.25)+.2*r))
