"""side-by-side frames of a solution, for the ideas file"""
import wake_trial as wt, veils_trial as vt

def side(frames, titles, per=4, gap='   '):
    out = []
    for i in range(0, len(frames), per):
        fs = frames[i:i + per]; ts = titles[i:i + per]
        w = [max(len(l) for l in f) for f in fs]
        out.append(gap.join(t.ljust(wi) for t, wi in zip(ts, w)).rstrip())
        for r in range(max(len(f) for f in fs)):
            out.append(gap.join((f[r] if r < len(f) else '').ljust(wi) for f, wi in zip(fs, w)).rstrip())
        out.append('')
    return '\n'.join(out)

def wake_frames(rows):
    b = wt.Board(rows); r = wt.analyse(b); st = (b.S, b.rough0)
    fr = [[l.strip() for l in wt.show(b, st).split('\n')]]; ti = ['start']
    for i, d in enumerate(r['path']):
        k, n, info = wt.move(b, st, d)
        if k == 'win': ti[-1] += ''; fr.append(['', '  %d %s: onto the' % (i + 1, wt.D4[d]), '  ring, win']); ti.append(''); break
        st = n; fr.append([l.strip() for l in wt.show(b, st).split('\n')])
        ti.append('%d %s%s' % (i + 1, wt.D4[d], ' (wake stops her)' if info == 'stopped by wake' else ''))
    return side(fr, ti)

def veil_frames(rows):
    b = vt.Board(rows); r = vt.analyse(b); st = vt.start(b)
    fr = [[l.strip() for l in vt.show(b, st).split('\n')]]; ti = ['start']
    for i, d in enumerate(r['path']):
        k, n, ev = vt.move(b, st, d)
        if k == 'win': fr.append(['', '  %d %s: the ring' % (i + 1, vt.D4[d]), '  takes her']); ti.append(''); break
        st = n; fr.append([l.strip() for l in vt.show(b, st).split('\n')]); ti.append('%d %s %s' % (i + 1, vt.D4[d], ev or ''))
    return side(fr, ti, per=5)

if __name__ == '__main__':
    print(wake_frames(['#S###', '#~~~#', '#o~~#', '#~~~#', '##G##']))
    print(veil_frames(['Voooo', 'GoBoo', 'ooooo', 'oBSoV']))
