# The boards, each proven by mirror_trial.py. World 0 is the island (its own mirror is "Ν", the goddess's); world 1
# is the small world "α". 'mirrors'[k] is mirror k's stand at the start (world, x, y), or None if in her hands.
# 'needs' names the move every winning way must make (checked by the solver: with it forbidden, no way wins):
#   ('enter', k, w)  going into mirror k while she is in world w
#   ('exit', w, s)   stepping out of world w while its mirror stands in world s
BOARDS = [
    {
        'name': 'Το νησί μέσα στον καθρέφτη',
        'idea': 'Inside the small mirror stands the mirror of your own island: go into it and you come out at the island\'s threshold, across the water.',
        'worlds': [
            {'name': 'Νησί', 'rows': ["S.<~GT"], 'out': 'R'},
            {'name': 'α', 'rows': ["T.<"], 'out': 'L'},
        ],
        'mirrors': [(1, 2, 0), (0, 2, 0)],
        'way': 'RRRRL',
        'idea_el': 'Μέσα στον μικρό καθρέφτη στέκεται ο καθρέφτης του δικού σου νησιού: μπαίνοντας σε αυτόν, ξαναβγαίνεις στο νησί, στο κατώφλι του, απέναντι.',
        'needs': ('enter', 0, 1),
    },
    {
        'name': 'Βγες από το νησί',
        'idea': 'The island\'s threshold leads into the world that holds its mirror; that world\'s threshold leads to wherever you set its mirror: set it from behind, across the strait.',
        'worlds': [
            {'name': 'Νησί', 'rows': ["~.v~~~",
                                      "TS.>.G",
                                      "~.~~~~"], 'out': 'L'},
            {'name': 'α', 'rows': ["T.<"], 'out': 'L'},
        ],
        'mirrors': [(1, 2, 0), (0, 2, 0)],
        'way': 'URDRRLLLLLR',
        'idea_el': 'Βγαίνοντας από το νησί βρίσκεσαι στον κόσμο που κρατά τον καθρέφτη του· βγαίνοντας κι από εκεί, βρίσκεσαι όπου έστησες εκείνον τον καθρέφτη. Από πίσω τον στήνεις, από μπροστά βγαίνεις.',
        'needs': ('exit', 1, 0),
    },
    {
        'name': 'Το νησί στα χέρια σου',
        'idea': 'You hold your own island: set it inside α, and stepping out of the island brings you into α, in front of where you set it.',
        'worlds': [
            {'name': 'Νησί', 'rows': ["~~~v",
                                      "TS.."], 'out': 'L'},
            {'name': 'α', 'rows': ["T.~~~",
                                   "~.>.G"], 'out': 'L'},
        ],
        'mirrors': [None, (0, 3, 0)],
        'way': 'RRURDRULLLLLLR',
        'idea_el': 'Κρατάς το νησί σου. Στήσε το μέσα σε άλλον κόσμο, και το κατώφλι του νησιού βγάζει εκεί, μπροστά του.',
        'needs': ('exit', 0, 1),
    },
    {
        'name': 'Το νησί μέσα στο νησί',
        'idea': 'Set the island\'s mirror on the island itself: stepping out of the island, you come out on the island, in front of its mirror, across the strait.',
        'worlds': [
            {'name': 'Νησί', 'rows': ["~~~v~~~",
                                      "T..S>.G"], 'out': 'L'},
            {'name': 'α', 'rows': ["T.v",
                                   "~.."], 'out': 'L'},
        ],
        'mirrors': [(1, 2, 0), (0, 3, 0)],
        'way': 'URRLLRLLLLR',
        'idea_el': 'Ο καθρέφτης του νησιού μπορεί να σταθεί πάνω στο ίδιο το νησί: βγαίνεις από το νησί και βρίσκεσαι πάλι πάνω του, απέναντι.',
        'needs': ('exit', 0, 0),
    },
    {
        'name': 'Μέσα σε ό,τι κρατάς',
        'idea': 'Put the island inside α, take α, and step out of the island: you are inside the world you hold. Set α inside itself, and its threshold leads to its own stand, on the ring\'s side.',
        'worlds': [
            {'name': 'Νησί', 'rows': ["..<..T",
                                      "S.~~~~",
                                      "^.~~~~"], 'out': 'R'},
            {'name': 'α', 'rows': ["T.<~~",
                                   "~.>.G"], 'out': 'L'},
        ],
        'mirrors': [(0, 0, 2), (0, 2, 0)],
        'way': 'RDLUURRRRLLLRRRDRULLR',
        'idea_el': 'Με το νησί μέσα στο α και το α στα χέρια σου, βγαίνοντας από το νησί βρίσκεσαι μέσα στον κόσμο που κρατάς. Στημένο μέσα στον εαυτό του, το κατώφλι του α βγάζει μπροστά στη βάση του.',
        'needs': ('exit', 1, 1),
    },
]
