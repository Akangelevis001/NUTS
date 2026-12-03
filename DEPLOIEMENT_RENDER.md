# Déploiement GitHub + Render.com — IVORY NUTS

## Pourquoi cette version est compatible

- **WSGI** : `app.py` expose `app`, `wsgi.py` expose `app` + `application`, `passenger_wsgi.py` expose `application` + `app`.
- **Serveur de production** : `gunicorn`, `Procfile`, `startCommand` `gunicorn --bind 0.0.0.0:$PORT --workers 1 --threads 4 app:app`.
- **Build** : `pip install -r requirements.txt`. **Runtime** `python-3.12.8` (`runtime.txt`).
- **`render.yaml`** (Blueprint Render) : app Python + **PostgreSQL** `ivory-nuts-db`, `DATABASE_URL`, `SECRET_KEY`, `COOKIE_SECURE`, `SHOW_DEMO_CREDENTIALS`, `healthCheckPath=/health`.
- **Base de données** : `DATABASE_URL` `postgres://` / `postgresql://` / `mysql://` converti automatiquement (`postgresql+psycopg2://`, `mysql+pymysql://`). Drivers `psycopg2-binary` + `PyMySQL`.
- **SQLite** : fonctionne en local. Sur Render, **PostgreSQL est recommandé** (filesystem éphémère ; SQLite sans disque persistant perd les données au redéploiement).
- **Écriture** : `instance/`, `ivorynuts/static/uploads/` créés si absents. Uploads sont dans l’app ; pour conserver les images uploadées en production, **Render Disk** `/data` + `DATABASE_URL` `sqlite:////data/ivorynuts.db` + `UPLOAD_FOLDER=/data/uploads`, ou **PostgreSQL + disque persistant**.
- **Statique** : `ivorynuts/static` livré **compilé** (`css/main.css`, `admin.css`, `js/main.js`, `admin.js`, fontes, logo, images). **npm build non requis** sur Render. `package.json` livré pour dev local.
- **Health** : `GET /health`.
- **Port** : Render injecte `$PORT`, `gunicorn --bind 0.0.0.0:$PORT`.
- **Site** : `/` accueil, `/accueil` alias, `/portail` deux portes, `/admin` back-office, `/health`.
- **CSP/security**, `COOKIE_SECURE=1`, `SESSION_COOKIE_SECURE`. Pas de secrets commités. `.gitignore`. `.env.example`.
- **cPanel aussi** : `passenger_wsgi.py`. `DEPLOIEMENT_CPANEL.md`. Render **n’utilise pas** `passenger_wsgi.py`, mais il reste compatible.

## 1. Déposer sur GitHub

```bash
git init
git add .
git commit -m "IVORY NUTS - premium site + admin + Render"
git remote add origin https://github.com/<votre-user>/<votre-repo>.git
git push -u origin main
```

**À ne pas commiter** : `.env`, `.venv`, `node_modules`, `__pycache__`, `instance/*.db`, uploads générés, `*.zip`, `tools/classes`. (`.gitignore` livré.)

> Le `.zip` est livré pour dépôt **manuel** ; pour GitHub+Render, **décompressez** puis poussez le contenu. Render déploie le dépôt.

## 2. Créer le service Render

**Option A — Blueprint (recommandé)**

1. Render Dashboard → **New** → **Blueprint**.
2. Connectez votre dépôt GitHub.
3. Render détecte **`render.yaml`**. Crée `ivory-nuts` + `ivory-nuts-db`.
4. Aucune variable à saisir : `SECRET_KEY` et `ADMIN_PASSWORD` sont **générés par Render**.
5. **Apply** : build + déploiement (3 à 5 min).
6. Récupérez le mot de passe admin : service `ivory-nuts` → **Environment** → `ADMIN_PASSWORD` (icône œil). Identifiant : `Admin`.
7. Domaine personnalisé (facultatif) : ajoutez `SITE_URL=https://www.votredomaine.com`. Sinon l’URL Render est utilisée automatiquement.

