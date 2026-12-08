import sys, re, html, os

src = sys.stdin.read()
m = re.search(r'<span class="lang-ja">(.*?)</span>\s*<span class="lang-en">', src, re.S)
body = m.group(1) if m else src

def grab(tag):
    return re.findall(r'<h3>' + tag + r'\s*(\d+)\s*</h3>\s*<pre[^>]*>(.*?)</pre>', body, re.S)

def clean(s):
    # LF only: CRLF from the page would leave a trailing \r for getline
    return html.unescape(s).replace('\r\n', '\n').replace('\r', '\n').lstrip('\n')

ins, outs = grab('入力例'), grab('出力例')
os.makedirs('test', exist_ok=True)
for k, s in ins:
    open(f'test/sample-{k}.in', 'w').write(clean(s))
for k, s in outs:
    open(f'test/sample-{k}.out', 'w').write(clean(s))
print(f'{len(ins)} samples saved')