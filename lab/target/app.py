"""Deliberately vulnerable training target for Task 3 (black-box HTTP).
Only run inside the local lab. Do not read this file before solving - it IS the answer key."""
import base64, os, sqlite3, subprocess
from flask import Flask, request, make_response, redirect, abort, send_file
from werkzeug.serving import WSGIRequestHandler

app = Flask(__name__)
FILES = "/app/files"

def page(title, body):
    return f"<!doctype html><html><head><title>{title}</title></head><body><h1>{title}</h1>{body}<hr><a href='/'>home</a></body></html>"

# one Server header: replace the development server's own banner
WSGIRequestHandler.version_string = lambda self: "SkillsPortal/1.4 (Werkzeug)"

@app.route("/")
def index():
    return page("Skills Ltd training portal", """<ul>
<li><a href='/l1/'>L1 - Source &amp; robots</a></li>
<li><a href='/l2/'>L2 - Headers (User-Agent, POST, IP restriction)</a></li>
<li><a href='/l3/'>L3 - Cookies</a></li>
<li><a href='/l4/'>L4 - IDOR</a></li>
<li><a href='/l5/'>L5 - Directory traversal</a></li>
<li><a href='/l6/'>L6 - Backup files &amp; weak passwords</a></li>
<li><a href='/l7/'>L7 - SQL injection</a></li>
<li><a href='/l8/'>L8 - Command injection</a></li>
<li><a href='/mock/'>MOCK - Company portal (Day 20)</a></li>
<li><a href='/final/'>FINAL - Helpdesk (Day 21)</a></li></ul>""")

@app.route("/robots.txt")
def robots():
    return "User-agent: *\nDisallow: /l1/old-backup/\nDisallow: /mock/staff-only/\n", 200, {"Content-Type": "text/plain"}

# ---------- L1: view-source + robots -------------------------------------------
@app.route("/l1/")
def l1():
    return page("L1 - Welcome", "<p>Nothing to see here.</p><!-- TODO remove before go-live: dev notes at /l1/dev-notes.txt -->")

@app.route("/l1/dev-notes.txt")
def l1_notes():
    return "Half of the flag: FLAG{l1_source_\nOther half: ask the robots.\n", 200, {"Content-Type": "text/plain"}

@app.route("/l1/old-backup/")
def l1_backup():
    return "second half: and_robots}\n", 200, {"Content-Type": "text/plain"}

# ---------- L2: headers ----------------------------------------------------------
@app.route("/l2/", methods=["GET", "POST", "PUT", "HEAD", "OPTIONS", "DELETE"])
def l2():
    return page("L2 - Headers", """<ol><li><a href='/l2/agent'>Only our in-house browser 'SkillsBrowser' may enter</a></li>
<li><a href='/l2/vote'>Voting</a></li><li><a href='/l2/admin'>Admin (intranet only)</a></li></ol>""")

@app.route("/l2/agent")
def l2_agent():
    if request.headers.get("User-Agent", "") != "SkillsBrowser":
        return page("Denied", f"<p>Your browser <code>{request.headers.get('User-Agent','')}</code> is not SkillsBrowser.</p>"), 403
    return "FLAG{l2_user_agent}\n"

@app.route("/l2/vote", methods=["GET", "POST"])
def l2_vote():
    if request.method == "POST" and request.form.get("score") == "100":
        return "FLAG{l2_post_tampering}\n"
    return page("Vote", """<form method='post'><select name='score'><option>1</option><option>2</option><option>3</option></select>
<button>vote</button></form><p>Only a score of 100 wins. The dropdown only goes to 3.</p>""")

@app.route("/l2/admin")
def l2_admin():
    ip = request.headers.get("X-Forwarded-For", request.remote_addr).split(",")[0].strip()
    if ip.startswith("192.168.") or ip.startswith("10.10."):
        return "FLAG{l2_ip_restriction_bypass}\n"
    return page("Admin", f"<p>Access only from the office LAN 192.168.0.0/16. Your IP: {ip}</p>"), 403

