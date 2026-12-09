"""Rebuild the offline Arena page from its source HTML, CSS and scripts."""
from pathlib import Path
import re,sys
root=Path(__file__).resolve().parents[1]
html=(root/'arena.html').read_text().replace('<link rel="stylesheet" href="arena.css">','<style>'+ (root/'arena.css').read_text()+'</style>')
html=re.sub(r'<script src="([^"]+)"></script>',lambda m:'<script>'+ (root/m[1]).read_text()+'</script>',html)
out=root/'arena-play.html'
if '--check' in sys.argv:
    if out.read_text()!=html:raise SystemExit('Standalone page is stale; run scripts/build-standalone.py')
    print('Standalone page matches source.')
else:out.write_text(html)
