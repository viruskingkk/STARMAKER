"""Prepare GitHub Pages from a Godot Web export (index.html, index.js, index.pck, index.wasm).
Run: python3 scripts/build_pages.py /path/to/export docs
"""
from pathlib import Path
import sys, shutil
src=Path(sys.argv[1]); dst=Path(sys.argv[2]); dst.mkdir(parents=True,exist_ok=True)
assets=dst/'assets'
if assets.exists():shutil.rmtree(assets)
assets.mkdir()
sizes={}
for name in ('index.wasm','index.pck'):
    parts=[]
    with (src/name).open('rb') as f:
        i=0
        while data:=f.read(5*1024*1024):
            part=f'{name}.{i:02}.bin'
            (assets/part).write_bytes(data)
            parts.append({'file':part,'bytes':len(data)})
            i+=1
    sizes[name]=parts
for f in src.iterdir():
    if f.name not in ('index.wasm','index.pck','index.html'):
        shutil.copy2(f,dst/f.name)
import json
loader="""<script>
/* Serve large Godot resources in small files for GitHub Pages. */
(() => {
 const manifest = MANIFEST;
 const original = window.fetch.bind(window);
 window.fetch = async (url, opts) => {
   const raw = typeof url === 'string' ? url : (url instanceof URL ? url.href : url.url);
   const parsed = new URL(raw, document.baseURI);
   const name = parsed.pathname.split('/').pop();
   if (!manifest[name] || parsed.origin !== location.origin) return original(url, opts);
   const chunks = await Promise.all(manifest[name].map(async part => {
     const response = await original(new URL('assets/'+part.file+'?v=0.8.23', document.baseURI));
     if (!response.ok) throw Error('載入遊戲資料失敗：'+part.file);
     const bytes = await response.arrayBuffer();
     if (bytes.byteLength !== part.bytes) throw Error('遊戲資料不完整：'+part.file);
     return bytes;
   }));
   const blob = new Blob(chunks, {type:name.endsWith('.wasm')?'application/wasm':'application/octet-stream'});
   return new Response(blob, {headers:{'Content-Type':blob.type,'Content-Length':String(blob.size)}});
 };
})();
</script>""".replace('MANIFEST',json.dumps(sizes,separators=(',',':')))
html=(src/'index.html').read_text(encoding='utf-8').replace('<html lang="en">','<html lang="zh-Hant">')
html=html.replace('<title>星途製作人 STARMAKER</title>','<title>星途製作人 STARMAKER v0.8.23</title>')
html=html.replace('<head>','<head>\n'+loader,1)
# Offer the desktop release if WebGL 2 is unavailable.
html=html.replace("displayFailureNotice(missingMsg + missing.join('\\n'));",r"""if (missing.some(item => /WebGL2/i.test(item))) {
                setStatusNotice('星途製作人  /  STARMAKER\n此瀏覽器目前無法使用 WebGL 2。\n請使用支援 WebGL 2 的瀏覽器，或下載桌面版。');
                Object.assign(statusNotice.style,{background:'#251d3a',border:'1px solid #736185',color:'#eee8fa',padding:'2rem',lineHeight:'2',borderRadius:'18px'});
                const link = document.createElement('a');
                link.href='https://github.com/viruskingkk/STARMAKER/releases/tag/v0.8.23-desktop';
                link.textContent='下載 Windows 或 macOS 版  ›';
                Object.assign(link.style,{display:'inline-block',marginTop:'1rem',padding:'0.5rem 1.5rem',background:'#ffdb96',color:'#271d37',borderRadius:'12px',textDecoration:'none'});
                statusNotice.appendChild(link);
                setStatusMode('notice');
                initializing=false;
            } else {
                displayFailureNotice(missingMsg + missing.join('\n'));
            }""")
(dst/'index.html').write_text(html,encoding='utf-8')
(dst/'.nojekyll').touch()
print('Prepared',dst, {n:len(p) for n,p in sizes.items()})
