"""The oracle of the statues: what is known (the book) and the rules that tie what is seen to it.

Every statue on the island is one person frozen in one moment of the story (the goddess's mirror "keeps whatever it
looks at"). The book lists the persons and the moments; for each moment it tells who was there, how each stood, what
each held, whether a veil covered the head, where each looked and what lay at their feet. The statue shows the same.

Rules (as on the page):
  1. Each person stands on the island once. A moment may be kept by several statues.
  2. A statue stands as it stood then, holds what it held, wears the veil if it wore one, and has at its feet what
     lay there.
  3. It looks where it looked then: at a person's statue if that person is on the island; at no one if that person
     is not here.
  4. Its shadow is the light of its moment: morning long to the left, noon short, dusk long to the right, night none,
     mist a soft ring.
  5. The bases were laid in the story's order: an older base (moss, then cracks, then fresh) holds an earlier moment.
"""

TIMES = ['morning', 'noon', 'dusk', 'night', 'mist']
TIME_GR = {'morning': 'πρωί', 'noon': 'μεσημέρι', 'dusk': 'δειλινό', 'night': 'νύχτα', 'mist': 'ομίχλη'}

# the moments, in the story's order (the truths of EIDOLON_SCRIPT.md, a few split into their frozen images)
MOMENTS = {
    1: ('Ο γλύπτης', 'noon'),
    2: ('Ο όρος', 'dusk'),
    3: ('Το πρώτο πρωί', 'morning'),
    4: ('Το πέπλο', 'dusk'),
    5: ('Το όνομα στη βάρκα', 'noon'),
    6: ('Το τραγούδι', 'night'),
    7: ('Η μέρα χωρίς κύμα', 'morning'),
    8: ('Τα χίλια πρόσωπα', 'night'),
    9: ('Ο καθρέφτης', 'dusk'),
    10: ('Το λάθος', 'mist'),
    11: ('Ο Φύλακας', 'mist'),
    12: ('Η αρπαγή', 'mist'),
}

PERSONS = {
    'T1': 'Ο Θήρων, νέος',
    'T2': 'Ο Θήρων, γέρος',
    'F': 'Ο Φύλακας',
    'I': 'Η Ιόνη',
    'A': 'Η θεά',
    'P': 'Μια Πενθούσα',
    'O': 'Ο Παρατηρητής',
    'S': 'Η ψυχή της Ιόνης',
    'E': 'Εσύ',
}

POSE_GR = {'stand': 'όρθιο', 'kneel': 'γονατιστό', 'bend': 'σκυφτό', 'sit': 'καθιστό', 'arms': 'με τα χέρια ψηλά'}
HELD_GR = {'chisel': 'σμίλη', 'mirror': 'καθρέφτη', 'veil': 'πέπλο', 'lamp': 'λυχνάρι', 'none': 'τίποτα'}
FEET_GR = {'dust': 'σκόνη μαρμάρου', 'boat': 'πλώρη βάρκας', 'water': 'νερό', 'arms': 'σπασμένα χέρια',
           'shard': 'ένα θραύσμα γυαλιού', 'comb': 'μια χτένα', 'none': 'τίποτα'}
GAZE_GR = {'down': 'κάτω', 'up': 'ψηλά', 'none': 'κανέναν'}
AGE_GR = {2: 'με βρύα', 1: 'ραγισμένη', 0: 'καινούργια'}

# (person, moment) -> how the statue of that person in that moment is: pose, held, veil on the head, gaze, feet.
# gaze: a person id (looks at that person), or down / up / none.
R = lambda pose, held, veil, gaze, feet: dict(pose=pose, held=held, veil=veil, gaze=gaze, feet=feet)
ROWS = {
    ('T1', 1): R('bend', 'chisel', 0, 'I', 'dust'),
    ('I', 1): R('stand', 'none', 0, 'none', 'dust'),
    ('T1', 2): R('kneel', 'none', 0, 'A', 'none'),
    ('A', 2): R('stand', 'mirror', 0, 'T1', 'none'),
    ('I', 3): R('arms', 'none', 0, 'T1', 'none'),
    ('T1', 3): R('kneel', 'none', 0, 'I', 'none'),
    ('T1', 4): R('stand', 'veil', 0, 'down', 'none'),
    ('I', 4): R('sit', 'none', 1, 'T1', 'none'),
    ('I', 5): R('bend', 'chisel', 1, 'down', 'boat'),
    ('I', 6): R('sit', 'lamp', 1, 'up', 'none'),
    ('I', 7): R('bend', 'veil', 0, 'down', 'water'),
    ('A', 7): R('arms', 'none', 0, 'I', 'water'),
    ('T2', 8): R('stand', 'chisel', 0, 'E', 'dust'),
    ('A', 8): R('arms', 'none', 0, 'T2', 'dust'),
    ('P', 8): R('stand', 'none', 1, 'T2', 'dust'),
    ('E', 8): R('stand', 'none', 0, 'none', 'dust'),
    ('O', 8): R('stand', 'none', 1, 'none', 'water'),
    ('T2', 9): R('stand', 'mirror', 0, 'down', 'none'),
    ('A', 9): R('stand', 'none', 0, 'T2', 'arms'),
    ('T2', 10): R('stand', 'mirror', 0, 'E', 'none'),
    ('E', 10): R('arms', 'none', 0, 'up', 'shard'),
    ('F', 11): R('stand', 'mirror', 0, 'down', 'shard'),
    ('F', 12): R('stand', 'none', 0, 'S', 'water'),
    ('S', 12): R('stand', 'none', 0, 'E', 'comb'),
    ('E', 12): R('bend', 'none', 0, 'S', 'water'),
}

