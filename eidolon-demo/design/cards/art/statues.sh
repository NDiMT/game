mkdir -p out; A=$PWD/out
r(){ python3.11 -I art.py -- $A/$1.png 744 868 36 1 "$2" > $A/$1.log 2>&1; echo $1; }
W='"key":["ffe6c0",330],"rim":["ffb090",420]'
( r kneel '{"s":[{"m":"statue_veiled_kneeling","w":1,"k":"marble","h":2,"yaw":-8}],"see":2.35,"tz":0.98,"tx":-0.12,"key":["ffe9cc",330],"rim":["ffc890",520],"sky":"c8b0c0"}'; r headless '{"s":[{"m":"statue_veiled_broken","w":1,"k":"clay","h":2}],"see":2.4,"tz":0.95,"tx":0.1,"key":["ffe0b0",300],"rim":["ff9a60",420],"sky":"a88090"}' ) &
( r bust '{"s":[{"m":"statue_veiled_bust","w":1,"k":"alabaster","h":2,"yaw":14}],"see":2.25,"tz":1.0,"key":["d8c8ff",160],"rim":["90a8ff",420],"sky":"5a50a0"}'; r unfin '{"s":[{"m":"statue_veiled_unfinished","w":1,"k":"raw","h":2,"yaw":-10}],"see":2.25,"tz":0.98,"key":["ffedc8",340],"rim":["ffd9a0",300],"sky":"b0a090"}' ) &
( r gorgon '{"s":[{"m":"kit_face5","w":1,"k":"night","h":2,"yaw":-12}],"see":2.2,"tz":1.0,"key":["fff0d0",420],"rim":["60ffd0",420],"fill":["8060ff",90],"sky":"504a80"}'; r lamp '{"s":[{"m":"lamp","k":"bronze","h":2,"yaw":90}],"see":2.4,"tz":0.98,"tx":-0.12,"key":["ffd9a0",420],"rim":["ff9a50",420],"sky":"806070","glow":[{"at":[-0.42,-0.03,1.41],"r":0.055,"sc":[0.8,0.8,1.5],"c":"ffb040","e":9,"lamp":30}]}' ) &
( r colossus '{"s":[{"m":"iv_colossus","k":"bronze","h":2,"yaw":-90}],"el":-17,"see":1.72,"tz":1.14,"key":["fff0d0",620],"rim":["ff9ac0",620],"fill":["c0a0ff",160],"sky":"b0a0c0","amb":0.7}'; r bells '{"s":[{"m":"kit_windbells","w":1,"k":"bronze","h":2,"yaw":-14}],"see":2.4,"tz":1.0,"key":["fff0d0",480],"rim":["a0d8ff",420],"sky":"8090b0","amb":0.6}' ) &
wait
