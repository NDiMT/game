# all.sh width samples name : the three looks
for k in marble alive; do python3.11 -I o/scene.py $k o/$3_$k.png $1 $2 sun=3.0 fill=.42 true=.36 pk=.96 her=1 2>&1 | grep -E "Error|line [0-9]"; done; python3.11 -I o/scene.py mirror o/$3_mirror.png $1 $(( $2*2/3 )) sun=3.0 fill=.42 true=.36 pk=.96 her=1 2>&1 | grep -E "Error|line [0-9]"; echo done > o/$3.txt
