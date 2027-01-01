"""Audit a strict run_1tib.py result from its recorded counters and WinUSB logs."""
import argparse
import csv
from datetime import datetime
from pathlib import Path
import re

def verify(folder):
    def check(condition, why):
        if not condition:
            raise ValueError(why)
    log = (folder/'run.txt').read_text(encoding='utf-8')
    pnp = (folder/'pnp.txt').read_text(encoding='utf-8').splitlines()
    check('continue-in31 False' in log and not any(token in log for token in
          ('continue-in31 True', 'FAIL', 'ResetPipe', 'Traceback', 'Recovered')), 'failure/recovery mode')
    check(len(list(folder.glob('part-*')))==1, 'multiple segments')
    check('COMPLETE batches 128 verified GiB 1024 failures 0' in log, 'no clean completion')
    check('Final B0 OUT IN 0 2048' in log, 'final FPGA counters')
    ports = re.findall(r'port (\d+) flags 0x[0-9a-f]+ Gen (\d+)', log)
    check(len(ports) == 4 and len(set(ports)) == 1 and ports[0][1] == '2', 'Gen 2 checks')
    check("Starting beat indices {'IN': 0, 'OUT': 0}" in log, 'initial counters')
    match = re.search(r'Continuous result PASS samples (\d+)$',log.rstrip())
    check(match and int(match[1])>0 and len(pnp)==2, 'PnP change or missing PASS')
    check('samples '+match[1]+' changed_or_missing False' in pnp[-1], 'PnP mismatch')
    check(pnp[0].split(' ',1)[1] in log.splitlines()[0], 'arrival mismatch')
    entries = re.findall(r'VERIFIED (IN|OUT) ([0-9.]+) MB/s (\d+) (\d+)',log)
    batches = re.findall(r'^(\S+) 1TiB (\d+) (IN|OUT) 8192 MiB q 8$', log, re.M)
    with (folder/'part-01/rounds.csv').open(encoding='utf-8', newline='') as f:
        rows = list(csv.DictReader(f))
    check(len(rows)==len(entries)==len(batches)==128, 'incomplete run')
    check(datetime.fromisoformat(pnp[0].split()[0]) <= datetime.fromisoformat(rows[0]['start'])
          and datetime.fromisoformat(pnp[-1].split()[0]) >= datetime.fromisoformat(rows[-1]['end']),
          'PnP coverage')
    counts = {'OUT':0,'IN':2048}
    elapsed = {'IN':[], 'OUT':[]}
    last = None
    for i,r in enumerate(rows):
        direction = ('IN','OUT')[i%2]
        check(batches[i] == (r['start'], str(i+1), direction), f'batch log at {i+1}')
        check((r['gen'],r['stage'],r['direction'],int(r['round']),int(r['MiB']),int(r['queue'])) ==
              ('2','1TiB',direction,i+1,8192,8),f'plan at {i+1}')
        seconds = float(r['seconds'])
        rate = float(r['MBps'])
        start,end = map(datetime.fromisoformat,(r['start'],r['end']))
        check((not last or start>=last) and end>start and seconds>0, 'timestamps')
        last=end
        check(abs(rate-2**33/seconds/1e6)<0.001,'transfer speed')
        elapsed[direction].append(seconds)
        counts[direction] = (counts[direction]+2**30) % 2**32
        check((int(r['OUT_consumed']),int(r['IN_generated'])) == (counts['OUT'],counts['IN']),f'B0 at {i+1}')
        d,mb,out,gen=entries[i]
        check((d,float(mb),int(out),int(gen))==(direction,rate,counts['OUT'],counts['IN']), 'log/CSV mismatch')
    for d,t in elapsed.items():
        print(f'{d} {len(t)*8} GiB, mean={len(t)*2**33/sum(t)/1e6:.2f}, min={2**33/max(t)/1e6:.2f} MB/s')
    print(f'PASS 1 TiB, {match[1]} PnP samples, wall time {last-datetime.fromisoformat(rows[0]["start"])}')

if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder', type=Path, nargs='+', help='run_1tib.py output folder(s)')
    for folder in parser.parse_args().folder:
        print(folder.name)
        verify(folder)
