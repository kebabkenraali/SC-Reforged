from pathlib import Path
import re

root = Path(r'C:\AI_Projektit\strike commander')
out = root / 'dokumentaatio.txt'
original = out.read_text(encoding='utf-8')

# Current source list from existing FILE: sections
sections = re.findall(r'^FILE: (.+)$', original, re.M)
sources = list(sections)


def excluded(rel: str) -> bool:
    low = rel.lower()
    if low.startswith('docs\\dekompilu\\'):
        return True
    if low in ('stdout.txt', 'stderr.txt', 'dokumentaatio.txt'):
        return True
    return False


# Scan candidate areas for documentation not yet listed
candidates = set()
for pat in ['*.md', '*.txt']:
    for f in root.glob(pat):
        rel = str(f.relative_to(root))
        if not excluded(rel):
            candidates.add(rel)
for pat in ['docs/**/*.md', 'docs/**/*.txt']:
    for f in root.glob(pat):
        rel = str(f.relative_to(root))
        if not excluded(rel):
            candidates.add(rel)
for f in (root / '.opencode' / 'reports').glob('*.md'):
    rel = str(f.relative_to(root))
    if not excluded(rel):
        candidates.add(rel)

existing = set(s.lower() for s in sources)
added = []
for rel in sorted(candidates):
    if rel.lower() not in existing:
        if (root / rel).exists():
            sources.append(rel)
            added.append(rel)

# Drop sources that no longer exist on disk
sources = [p for p in sources if (root / p).exists()]
sources.sort(key=lambda p: p.lower())

listed_block = '\n'.join('  - ' + p for p in sources)
header = (
    'STRIKE COMMANDER REFORGED - KAIKKI DOKUMENTAATIO\n'
    + '=' * 45 + '\n\n'
    + 'Yhdistetty tiedostosta:\n\n'
    + listed_block
    + '\n\n'
)

sep = '=' * 70 + '\n'
parts = []
for source in sources:
    body = (root / source).read_text(encoding='utf-8').rstrip('\n')
    parts.append(sep + 'FILE: ' + source + '\n' + sep + body + '\n\n')
result = header + ''.join(parts)

target = root / 'tmp' / 'dokumentaatio.NEW.txt'
with target.open('w', encoding='utf-8', newline='\n') as f:
    f.write(result)
print('sources', len(sources))
print('added', added)
print('output_bytes', len(result.encode('utf-8')))
print('original_bytes', len(original.encode('utf-8')))
