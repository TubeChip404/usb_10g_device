#!/usr/bin/env python3
"""Summarize the AX7325 5+64+64 system ILA capture. Does not access the board."""
import argparse
import csv
from collections import Counter
from itertools import groupby
from pathlib import Path
import re


def load(path):
    # Vivado can split the three vectors into subnets and give these pieces
    # unrelated names. Columns stay in physical probe and low-to-high order.
    with path.open(encoding='utf-8-sig', newline='') as stream:
        rows = csv.reader(stream)
        names, radix = next(rows), next(rows)
        widths = []
        for name in names[3:]:
            m = re.search(r'\[(\d+):(\d+)\]$', name)
            widths.append(1 if not m else abs(int(m[1]) - int(m[2])) + 1)
        if sum(widths) != 133 or len(radix) != len(names) or any(s != 'HEX' for s in radix[3:]):
            raise ValueError('Need 133 bits of HEX data from ila_sys (LTSSM, PHY, top)')
        samples = []
        for i, row in enumerate(rows):
            if len(row) != len(names) or int(row[0]) != i or int(row[1]) != i:
                raise ValueError(f'Non-contiguous / multi-window capture at sample {i}')
            shift = bits = 0
            for field, width in zip(row[3:], widths):
                value = int(field, 16)
                if value >= (1 << width):
                    raise ValueError(f'Wrong column width at sample {i}')
                bits |= value << shift
                shift += width
            samples.append((bits & 31, bits >> 69))
        return samples


def inspect(samples):
    if not samples:
        raise ValueError('No samples')
    print('LTSSM states (cycles):', dict(Counter(st for st, _ in samples)))
    def in_gen2_u0(sample):
        st, top = sample
        return st == 6 and bool(top & (1 << 8))
    windows = [list(g) for good, g in groupby(enumerate(samples), key=lambda x: in_gen2_u0(x[1])) if good]
    if not windows:
        raise ValueError('No Gen 2 U0 interval')
    for window in windows:
        base = window[0][0]
        top = [t for _, (_, t) in window]
        if len(top) < 128:
            continue
        print(f'U0 [{base}..{base+len(top)-1}]: overlap={sum(t >> 62 == 3 for t in top)} cycles')
        for lane, name in ((62, 'OUT/RX'), (63, 'IN/TX')):
            runs, starts = Counter(), []
            for high, g in groupby(enumerate(top), key=lambda item: (item[1] >> lane) & 1):
                if high:
                    pts = list(g)
                    runs[len(pts)] += 1
                    if pts[0][0] != 0:  # first interval may start inside a packet
                        starts.append(pts[0][0])
            intervals = Counter(b - a for a, b in zip(starts, starts[1:]))
            print(f'  {name}: high run lengths {dict(sorted(runs.items()))}; start intervals {dict(sorted(intervals.items()))}')
        # Only in-order, consecutive header samples. LC is masked when RX is
        # valid; never interpret the muxed bus as TX data in those cycles.
        acks = []
        for i in range(len(top)-4):
            if (top[i] >> 22) & 15 != 15 or (top[i] >> 30) & 0xffffffff != 0xf7fbfbfb:
                continue
            if not all(t & (1 << 19) for t in top[i:i+5]):
                continue
            dw0, dw1 = [(t >> 30) & 0xffffffff for t in top[i+1:i+3]]
            if (dw0 & 31) == 4 and (dw1 & 0xf8f) == 0x181:
                acks.append((base+i, (dw1 >> 21) & 31, (dw1 >> 16) & 31))
        print('  observed EP1 IN ACK NumP histogram:', dict(sorted(Counter(a[2] for a in acks).items())))
        print('  window increases (sample, seq, NumP):', [b for a,b in zip(acks,acks[1:]) if b[2] > a[2]])


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('capture', type=Path)
    inspect(load(parser.parse_args().capture))