# the book: each moment told as the player reads it (it must say exactly what ROWS say; checked by eye and by the
# page, which draws the same table)
BOOK = {
    1: 'Στα Κύθηρα, το μεσημέρι. Ο νέος Θήρων, σκυφτός, σκαλίζει με τη σμίλη μια γυναίκα από λευκό μάρμαρο και την '
       'κοιτάζει. Εκείνη, η Ιόνη, στέκεται ακόμα πέτρα, όρθια, και δεν κοιτάζει κανέναν. Στα πόδια τους σκόνη μαρμάρου.',
    2: 'Στη Μήλο, στο δειλινό. Ο νέος Θήρων γονατίζει μπροστά στη θεά και την κοιτάζει. Η θεά, όρθια, κρατά τον '
       'καθρέφτη της και τον κοιτάζει.',
    3: 'Στα Κύθηρα, την αυγή. Η Ιόνη ζωντανεύει: ανοίγει τα χέρια ψηλά και κοιτάζει τον Θήρωνα. Ο νέος Θήρων, '
       'γονατιστός, την κοιτάζει.',
    4: 'Στο δειλινό. Ο νέος Θήρων, όρθιος, κρατά το πέπλο και κοιτάζει κάτω: δεν αντέχει το πρόσωπό της. Η Ιόνη, '
       'καθιστή, με το πέπλο στο κεφάλι, κοιτάζει εκείνον.',
    5: 'Ένα μεσημέρι, κρυφά, η Ιόνη παίρνει τη σμίλη του και χαράζει στη βάρκα της το όνομά της. Σκυφτή, με το πέπλο '
       'στο κεφάλι, κοιτάζει κάτω· στα πόδια της η πλώρη της βάρκας.',
    6: 'Τη νύχτα, καθιστή, με το πέπλο στο κεφάλι, η Ιόνη τραγουδά στο φως του λυχναριού και κοιτάζει ψηλά.',
    7: 'Ένα πρωί το Αιγαίο έμεινε ακίνητο. Η Ιόνη, σκυφτή, κρατά στο χέρι το πέπλο που σήκωσε και κοιτάζει κάτω, στο '
       'νερό. Η θεά, με τα χέρια ψηλά, κρατά τη θάλασσα ακίνητη και κοιτάζει την Ιόνη. Στα πόδια τους νερό.',
    8: 'Νύχτα στο εργαστήρι. Ο γέρος Θήρων, όρθιος, σκαλίζει με τη σμίλη το τελευταίο άγαλμα και το κοιτάζει: είσαι '
       'εσύ, όρθια, μισή, και δεν κοιτάζεις κανέναν. Η θεά, με τα χέρια ψηλά, δίνει πνοή στα αγάλματα και κοιτάζει '
       'τον Θήρωνα. Μια Πενθούσα σηκώνεται όρθια, με πέπλο, και κοιτάζει τον Θήρωνα. Παντού σκόνη μαρμάρου. '
       'Ο Παρατηρητής, όρθιος, με πέπλο, ριγμένος στη θάλασσα, δεν κοιτάζει κανέναν· στα πόδια του νερό.',
    9: 'Στη Μήλο, στο δειλινό. Ο γέρος Θήρων, όρθιος, παίρνει τον καθρέφτη της θεάς και κοιτάζει κάτω, μέσα του. Η θεά, '
       'όρθια, τον κοιτάζει· τα χέρια της σπάνε και πέφτουν στα πόδια της.',
    10: 'Στον ναό μέσα στην ομίχλη. Ο γέρος Θήρων, όρθιος, κρατά τον καθρέφτη και κοιτάζει εσένα, το μισό άγαλμα. Μπαίνει '
        'μέσα σου η εικόνα: ανοίγεις τα χέρια ψηλά και κοιτάζεις ψηλά. Ένα θραύσμα πέφτει στα πόδια σου.',
    11: 'Στην ομίχλη, ο Θήρων κοιτάζει κάτω, μέσα στον καθρέφτη που κρατά, και ο καθρέφτης τον κρατά: όρθιος, γίνεται ο '
        'Φύλακας. Στα πόδια του θραύσματα γυαλιού.',
    12: 'Στην ομίχλη, ο Φύλακας, όρθιος, τραβά την ψυχή της Ιόνης μέσα στο νερό και την κοιτάζει. Εκείνη, όρθια, γυρίζει το '
        'λείο πρόσωπό της προς εσένα· της πέφτει η χτένα. Εσύ, σκυφτή, απλώνεις το χέρι και την κοιτάζεις· στα πόδια σου νερό.',
}
