#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""LAWindows - noi nhan thong ke an danh (chi dung thu vien chuan, chay duoc Python 3.6 / CentOS 7).

POST /ping   : LAWindows gui moi ngay toi da mot lan (JSON: id ngau nhien, phien ban, ban Windows, RAM, CPU, ngon ngu).
GET  /ping   : tra "LAWindows stats OK" (de kiem tra).
GET  /       : trang tong hop  - chi khi Caddy them header X-Lawstats-Admin (chi dat o site Tailscale).
GET  /api/summary : so lieu dang JSON (cung dieu kien nhu trang tong hop).

Khong luu dia chi IP. Du lieu: SQLite (mac dinh /var/lib/lawstats/stats.db).
"""
import datetime
import html
import json
import os
import re
import sqlite3
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from socketserver import ThreadingMixIn

HOST = os.environ.get('LAWSTATS_HOST', '127.0.0.1')
PORT = int(os.environ.get('LAWSTATS_PORT', '8791'))
DB = os.environ.get('LAWSTATS_DB', '/var/lib/lawstats/stats.db')
TZ = datetime.timezone(datetime.timedelta(hours=7))  # gio Viet Nam
ADMIN_HEADER = 'X-Lawstats-Admin'
MAX_BODY = 2048
ID_RE = re.compile(r'^[0-9a-f]{32}$')
SAFE_RE = re.compile(r'[^A-Za-z0-9 ._\-]')

_lock = threading.Lock()
_rate = {}  # han muc theo dia chi (chi trong bo nho, khong ghi ra dia)


def now_local():
    return datetime.datetime.now(TZ)


def db():
    con = sqlite3.connect(DB, timeout=15)
    con.row_factory = sqlite3.Row
    return con


def init_db():
    d = os.path.dirname(DB)
    if d and not os.path.isdir(d):
        os.makedirs(d, exist_ok=True)
    with db() as con:
        con.executescript('''
        PRAGMA journal_mode=WAL;
        CREATE TABLE IF NOT EXISTS machines (
            id TEXT PRIMARY KEY, first_seen TEXT NOT NULL, last_seen TEXT NOT NULL, last_day TEXT NOT NULL,
            version TEXT, build TEXT, winver TEXT, edition TEXT, arch TEXT, ram INTEGER, cpu INTEGER, lang TEXT,
            days INTEGER NOT NULL DEFAULT 1);
        CREATE TABLE IF NOT EXISTS daily (day TEXT PRIMARY KEY, active INTEGER NOT NULL DEFAULT 0, new INTEGER NOT NULL DEFAULT 0);
        CREATE INDEX IF NOT EXISTS ix_machines_last ON machines(last_seen);
        ''')


def clean(v, n=40):
    return SAFE_RE.sub('', '' if v is None else str(v))[:n]


def num(v):
    try:
        x = int(round(float(v)))
        return x if 0 <= x < 100000 else None
    except (TypeError, ValueError):
        return None


def record(d):
    """Ghi mot lan gui. Tra ve True neu hop le."""
    mid = str(d.get('id', ''))
    if not ID_RE.match(mid):
        return False
    t = now_local()
    ts = t.strftime('%Y-%m-%d %H:%M:%S')
    day = t.strftime('%Y-%m-%d')
    vals = (clean(d.get('v')), clean(d.get('build')), clean(d.get('ver')), clean(d.get('ed')),
            clean(d.get('arch')), num(d.get('ram')), num(d.get('cpu')), clean(d.get('lang')))
    with _lock, db() as con:
        row = con.execute('SELECT last_day, days FROM machines WHERE id=?', (mid,)).fetchone()
        is_new = row is None
        first_today = is_new or row['last_day'] != day
        if is_new:
            con.execute('INSERT INTO machines (id, first_seen, last_seen, last_day, version, build, winver, edition, arch, ram, cpu, lang, days) '
                        'VALUES (?,?,?,?,?,?,?,?,?,?,?,?,1)', (mid, ts, ts, day) + vals)
        else:
            con.execute('UPDATE machines SET last_seen=?, last_day=?, version=?, build=?, winver=?, edition=?, arch=?, ram=?, cpu=?, lang=?, days=? WHERE id=?',
                        (ts, day) + vals + (row['days'] + (1 if first_today else 0), mid))
        if first_today:
            con.execute('INSERT OR IGNORE INTO daily (day, active, new) VALUES (?,0,0)', (day,))
            con.execute('UPDATE daily SET active=active+1, new=new+? WHERE day=?', (1 if is_new else 0, day))
    return True


def summary():
    t = now_local()

    def since(days):
        return (t - datetime.timedelta(days=days)).strftime('%Y-%m-%d %H:%M:%S')

    with db() as con:
        one = lambda q, *a: con.execute(q, a).fetchone()[0]
        s30 = since(30)
        res = {
            'generated': t.strftime('%Y-%m-%d %H:%M:%S'),
            'total': one('SELECT COUNT(*) FROM machines'),
            'active_1d': one('SELECT COUNT(*) FROM machines WHERE last_seen>=?', since(1)),
            'active_7d': one('SELECT COUNT(*) FROM machines WHERE last_seen>=?', since(7)),
            'active_30d': one('SELECT COUNT(*) FROM machines WHERE last_seen>=?', s30),
            'new_30d': one('SELECT COUNT(*) FROM machines WHERE first_seen>=?', s30),
            'by_version': [dict(r) for r in con.execute(
                'SELECT version, COUNT(*) n FROM machines WHERE last_seen>=? GROUP BY version ORDER BY n DESC', (s30,))],
            'by_windows': [dict(r) for r in con.execute(
                "SELECT winver, build, COUNT(*) n FROM machines WHERE last_seen>=? GROUP BY winver, build ORDER BY n DESC", (s30,))],
            'by_ram': [dict(r) for r in con.execute(
                "SELECT CASE WHEN ram IS NULL THEN '?' WHEN ram<=4 THEN '<= 4 GB' WHEN ram<=8 THEN '5-8 GB' WHEN ram<=16 THEN '9-16 GB' ELSE '> 16 GB' END grp, "
                "COUNT(*) n FROM machines WHERE last_seen>=? GROUP BY grp ORDER BY MIN(COALESCE(ram,0))", (s30,))],
            'daily': [dict(r) for r in con.execute('SELECT day, active, new FROM daily ORDER BY day DESC LIMIT 60')],
        }
    return res


def page(s):
    e = html.escape

    def table(rows, cols, heads):
        h = ''.join('<th>%s</th>' % e(x) for x in heads)
        b = ''.join('<tr>%s</tr>' % ''.join('<td>%s</td>' % e(str(r.get(c) if r.get(c) not in (None, '') else '–')) for c in cols) for r in rows)
        return '<table><tr>%s</tr>%s</table>' % (h, b or '<tr><td colspan="%d">Chưa có dữ liệu</td></tr>' % len(cols))

    days = list(reversed(s['daily']))
    mx = max([d['active'] for d in days] + [1])
    w = max(len(days), 1)
    bars = ''.join('<rect x="%d" y="%.1f" width="%d" height="%.1f"><title>%s: %d máy (%d mới)</title></rect>' % (
        i * 12, 120 - 110.0 * d['active'] / mx, 9, 110.0 * d['active'] / mx, e(d['day']), d['active'], d['new']) for i, d in enumerate(days))
    cards = ''.join('<div class="c"><b>%d</b><span>%s</span></div>' % (s[k], e(t)) for k, t in (
        ('active_1d', 'Hoạt động 24 giờ'), ('active_7d', 'Hoạt động 7 ngày'), ('active_30d', 'Hoạt động 30 ngày'),
        ('new_30d', 'Máy mới 30 ngày'), ('total', 'Tổng số máy từng dùng')))
    return '''<!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>LAWindows – Thống kê</title><style>
body{font:14px system-ui,Segoe UI,sans-serif;margin:24px;background:#f4f6f8;color:#1f2933}h1{font-size:22px;margin:0 0 4px}
.s{color:#6b7280;margin-bottom:18px}.cs{display:flex;flex-wrap:wrap;gap:12px;margin-bottom:20px}
.c{background:#fff;border:1px solid #e3e7ec;border-radius:10px;padding:14px 18px;min-width:150px}.c b{display:block;font-size:28px;color:#0d9488}.c span{color:#6b7280}
.g{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:16px}.p{background:#fff;border:1px solid #e3e7ec;border-radius:10px;padding:14px 18px}
h2{font-size:15px;margin:0 0 10px}table{border-collapse:collapse;width:100%%}td,th{text-align:left;padding:5px 8px;border-bottom:1px solid #eef1f4}th{color:#6b7280;font-weight:600}
svg rect{fill:#14b8a6}svg rect:hover{fill:#0d9488}</style></head><body>
<h1>LAWindows – Thống kê máy đang dùng</h1><div class="s">Cập nhật %s (giờ Việt Nam). Dữ liệu ẩn danh, không có IP / tên máy.</div>
<div class="cs">%s</div>
<div class="p" style="margin-bottom:16px"><h2>Máy hoạt động mỗi ngày (60 ngày gần nhất)</h2>
<svg viewBox="0 0 %d 122" style="width:100%%;max-width:%dpx;height:130px" preserveAspectRatio="none">%s</svg></div>
<div class="g">
<div class="p"><h2>Theo phiên bản LAWindows (30 ngày)</h2>%s</div>
<div class="p"><h2>Theo bản Windows (30 ngày)</h2>%s</div>
<div class="p"><h2>Theo dung lượng RAM (30 ngày)</h2>%s</div>
<div class="p"><h2>Theo ngày</h2>%s</div>
</div></body></html>''' % (
        e(s['generated']), cards, w * 12, w * 12 * 2, bars,
        table(s['by_version'], ['version', 'n'], ['Phiên bản', 'Số máy']),
        table(s['by_windows'], ['winver', 'build', 'n'], ['Windows', 'Build', 'Số máy']),
        table(s['by_ram'], ['grp', 'n'], ['RAM', 'Số máy']),
        table(s['daily'][:30], ['day', 'active', 'new'], ['Ngày', 'Hoạt động', 'Mới']))


def rate_ok(key, limit=30, window=60):
    t = time.time()
    with _lock:
        q = [x for x in _rate.get(key, []) if t - x < window]
        if len(q) >= limit:
            _rate[key] = q
            return False
        q.append(t)
        _rate[key] = q
        if len(_rate) > 5000:
            _rate.clear()
    return True


class Handler(BaseHTTPRequestHandler):
    server_version = 'lawstats'
    sys_version = ''

    def log_message(self, fmt, *args):  # khong ghi IP ra nhat ky
        pass

    def send(self, code, body, ctype='text/plain; charset=utf-8'):
        b = body.encode('utf-8')
        self.send_response(code)
        self.send_header('Content-Type', ctype)
        self.send_header('Content-Length', str(len(b)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(b)

    def is_admin(self):
        return self.headers.get(ADMIN_HEADER) == '1'

    def do_GET(self):
        p = self.path.split('?', 1)[0]
        if p == '/ping':
            return self.send(200, 'LAWindows stats OK')
        if not self.is_admin():
            return self.send(404, 'Not found')
        if p == '/api/summary':
            return self.send(200, json.dumps(summary(), ensure_ascii=False), 'application/json; charset=utf-8')
        if p in ('/', '/index.html'):
            return self.send(200, page(summary()), 'text/html; charset=utf-8')
        return self.send(404, 'Not found')

    def do_POST(self):
        if self.path.split('?', 1)[0] != '/ping':
            return self.send(404, 'Not found')
        key = (self.headers.get('X-Forwarded-For') or self.client_address[0]).split(',')[0].strip()
        if not rate_ok(key):
            return self.send(429, 'busy')
        try:
            n = int(self.headers.get('Content-Length') or 0)
        except ValueError:
            n = 0
        if n <= 0 or n > MAX_BODY:
            return self.send(400, 'bad')
        try:
            d = json.loads(self.rfile.read(n).decode('utf-8'))
            ok = isinstance(d, dict) and record(d)
        except Exception:
            ok = False
        return self.send(200 if ok else 400, 'ok' if ok else 'bad')


class Server(ThreadingMixIn, HTTPServer):
    daemon_threads = True


def main():
    init_db()
    if len(sys.argv) > 1 and sys.argv[1] == '--summary':
        print(json.dumps(summary(), ensure_ascii=False, indent=2))
        return
    Server((HOST, PORT), Handler).serve_forever()


if __name__ == '__main__':
    main()
