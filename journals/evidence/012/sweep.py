"""Vary steering timing alone in an already recorded ride. Run with the game root as cwd."""
from pathlib import Path
import struct, re, subprocess, tempfile
base=Path('games/bellflower-pass/evidence')
def run(line,delta,tmp):
    original=list(struct.iter_unpack('<6f',(base/(line+'.pad')).read_bytes()))
    buf=bytearray()
    for i,step in enumerate(original[:4800]):
        # Delay (>0) or advance (<0) the entire steering trace after CP1.
        # Leave throttle, brake, sprint, button edges and sample count alone.
        sample=step if i<2520 else (*original[max(2520,i-delta)][:2],*step[2:])
        buf.extend(struct.pack('<6f', *sample))
    pad=tmp/'probe.pad'
    pad.write_bytes(buf)
    cmd=['build/host/bellflower-pass','--replay',str(pad),'--snapshot','4800',str(tmp/'last.bmp')]
    def state(tick):
        cmd[-2]=str(tick)
        obs=subprocess.check_output(cmd,text=True)
        return [int(re.search(k+r'=([0-9]+)',obs)[1]) for k in ['cp','crashes','reason','bank','split']]
    cp,crashes,reason,bank,split=state(4800)
    if cp>=2:
        # There are no retry edges before tick 4800. Inspect the crossing
        # itself so a later fall cannot erase a successful shortcut.
        assert state(bank)[:2]==[2,0]
        return ['yes',str(bank-2520),'0',str(crashes)]
    return ['no','',str(reason),str(crashes)]
print('line,shift_ticks,shift_ms,clean_cp2,section_ticks,pre_cp2_failure_code,crashes_at_4800')
with tempfile.TemporaryDirectory() as d:
    for line in ['cut','safe']:
        for delta in [-60,-48,-36,-30,-24,-18,-12,-6,0,6,12,18,24,30,36,48,60]:
            print(','.join([line,str(delta),str(round(delta*1000/120)),*run(line,delta,Path(d))]))
