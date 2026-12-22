# the eye goes from side to side: 25 places, both looks
mkdir -p t3/cl; for i in $(seq 0 24); do ex=$(python3 -c "import math;print(round(-760*math.cos(math.pi*$i/24)))"); ey=$(python3 -c "import math;print(round(150*math.sin(math.pi*$i/24)-40))"); f=$(printf %02d $i)
python3.11 -I scene.py air t3/cl/a$f.png 480 6 q=1 hair=960 ex=$ex ey=$ey; python3.11 -I scene.py sea t3/cl/s$f.png 480 6 q=1 hair=960 her=0 ex=$ex ey=$ey; done; echo done > t3/cl/done
