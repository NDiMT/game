# the eye goes from side to side: 15 places, both looks
mkdir -p t3/cl; for i in $(seq 0 14); do ex=$(python3 -c "print(round(-520+1040*$i/14))"); ey=$(python3 -c "import math;print(round(110*math.sin(math.pi*$i/14)-30))"); f=$(printf %02d $i)
python3.11 -I scene.py air t3/cl/a$f.png 600 6 q=1 hair=960 ex=$ex ey=$ey; python3.11 -I scene.py sea t3/cl/s$f.png 600 6 q=1 hair=960 her=0 ex=$ex ey=$ey; done; echo done > t3/cl/done
