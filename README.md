# IVORY NUTS — Site web premium + back-office

Application web **dynamique**, prête à tester en local et à déployer sur **cPanel**, pour **IVORY NUTS**, usine ivoirienne de transformation de **noix de cajou brut** (Bouaké, Côte d’Ivoire).

- **Frontend** : HTML5 sémantique + CSS premium + **JavaScript vanilla** (animations « à couper le souffle » : curseur personnalisé, preloader, split-text, reveal au scroll, parallax, scroll horizontal, compteurs, marquee, accordéons, formulaire multi-étapes, hero canvas…).
- **Backend** : **Python + Flask** (app factory), SQLAlchemy, login sécurisé, CSRF, uploads images optimisés (Pillow), notifications e-mail optionnelles.
- **Administration** : back-office complet pour piloter le site.
- **npm** : pipeline d’assets (Sass + esbuild) + scripts de lancement.
- **Java** : générateur d’assets de marque `tools/ImageTool.java` (JDK 8+, sans dépendance) + équivalent Python `scripts/build_logo.py`.
- **cPanel-ready** : déploiement **cPanel / Passenger** Python via `passenger_wsgi.py`.

---

## 1. Lancement direct sur la page d’accueil + portail optionnel

**Au lancement, on tombe directement sur la page d’accueil :**

```
http://127.0.0.1:5000            →  page d’accueil (site vitrine)
http://127.0.0.1:5000/accueil    →  alias de la page d’accueil
```

La version « **deux portails** » reste disponible, mais **n’est plus la page de départ** :

```
http://127.0.0.1:5000/portail
```

Page premium split-screen à **deux portes** :

| Porte | Cible |
|---|---|
| **01 — Site vitrine** | `/` (page d’accueil) |
| **02 — Administration** | `/admin/login` puis `/admin` (back-office) |

### Identifiants admin par défaut (créés au premier lancement)

```
Identifiant : Admin
Mot de passe : Admin123
```

- Modifiables ensuite dans **Administration → Mon compte** (identifiant, nom, e-mail, mot de passe ; mot de passe actuel requis).
- En production, définissez `ADMIN_USERNAME`, `ADMIN_PASSWORD`, `SECRET_KEY`, `COOKIE_SECURE=1`, `SHOW_DEMO_CREDENTIALS=0`, et **changez immédiatement** `Admin123`.
- Liens vers l’admin : `Footer → Administration`, `menu → Espace administration`, page `/portail`, `/admin`.

---

## 2. Tester en local

### Option A — script (Windows)

```bat
run.bat
```

Crée `.venv`, installe `requirements.txt`, lance `python app.py`. Puis :

- **Site (accueil)** : http://127.0.0.1:5000
- **Alias accueil** : http://127.0.0.1:5000/accueil
- **Portail deux portes** : http://127.0.0.1:5000/portail
- **Admin** : http://127.0.0.1:5000/admin (`Admin` / `Admin123`)
- `GET /health` → `{"status":"ok",...}`

### Option B — manuel

```bash
python -m venv .venv
# Windows : .venv\Scripts\activate   |   Linux/macOS : source .venv/bin/activate
pip install -r requirements.txt
python app.py            # ou : flask --app app run --debug
```

### Option C — Linux

```bash
chmod +x run.sh && ./run.sh
```

### Frontend assets (npm)

Le projet livre **déjà les fichiers compilés** (`ivorynuts/static/css/main.css`, `admin.css`, `js/main.js`, `admin.js`). Reconstruction :

```bash
npm install
npm run build          # sass + esbuild
npm run watch:css      # dev watch
npm run dev            # concurrently (CSS watch + Flask)
```

### Base de données

- Par défaut : **SQLite** `instance/ivorynuts.db`. `db.create_all()` + seed automatique.
- Re-seed / reset : `python scripts/seed.py` ou `python scripts/seed.py --reset`.
- **MySQL** cPanel : `pip install PyMySQL` et `DATABASE_URL=mysql+pymysql://USER:PASS@HOST/DB` (le site ne dépend pas de SQLite).

### Génération des secrets

```bash
python scripts/make_secret_key.py
```

### Génération du logo / icônes