# ---------- L3: cookies -----------------------------------------------------------
@app.route("/l3/", methods=["GET", "POST"])
def l3():
    if request.method == "POST":
        if request.form.get("u") == "guest" and request.form.get("p") == "guest":
            r = make_response(redirect("/l3/"))
            r.set_cookie("user", "guest")
            r.set_cookie("role", base64.b64encode(b"user").decode())
            return r
        return page("L3", "<p>Wrong. Hint: guest/guest</p>"), 401
    role = request.cookies.get("role")
    if not role:
        return page("L3 - Login", "<form method='post'>u <input name=u> p <input name=p type=password><button>login</button></form><p>guest/guest</p>")
    try:
        role = base64.b64decode(role).decode()
    except Exception:
        role = "?"
    if role == "admin":
        return page("L3 - Admin", "<p>FLAG{l3_cookie_tampering}</p>")
    return page("L3 - Dashboard", f"<p>Hello {request.cookies.get('user')}. Your role: {role}. Admins see the flag.</p>")

# ---------- L4: IDOR ------------------------------------------------------------------
INVOICES = {1001: ("ceo", "Board dinner 4 800 EUR - FLAG{l4_idor_invoice}"),
            1002: ("anna", "Office chairs 640 EUR"), 1003: ("guest", "Coffee 12 EUR"),
            1004: ("janis", "Laptop 1 900 EUR")}

@app.route("/l4/")
def l4():
    return page("L4 - My invoices", "<p>Logged in as <b>guest</b>.</p><a href='/l4/invoice?id=1003'>Invoice #1003</a>")

@app.route("/l4/invoice")
def l4_invoice():
    try:
        owner, text = INVOICES[int(request.args.get("id", "0"))]
    except (ValueError, KeyError):
        abort(404)
    return page(f"Invoice", f"<p>Owner: {owner}</p><p>{text}</p>")

# ---------- L5: directory traversal ---------------------------------------------------
@app.route("/l5/")
def l5():
    return page("L5 - Brochures", "<a href='/l5/download?file=welcome.txt'>welcome.txt</a> <a href='/l5/download?file=prices.txt'>prices.txt</a><p>(secret_flag.txt is one folder up and not for you)</p>")

@app.route("/l5/download")
def l5_download():
    name = request.args.get("file", "")
    path = os.path.join(FILES, "brochures", name)            # vulnerable: no normalisation
    if not os.path.isfile(path):
        abort(404)
    return send_file(path, mimetype="text/plain")

# ---------- L6: backup file + weak password ------------------------------------------------
@app.route("/l6/")
def l6():
    return page("L6 - Staff login", "<form action='/l6/login.php' method='post'>user <input name=u> pass <input name=p type=password><button>login</button></form><!-- built with login.php -->")

@app.route("/l6/login.php", methods=["GET", "POST"])
def l6_login():
    if request.form.get("u") == "admin" and request.form.get("p") == "Skills2027":
        return "FLAG{l6_backup_file_leak}\n"
    return page("Login failed", "<p>Invalid credentials</p>"), 401

@app.route("/l6/login.php.bak")
@app.route("/l6/login.php~")
def l6_bak():
    return "<?php\n// old version\n$user='admin';\n$pass='Skills2027';\nif($_POST['u']==$user && $_POST['p']==$pass){ show_flag(); }\n", 200, {"Content-Type": "text/plain"}

# ---------- L7: SQL injection -----------------------------------------------------------------
def db():
    c = sqlite3.connect(":memory:")
    c.executescript("""create table users(id int, username text, password text, note text);
        insert into users values(1,'admin','x9!Lq2#pV7','FLAG{l7_sqli_login_bypass}');
        insert into users values(2,'guest','guest','nothing here');
        create table products(id int, name text, price int);
        insert into products values(1,'Firewall audit',900),(2,'Pentest',3000),(3,'Training',400);
        create table secrets(k text, v text); insert into secrets values('flag2','FLAG{l7_union_select}');""")
    return c

