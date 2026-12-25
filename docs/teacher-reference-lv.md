# Kiberdrošība — sagatavošanās materiāls skolotājiem

Vispārīgs komandrindas rīku un treniņa resursu pārskats skolēnu sagatavošanai pusfinālam.

Nesatur konkrētos uzdevumus, mērķus, adreses vai atbildes. Piemēros lietoti apzīmējumi `<hosts>`, `<fails>`, `<lietotājs>`, `<atslēga>`.

> Avots: organizatora materiāls skolotājiem. Kā tas sasaistīts ar 21 dienas plānu — skat. sadaļu "Sasaiste ar treniņa dienām" beigās.

## Prasmju jomas

Linux komandrinda · failu piekļuves tiesības (owner/group/other) · SSH · UFW ugunsmūris · Apache un HTTP · web novērojumi (browser DevTools + curl).

## Terminālis, identitāte un pamati

| Komanda | Lietojums |
|---|---|
| `sudo <komanda>` / `sudo -u <lietotājs> <komanda>` | Izpilda ar paaugstinātām vai cita lietotāja tiesībām. |
| `id <lietotājs>` | Lietotāja UID un grupas (Unix konts ≠ web/BasicAuth identitāte). |
| `getent group <grupa>` | Grupas dalībnieki un dati. |
| `mkdir -p <dir>` | Izveido direktoriju (piem., iesnieguma mapi). |
| `printf '<teksts>\n' > <fails>` | Ieraksta tekstu failā (treniņam). |
| `man <rīks>` | Rīka dokumentācija (q aizver, / meklē). |
| `less <fails>` | Pārskatāma faila/žurnāla lasīšana. |

## Failu tiesības un lasīšana

| Komanda | Lietojums |
|---|---|
| `ls -ld <dir>` | Direktorijas tiesības un īpašnieks. |
| `stat -c '%U %G %a %n' <fails>` | Owner, group, tiesības (mode), nosaukums. |
| `namei -l <ceļš>` | Tiesības katrā ceļa komponentē (vecāka dir var liegt piekļuvi). |
| `sudo -u <lietotājs> test -r <fails>; echo $?` | Vai lietotājs var lasīt (0=jā, 1=nē). Pareizā konta kontekstā, ne kā root. |
| `cat <fails>` / `grep -n '<teksts>' <fails>` | Satura / rindu apskate. |
| `cp <fails> <fails>.bak` | Rezerves kopija pirms izmaiņām. |
| `chmod 640 <fails>` / `chmod 750 <dir>` | Tiesību maiņa (640: owner rw, grupa r, citi nekas). |
| `sudo chown owner:group <fails>` | Īpašnieka un grupas maiņa. |
| `nano <fails>` (vai vim) | Rediģēšana (Ctrl+O saglabā, Ctrl+X aizver). |

## Tīkls un attālā piekļuve

| Komanda | Lietojums |
|---|---|
| `ip -br addr` | Tīkla adreses un interfeisi. |
| `ss -lntp` | Klausīšanās porti/procesi. Lokāls listener ≠ sasniedzamība no cita datora. |
| `ssh -i <atslēga> <lietotājs>@<hosts>` | SSH sesija ar atslēgu (host key brīdinājumus neapiet). |
| `scp -i <atslēga> -r <lietotājs>@<hosts>:<ceļš> <galamērķis>` | Failu pārnese pa SSH. |
| `nmap -sT -p 22,443 <hosts>` | TCP portu sasniedzamība — tikai savā atļautajā lab. |

## Servisi un drošības konfigurācija

| Komanda | Lietojums |
|---|---|
| `systemctl status <serviss> --no-pager` | Servisa stāvoklis (active ≠ pareiza politika). |
| `sudo journalctl -u <serviss> --since today --no-pager` | Servisa žurnāls. |
| `sudo sshd -t` / `sudo sshd -T` | SSH syntax / efektīvie iestatījumi. |
| `sudo apache2ctl configtest` | Apache config syntax (OK ≠ pareiza access policy). |
| `sudo ufw status verbose` | Firewall stāvoklis. |
| `sudo ufw default deny incoming` | Noklusējums: liegt ienākošo. |
| `sudo ufw allow 22/tcp` / `allow 443/tcp` | Atļaut tikai vajadzīgos portus. |
| `sudo ufw enable` | Aktivizē firewall. |