```bash
# Python (toujours disponible)
python scripts/build_logo.py

# Java (JDK 8+, optionnel — PAS nécessaire au runtime Flask ni sur cPanel)
javac tools/ImageTool.java -d tools/classes
java -cp tools/classes ImageTool ivorynuts/static/img/logo-source.png ivorynuts/static/img
```

Sources livrées : `ivorynuts/static/img/logo-source.png` (fond blanc original du client), PNG transparent `logo-mark.png`, **SVG vectoriel net** `logo.svg`, `logo-transparent.png`, `logo-light.png`, favicons. Le logo apparaît : en-tête, menu, pied de page, preloader, portail, page admin, login, favicons, carte de partage.

---

## 3. Fonctionnalités

### Public (French, B2B)

- **Accueil `/`** : hero cinématique, statistiques animées, manifeste, catalogue, process scroll horizontal, bento, citation, actualités, FAQ, CTA.
- **L’entreprise**, **Produits** (filtrable + détail + specs), **Actualités** (détail + lecture), **FAQ**, **Contact**, **Demande de devis** (3 étapes), **Mentions légales**, **Confidentialité**, 404/413/500.
- **SEO** : titre/description, Open Graph, JSON-LD Organization, sitemap.xml, robots.txt, canonical.
- **Formulaires sécurisés** : CSRF, honeypot, validation, confirmation, notifications e-mail (SMTP optionnel), `/api/newsletter`.
- **Accessibilité** : navigation clavier, focus, `aria`, `prefers-reduced-motion`, `noscript`, sémantique.
- **Catalogue seedé** : noix brutes RCN, W320, W240, splits, **huile de coque CNSL**, coques biomasse.
- **Mobile-first** responsive.

### Back-office `/admin`

- Connexion sécurisée (**identifiant**, mot de passe haché Werkzeug, remember, anti brute-force, logout), CSRF.
- **Tableau de bord** : KPIs, graphique activité 14 jours, répartition statuts, flux récents, journal.
- **Produits** : CRUD, catégorie, badge, mis en avant, visibilité, ordre, image upload (recompressée WebP 2000px), specs `Clé|Valeur`.
- **Actualités** : CRUD, brouillon/publication, date, image.
- **Demandes de devis** : recherche, filtres, détail, statut, note interne, **export CSV**, suppression.
- **Messages** : recherche, filtres, statut, détail, suppression.
- **Abonnés** : liste, suppression, **export CSV**.
- **FAQ** : CRUD, ordre, visible.
- **Paramètres** : identité, contact, réseaux, page d’accueil (hero + 4 stats), SEO — éditable sans toucher au code.
- **Mon compte** : **modifier son identifiant et son mot de passe**, nom, e-mail.
- **Activité** : journal d’administration.

---

## 4. Contenu de démonstration à ajuster

Le contenu seedé est une **démonstration conforme au brief**. À valider/éditer dans l’admin :

- Société **IVORY NUTS**, slogan, adresse **Bouaké, Village Assengou, Route d’Abidjan**, téléphone **+225 05 06 72 16 82** (horaires 08h–17h), secteur transformation/export cajou B2B, objectifs (fidélisation, actualités, catalogue, devis), cible **B2B professionnels**.
- E-mail démo `contact@ivorynuts.ci` / `export@ivorynuts.ci`, réseaux sociaux (vides par défaut), **RCCM / directeur** dans Mentions légales, **hébergeur**.
- **Statistiques** (capacité, conformité, pays, réponse 24 h) = valeurs de démonstration, modifiables dans *Paramètres → Page d’accueil*.
- **Visuels** : logo client + photos sous licences libres (Wikimedia Commons / Unsplash). Remplaçables par vos propres photos (usine, produits, équipe) via le back-office ou `ivorynuts/static/img`.

---

## 5. Structure

```
app.py                      # entrée locale Flask
wsgi.py                     # WSGI classique
passenger_wsgi.py           # cPanel / Phusion Passenger (application)
requirements.txt
package.json                # npm : sass + esbuild
.env.example
ivorynuts/
  __init__.py               # create_app
  config.py
  extensions.py             # db, login, csrf
  models.py                 # AdminUser, Setting, Product, Article, QuoteRequest, ContactMessage, Subscriber, Faq, ActivityLog
  seed.py                   # compte admin + contenu initial
  utils.py                  # uploads, anti brute-force, e-mail, CSV
  routes/public.py          # site + API newsletter + sitemap
  routes/admin.py           # back-office
  templates/                # Jinja2 (public + admin + partials + errors)
  static/img static/fonts static/css static/js static/uploads
assets/scss                 # source Sass (main + admin)
assets/js                   # source JS (main + admin)
scripts/                    # seed, secret, build_logo
tools/ImageTool.java        # Java sans dépendance
DEPLOIEMENT_CPANEL.md       # guide détaillé cPanel
```

