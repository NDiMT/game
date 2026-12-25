# body.py kuv.npz out.glb : her body, without arms, as the game draws it
import numpy as np,sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import glb
u=np.load(sys.argv[1]); glb.write(sys.argv[2],u['V'].astype(float)*20,u['N'],u['U'],np.zeros((len(u['V']),2)),np.ones((len(u['V']),4)),u['F'],None,None,None,'great')
