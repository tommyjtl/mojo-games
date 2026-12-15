"""Recompute the rate-card scenarios from the sanitized usage deltas.

No credentials, transcripts, network calls or third-party packages required.
Run python3 journals/evidence/012/costs.py from the repository.
"""
import csv
from pathlib import Path

data = Path(__file__).parent
with (data / 'usage.csv').open() as f:
    rows = list(csv.DictReader(f))


def price(fresh, cached, output):
    a, b, c = (16, .80, 60) if fresh + cached > 272_000 else (8, .40, 40)
    return (fresh * a + cached * b + output * c) / 1_000_000


def counters(row):
    return tuple(int(row[k]) for k in ('fresh_input', 'cached_input', 'output'))


def report(label, group):
    total = sum(price(*counters(r)) for r in group)
    fresh, cached, output = map(sum, zip(*(counters(r) for r in group)))
    print(f'{label:25} {fresh:>8,} {cached:>12,} {output:>8,}  ${total:.6f}')
    return total


print('Standard API illustration. These are not invoiced charges.')
print('                              fresh       cached   output   equivalent')
for r in rows:
    assert abs(price(*counters(r)) - float(r['standard_api_proxy_usd'])) < 1e-7
report('First submission', rows[:16])
report('First compile recovery', rows[16:20])
report('Through graybox', rows[:23])
report('Through integrated view', rows[:40])
mac = report('Through Mac delivery', [r for r in rows if int(r['phase']) <= 6])
board = [r for r in rows if int(r['phase']) > 6]
report('Board follow-up', board)
report('All', rows)
print('Counterfactual handoff. Assume a common cached prefix, unchanged work and no rereads.')
prefix = min(counters(r)[1] for r in board)
for handoff in (8_000, 16_000, 32_000, 64_000):
    total = 0
    for i, r in enumerate(board):
        a, b, c = counters(r)
        total += price(a + (0 if i else handoff), b - prefix + (handoff if i else 0), c)
    print(f'{handoff:,} fresh on first board request, cached thereafter. Board ${total:.4f}, combined ${mac+total:.4f}')
print('Separate small-task sensitivity example, short context, no cache or tools.')
review = price(4000, 0, 350)
direct = price(8000, 0, 1500) + review
for name, a, b in [('GLM 5.3 Flash', .15, .50), ('DeepSeek V4.1 Flash 1017', .30, 1.20), ('GLM 5.3', 1.40, 4.40)]:
    first = (8000 * a + 1500 * b) / 1_000_000
    print(f'{name}: worker ${first:.5f}, with review ${first+review:.5f}, break-even {(first+review)/direct:.1%}')
