# Déploiement cPanel — IVORY NUTS

Guide pas à pas pour mettre le site en ligne sur un hébergement **cPanel** avec **Python (Phusion Passenger)**.

> Rappel : **Java n’est pas requis**. Seuls **Python + Flask**, la web root et un dossier accessible en écriture sont indispensables.

---

## Prérequis

- cPanel avec **« Setup Python App »** (Python 3.9+ recommandé ; 3.10/3.11/3.12 idéal).
- Accès **File Manager** / **FTP**.
- Base de données **MySQL** (optionnel ; **SQLite** fonctionne sans base externe).
- Espace disque suffisant pour `ivorynuts/static`, `instance`, `ivorynuts/static/uploads`.

---

## 1. Uploader le projet

Dans un dossier **hors `public_html`** (ex. `/home/USER/ivorynuts`), uploader **tout le contenu du projet** (zip puis « Extract » dans le File Manager) :

```
app.py
passenger_wsgi.py
wsgi.py
requirements.txt
requirements-cpanel.txt
ivorynuts/
scripts/
instance/        (peut être vide ; sera créé si besoin)
.env             (facultatif ; sinon variables d'environnement cPanel)
```

**À exclure** : `.venv/`, `node_modules/`, `__pycache__/`, `*.pyc`, `instance/*.db`, `.env` si vous préférez les variables cPanel, `tools/classes/`.

> Ne placez pas le projet dans `public_html` : le code source serait exposé. L’*Application URL* (domaine) suffit à le servir via Passenger.

---

## 2. Créer l’application Python

**cPanel → Setup Python App → Create Application**

| Champ | Valeur |
|---|---|
| Python version | 3.x (3.10+ recommandé) |
| Application root | dossier **hors** `public_html`, ex. `ivorynuts` (donc `/home/USER/ivorynuts`) |
| Application URL | votre domaine ou sous-domaine |
| Application startup file | `passenger_wsgi.py` |
| Application Entry point | `application` |
| Execution mode | Production |

Cliquez **Create**.

> `passenger_wsgi.py` expose `application = create_app()` et ajoute la racine au `sys.path`. `app = application` est aussi défini pour les hébergeurs qui cherchent `app`.

---

## 3. Variables d’environnement

**Setup Python App → Environment variables → Add** (ou fichier `.env` à la racine, lu par `python-dotenv`) :

| Clé | Valeur |
|---|---|
| `SECRET_KEY` | `python scripts/make_secret_key.py` (longue chaîne aléatoire) |
| `ADMIN_USERNAME` | `Admin` (à changer) |
| `ADMIN_PASSWORD` | mot de passe fort (à changer ; **ne pas** laisser `Admin123`) |
| `ADMIN_EMAIL` | e-mail admin |
| `DATABASE_URL` | `mysql+pymysql://USER:PASS@localhost/DBNAME?charset=utf8mb4` **ou** laisser vide (SQLite) |
| `SITE_URL` | `https://www.votredomaine.com` |
| `COOKIE_SECURE` | `1` (HTTPS) |
| `SHOW_DEMO_CREDENTIALS` | `0` |
| `SMTP_HOST` / `SMTP_PORT` / `SMTP_USER` / `SMTP_PASSWORD` / `SMTP_FROM` / `NOTIFY_EMAIL` | facultatif (notifications e-mail) |

> Si MySQL : installer `PyMySQL` (voir requirements) et créer la base + utilisateur via **MySQL Databases**, en autorisant `localhost`.

---

## 4. Installer les dépendances

1. Dans **Setup Python App**, champ *Configuration files* : saisir **`requirements-cpanel.txt`** (sans psycopg2, qui échoue souvent sur mutualisé), puis **« Run Pip Install »**.
2. Cliquer **Restart**.

Ou via **Terminal** (cPanel) :