> Le blueprint utilise les plans **gratuits** (web + PostgreSQL). Le site gratuit se met en veille après 15 min d’inactivité (premier chargement lent) et la base gratuite **expire après 30 jours** : passez à `starter` / `basic-256mb` dans `render.yaml` pour la production.

**Option B — Web Service manuel**

- **New → Web Service** → connecter GitHub.
- `runtime: python` / `python-3.12.8`
- **Build command** : `pip install --upgrade pip && pip install -r requirements.txt`
- **Start command** : `gunicorn --bind 0.0.0.0:$PORT --workers 1 --threads 4 app:app`
- **Health check** : `/health`
- **Root directory** : `.`
- **Branch** : `main`
- **Add Environment Variables** :
  - `SECRET_KEY` (long aléatoire ; `python scripts/make_secret_key.py`)
  - `ADMIN_USERNAME=Admin`
  - `ADMIN_PASSWORD=<fort>`
  - `ADMIN_EMAIL=direction@ivorynuts.ci`
  - `SHOW_DEMO_CREDENTIALS=0`
  - `COOKIE_SECURE=1`
  - `FLASK_DEBUG=0`
  - `SITE_URL=https://<votre-app>.onrender.com`
  - `DATABASE_URL=<Render PostgreSQL connection string>` (ou `mysql+pymysql://…`, ou `sqlite:////data/ivorynuts.db` + disque)
  - `PYTHONUNBUFFERED=1`
- **Render PostgreSQL** : **New → PostgreSQL**, puis `DATABASE_URL`. Render `postgres://` converti.
- **Deploy**.

## 3. Secrets & identifiants

`SECRET_KEY` `generateValue`. `ADMIN_PASSWORD` **non** commité. `SHOW_DEMO_CREDENTIALS=0`. `COOKIE_SECURE=1`. `SMTP_*` optionnel. `.env.example`. `instance` ne contient pas de secret. 

## 4. Vérifier

- `https://<app>.onrender.com/health` → `{"status":"ok",...}`
- `https://<app>.onrender.com/` → accueil
- `https://<app>.onrender.com/accueil`
- `https://<app>.onrender.com/portail` → deux portes
- `https://<app>.onrender.com/admin` → `Admin` / mot de passe lu dans Render > Environment
- `https://<app>.onrender.com/sitemap.xml`
- Logs Render : `pip install` OK, `gunicorn` écoute `0.0.0.0:$PORT`, `db.create_all`, `seed`.
- Connectez `/admin`, **changez immédiatement** identifiant + mot de passe dans **Mon compte**.

## 5. Persistance

> **Important** : sur les plans gratuits Render, les **images uploadées depuis l’admin sont perdues à chaque redéploiement/redémarrage** (pas de disque). Les images livrées avec le projet (`ivorynuts/static/img`) ne sont pas concernées. Pour conserver les uploads : plan payant + Render Disk (voir ci-dessous).


- **PostgreSQL Render** : `DATABASE_URL`, données conservées.
- **SQLite** : OK local ; sur Render sans disque, perdu au redéploiement. **Render Disk** `/data` + `DATABASE_URL=sqlite:////data/ivorynuts.db` + `UPLOAD_FOLDER=/data/uploads`. `UPLOAD_FOLDER` lu par config. `os.makedirs`. 
- **Uploads images** : non commités. Sur Render sans disque, perdus au redéploiement ; disque persistant recommandé. 

## 6. Pourquoi le déploiement échouait peut-être

Manque `gunicorn`, `psycopg2`, conversion `postgres://`, `render.yaml`, `Procfile`, `runtime.txt`, `app:app`, `PORT`, `0.0.0.0`, `healthCheckPath`, secrets. Corrigé. 

## 7. cPanel

Toujours supporté : `passenger_wsgi.py`, `application`, `PyMySQL`, SQLite/MySQL. `DEPLOIEMENT_CPANEL.md`. Non requis pour Render.