> Konkursā 2. uzdevuma iesniegšanai izmanto organizatora sagatavotu rīku (parādīs uz vietas) kopā ar scp.

## Web novērojumi (GUI)

| Rīks | Lietojums |
|---|---|
| Browser — atvērt `<hosts>/<ceļš>` | Mērķa apskate pārlūkā. |
| Developer Tools → Network | Request/response: URL, metode, status, headers, body; atšķir sesijas. |

## Ko rezultāts pats par sevi NEPIERĀDA

- Lokāls listener (`ss`) nepierāda sasniedzamību no cita datora — pārbauda no klienta.
- Syntax OK vai servisa "active" nepierāda pareizu politiku — veic funkcionālu testu.
- Root lasīšana nepierāda parasta lietotāja tiesības — testē pareizajā kontekstā.
- `curl -k` apiet TLS trust — neizmanto, ja trust jābūt derīgam.
- Esoša SSH sesija nav jaunas sesijas tests. Timeout/404/5xx nav piekļuves kontrole.

## Kur trenēties

- OverTheWire – Bandit (overthewire.org) — Linux/bash komandrindas pamati pa līmeņiem (SSH). Lielisks sākumam.
- PortSwigger Web Security Academy — bezmaksas web drošības teorija + laboratorijas: access control, authentication, information disclosure.
- Root-Me (root-me.org) — plašs izaicinājumu klāsts (Web-Server, System, Network).
- HackTheBox / HTB Academy — ievainojamu mašīnu un strukturētu moduļu treniņš.
- TryHackMe (tryhackme.com) — vadīti "rooms" iesācējiem un vidējam līmenim.
- VulnHub (vulnhub.com) — lejupielādējamas ievainojamas VM lokālam treniņam (bez interneta).
- DVWA / OWASP Juice Shop — web ievainojamību treniņa lietotnes (lokāli vai Docker).

> Lielākā daļa prasa internetu un/vai kontu; tie paredzēti treniņam pirms konkursa.

## Ieteicamā prasmju apguves secība

1. Terminālis un identitāte (`id`, `getent`, `man`, `less`).
2. Failu tiesības divu lietotāju kontekstā (`ls`, `stat`, `namei`, `test`; `chmod`, `chown`); owner/group/other.
3. SSH ar atslēgu; pirms sesijas aizvēršanas pārbaudīt jaunu savienojumu.
4. UFW: default deny, atļaut tikai vajadzīgo; pārbaudīt no klienta.
5. Apache un HTTP: konfigurācijas lasīšana; curl ar statusu/headers/body.
6. Black-box HTTP izpēte: browser DevTools + curl.

---

Konkursā spēkā ir izsniegtais scope un noteikumi: **mākslīgā intelekta rīki nav atļauti; atļauts līdz 30 minūtēm interneta pārlūkošanas.**

## Sasaiste ar treniņa dienām

| Prasmju secības solis | Treniņa dienas |
|---|---|
| 1. Terminālis un identitāte | 01 |
| 2. Failu tiesības divu lietotāju kontekstā | 02, 03, 09 |
| 3. SSH ar atslēgu, jaunas sesijas tests | 11, 12 |
| 4. UFW, pārbaude no klienta | 06, 13 |
| 5. Apache un HTTP | 04, 05, 07, 10 |
| 6. Black-box HTTP (DevTools + curl) | 16–20 |

| "Nepierāda" noteikums | Kur trenējam |
|---|---|
| listener ≠ sasniedzamība | 06, 13 (nmap no klienta) |
| Syntax OK / active ≠ politika | 10, 12, 13 (funkcionāli testi, `labctl check`) |
| root lasīšana ≠ lietotāja tiesības | 03, 09 (`sudo -u … test -r`) |
| `curl -k` apiet TLS trust | 05 (lietojam `--cacert`) |
| esoša SSH sesija ≠ jauna sesija | 11, 12 |
| timeout/404/5xx ≠ piekļuves kontrole | 10, 13 |
| Unix konts ≠ BasicAuth identitāte | 01, 04, 05 |
| host key brīdinājumus neapiet | 11 |
