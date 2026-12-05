# writes play_faces.html from page_tpl.html and the solver's boards (their ways proven here)
import sys, os; sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../tools/go"))
import json, sys
from faces_trial import BOARDS, Board, analyse
TEXT = {
 'face': ('Το πρόσωπό της',
          'Δεν έχει πρόσωπο, και η πύλη αφήνει μόνο το πρόσωπο της Ιόνης. Σπρώξε προς το άγαλμά της: τα πρόσωπα αλλάζουν θέση.'),
 'gorgon': ('Η Γοργώ',
          'Το βλέμμα της Γοργούς κάνει πέτρα ό,τι έχει πρόσωπο· χωρίς πρόσωπο είσαι μόνο μάρμαρο και περνάς. Με το πρόσωπο της Ιόνης δεν περνάς. Πάρε της το πρόσωπο και δώσ\' το σε κάποιον που κοιτά αλλού.'),
 'faithful': ('Ο Πιστός',
          'Ο Πιστός έρχεται για το πρόσωπο της Ιόνης, ένα βήμα για κάθε δικό σου. Φέρ\' τον μέσα στο βλέμμα της Γοργούς, εκεί που η πέτρα του θα σε σκεπάσει.'),
 'trade': ('Η ανταλλαγή',
          'Πάρε το πρόσωπο του Πιστού και θα σε σέρνει εκείνο. Δώσ\' το για της Γοργούς: όποιος παίρνει το παλιό σου πρόσωπο, στέκεται μπροστά στο βλέμμα σου.'),
 'plate': ('Η πέτρα στην πλάκα',
          'Η γέφυρα θέλει βάρος στην πλάκα, κι εσύ πρέπει να περάσεις από πάνω της. Μια πέτρα δεν φεύγει ποτέ, και σταματά το βλέμμα. Ο Πιστός δεν περνά από μέσα σου: στάσου στον δρόμο του.'),
}
out = []
for a in BOARDS:
    b = Board(**a); r = analyse(b)
    assert r and r['ways'] == 1, a['name']
    t, idea = TEXT[a['name']]
    out.append(dict(name=a['name'], title=t, idea=idea, rows=a['rows'],
                    statues=[[list(p), f, d] for p, f, d in a['statues']],
                    face=a.get('face', 'U'), her=a.get('her', '-'), way=r['path']))
    print(a['name'], r['L'], r['path'])
html = open('page_tpl.html').read().replace('/*BOARDS*/', json.dumps(out, ensure_ascii=False))
open('play_faces.html', 'w').write(html)