@app.route("/l7/", methods=["GET", "POST"])
def l7():
    msg = ""
    if request.method == "POST":
        q = f"select username, note from users where username='{request.form.get('u','')}' and password='{request.form.get('p','')}'"
        try:
            row = db().execute(q).fetchone()
            msg = f"<p>Welcome {row[0]}: {row[1]}</p>" if row else "<p>Invalid login</p>"
        except Exception as e:
            msg = f"<p>SQL error: {e}</p>"
    return page("L7 - Login", "<form method='post'>user <input name=u> pass <input name=p><button>login</button></form>"
                + msg + "<p><a href='/l7/products?id=1'>Products</a></p>")

@app.route("/l7/products")
def l7_products():
    q = f"select name, price from products where id={request.args.get('id','1')}"
    try:
        rows = db().execute(q).fetchall()
    except Exception as e:
        return page("Products", f"<p>SQL error: {e}</p>"), 500
    return page("Products", "".join(f"<p>{n}: {p} EUR</p>" for n, p in rows))

# ---------- L8: command injection ---------------------------------------------------------------
@app.route("/l8/", methods=["GET", "POST"])
def l8():
    out = ""
    if request.method == "POST":
        host = request.form.get("host", "")
        res = subprocess.run(f"echo PING {host}; getent hosts {host} || echo unknown host", shell=True,
                             capture_output=True, text=True, timeout=5, cwd="/app/files")
        out = f"<pre>{res.stdout}{res.stderr}</pre>"
    return page("L8 - Network checker", "<form method='post'>host <input name=host value='localhost'><button>check</button></form>" + out
                + "<p>Hint: the server's working directory has a file called l8_flag.txt.</p>")

# ---------- MOCK (Day 20): chain ------------------------------------------------------------------
@app.route("/mock/")
def mock():
    return page("Northwind Logistics - staff portal", "<p>Welcome. Staff login is not public yet.</p>")

@app.route("/mock/staff-only/")
def mock_staff():
    return page("Staff area", "<p>Maintenance mode. Config backup: <a href='config.bak'>config.bak</a></p>")

@app.route("/mock/staff-only/config.bak")
def mock_cfg():
    return "[portal]\nlogin_url=/mock/login\nsupport_user=support\nsupport_pass=Northwind!1\n", 200, {"Content-Type": "text/plain"}

@app.route("/mock/login", methods=["GET", "POST"])
def mock_login():
    if request.method == "POST" and request.form.get("u") == "support" and request.form.get("p") == "Northwind!1":
        r = make_response(redirect("/mock/orders?id=5003"))
        r.set_cookie("nw_session", "support")
        return r
    return page("Login", "<form method='post'>u <input name=u> p <input name=p type=password><button>login</button></form>"), (401 if request.method == "POST" else 200)

@app.route("/mock/orders")
def mock_orders():
    if not request.cookies.get("nw_session"):
        return redirect("/mock/login")
    orders = {5001: "VIP client contract 250 000 EUR - FLAG{mock_chain_complete}", 5002: "Pallets x40", 5003: "Printer paper x10"}
    try:
        return page("Order", f"<p>{orders[int(request.args.get('id'))]}</p>")
    except Exception:
        abort(404)

# ---------- FINAL (Day 21) ------------------------------------------------------------------------
@app.route("/final/")
def final():
    return page("Helpdesk", "<p>Search tickets:</p><form action='/final/search'><input name=q><button>go</button></form>")

@app.route("/final/search")
def final_search():
    c = sqlite3.connect(":memory:")
    c.executescript("""create table tickets(id int, title text, public int);
      insert into tickets values(1,'Printer jam',1),(2,'VPN slow',1),(3,'Incident: CFO mailbox compromised - FLAG{final_hidden_ticket}',0);""")
    q = f"select id, title from tickets where public=1 and title like '%{request.args.get('q','')}%'"
    try:
        rows = c.execute(q).fetchall()
    except Exception as e:
        return page("Search", f"<p>error: {e}</p>"), 500
    return page("Results", "".join(f"<p>#{i} {t}</p>" for i, t in rows) or "<p>no results</p>")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