```bash
cd /home/USER/public_html   # ou votre application root
source /home/USER/virtualenv/ivorynuts/3.11/bin/activate   # chemin fourni par cPanel
pip install -r requirements-cpanel.txt
```

**Dépendances** : Flask, Flask-SQLAlchemy, Flask-Login, Flask-WTF, Pillow, python-dotenv (+ PyMySQL si MySQL).

---

## 5. Permissions (lecture/écriture)

L’application doit pouvoir écrire :

- `instance/` (base SQLite `ivorynuts.db`)
- `ivorynuts/static/uploads/` (images uploadées par l’admin)

```bash
mkdir -p instance ivorynuts/static/uploads
chmod -R 755 instance ivorynuts/static/uploads
# selon l'hébergeur : chown USER:nobody ...
```

Si SQLite échoue, utilisez **MySQL** (`DATABASE_URL=mysql+pymysql://…`) qui évite les problèmes de droits sur fichier.

---

## 6. Restart & vérification

1. **Setup Python App → Restart**.
2. Vérifier :
   - `https://votredomaine/health` → `{"status":"ok",...}`
   - `https://votredomaine/` → page d’accueil (site vitrine)
   - `https://votredomaine/accueil` → alias page d’accueil
   - `https://votredomaine/portail` → portail deux portes
   - `https://votredomaine/admin` → login admin (`Admin` / `Admin123` **si seedé et non changé**)
   - `https://votredomaine/sitemap.xml`
3. Se connecter à `/admin`, **changer immédiatement** identifiant + mot de passe dans **Mon compte**, et désactiver `SHOW_DEMO_CREDENTIALS`.
4. Sauvegarder `instance/ivorynuts.db` (SQLite) ou la base MySQL.

> Le seed crée le compte `ADMIN_USERNAME` / `ADMIN_PASSWORD` **uniquement si aucun utilisateur n’existe**. Les changements faits ensuite dans *Mon compte* ne sont pas écrasés au restart. Sur une base MySQL déjà seedée, ne changez pas `ADMIN_PASSWORD` dans l’environnement espérant qu’il réinitialise le compte.

---

## 7. Statique & sécurité

- CSS/JS/fontes/images sont dans `ivorynuts/static`, servis par Passenger. Le projet **n’a pas besoin de `npm run build`** sur cPanel (fichiers compilés déjà présents). Vous pouvez reconstruire localement avec `npm run build` puis uploader.
- `X-Frame-Options`, `X-Content-Type-Options`, CSP, `Referrer-Policy` sont ajoutés par l’app. Activez HTTPS + `COOKIE_SECURE=1`.
- `/admin` renvoie `noindex`.
- Le dossier `instance` et `ivorynuts/static/uploads` ne doivent pas être accessibles publiquement si votre hébergeur expose la racine ; `static` doit l’être. `instance` est hors `static`. (Sur certains hébergeurs, protéger `instance` via `.htaccess` `Deny from all`.)

Exemple `.htaccess` à la racine du projet (si Apache + Passenger) :

```apache
<IfModule mod_authz_core.c>
  <Directory "instance">
    Require all denied
  </Directory>
</IfModule>
```

---

## 8. Fichier `.env` (alternative aux variables cPanel)

Copiez `.env.example` → `.env` à la racine et renseignez. `python-dotenv` le lit. **Ne commitez pas `.env`.**

---

## 9. Sous-dossier & URL

Si l’app est sous `https://domaine/ivorynuts`, définir `Application URL = https://domaine/ivorynuts`, `SITE_URL` idem. Les `url_for(...)` relatifs fonctionnent. Le canonical utilise `request.url`.

---

## 10. Sauvegarde / mise à jour

```bash
# sauvegarde SQLite
cp instance/ivorynuts.db instance/backup-$(date +%Y%m%d).db
# ou mysqldump ...
```
Après upload d’une nouvelle version : **Restart**. `db.create_all()` est idempotent ; le seed ne réécrit pas l’admin ni le contenu existant (`*.query.count()==0`).