---

## 6. Déploiement GitHub + Render.com (`render.yaml` + `gunicorn`)

Compatible **GitHub → Render**. Voir **`DEPLOIEMENT_RENDER.md`**.

- **`render.yaml`** Blueprint : app Python + **PostgreSQL**, `DATABASE_URL`, `SECRET_KEY`, `COOKIE_SECURE`, `SHOW_DEMO_CREDENTIALS`, `/health`.
- **Build** `pip install -r requirements.txt`, **start** `gunicorn --bind 0.0.0.0:$PORT --workers 1 --threads 4 app:app`, `Procfile`, `python-3.12.8` (`runtime.txt`).
- `app.py` expose `app`; `wsgi.py` `application`; `passenger_wsgi.py` `application`. `PORT`. `$PORT`. `0.0.0.0`.
- `DATABASE_URL` `postgres://`/`postgresql://`/`mysql://` converti → `postgresql+psycopg2://`/`mysql+pymysql://`. Drivers `psycopg2-binary` + `PyMySQL`. `gunicorn`.
- **SQLite** local ; **PostgreSQL Render recommandé**. Render filesystem éphémère. **Render Disk** + `UPLOAD_FOLDER=/data/uploads` + `DATABASE_URL=sqlite:////data/ivorynuts.db` possible. `/static/uploads/<filename>` servi.
- **Push GitHub** `.gitignore`. Renseigner `ADMIN_PASSWORD`, `SITE_URL`, `SECRET_KEY`. `SHOW_DEMO_CREDENTIALS=0`, `COOKIE_SECURE=1`, `FLASK_DEBUG=0`.
- Statique compilé. **npm non requis** sur Render. `render.yaml`.

## 7. Déploiement cPanel

Voir **`DEPLOIEMENT_CPANEL.md`**. Résumé :

1. Uploader le projet (File Manager / FTP), exclure `.venv`, `node_modules`, `__pycache__`, `instance/*.db`.
2. cPanel → **Setup Python App** → Python 3.x, *Application root* = dossier projet, *Application URL*, **startup file `passenger_wsgi.py`**, entry point `application`.
3. **Add Environment Variables** : `SECRET_KEY`, `ADMIN_USERNAME=Admin`, `ADMIN_PASSWORD=<fort>`, `ADMIN_EMAIL`, `DATABASE_URL` (ou laisser SQLite), `SITE_URL`, `COOKIE_SECURE=1`, `SHOW_DEMO_CREDENTIALS=0`, SMTP…
4. **Restart**, puis cPanel → Python app → **Run Pip Install** (`requirements.txt`).
5. Permissions : `instance`, `ivorynuts/static/uploads`, racine accessibles en écriture.
6. Vérifier `https://votredomaine/health`, `/`, `/accueil`, `/portail`, `/admin`.
7. **Changer les identifiants admin par défaut.**

> Java **n’est pas requis** pour l’exécution du site sur cPanel. Il sert uniquement à (re)générer les assets de marque. Un équivalent Python `scripts/build_logo.py` est fourni.

---

## 8. Sécurité

Mot de passe haché (scrypt), **CSRF** Flask-WTF, anti-CSRF API, **anti brute-force** login, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, **CSP**, `Secure` cookie (`COOKIE_SECURE=1` en HTTPS), `SameSite=Lax`, uploads validés (type + taille + ré-encodage), **honeypot**, pas de secrets dans le dépôt. Désactivez `SHOW_DEMO_CREDENTIALS`. Voir `/confidentialite`.

---

## 9. Technologies

**Python 3 + Flask**, **HTML5**, **CSS** (Sass), **JavaScript**, **npm** (Sass/esbuild/concurrently), **Java 8** (tool sans dépendance), **SQLite**/**MySQL**, **Pillow**, Jinja2, SQLAlchemy, Flask-Login, Flask-WTF, PyMySQL. Compatible **cPanel/Passenger**.

"# NUTS" 
