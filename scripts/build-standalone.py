"""Build or verify both self-contained game entry points."""
from pathlib import Path
import re, sys
root = Path(__file__).resolve().parents[1]
for source, css, target in [('arena.html', 'arena.css', 'arena-play.html'), ('index.html', 'style.css', 'play.html')]:
    html = (root/source).read_text().replace(f'<link rel="stylesheet" href="{css}">', '<style>'+ (root/css).read_text()+'</style>')
    html = re.sub(r'<script src="([^"]+)"></script>', lambda m: '<script>'+ (root/m[1]).read_text()+'</script>', html)
    out = root/target
    if '--check' in sys.argv:
        if out.read_text()!=html:
            raise SystemExit(f'{target} is stale; run scripts/build-standalone.py')
        print(f'{target} matches source.')
    else:
        out.write_text(html)
