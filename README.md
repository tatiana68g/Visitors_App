# EVMS – Enterprise Visitor Management System

Système de gestion des visiteurs d'entreprise avec QR code, construit avec Django + PostgreSQL.

---

## 🚀 Installation rapide

### Prérequis
- Python 3.10+
- PostgreSQL 14+
- pip

### Démarrage rapide (Windows — recommandé)

Double-cliquez sur **`DEMARRER_EVMS.bat`** ou exécutez :

```powershell
cd EVMS
.\start_evms.ps1
```

Ouvrez **http://127.0.0.1:8000** — connexion : `admin` / `admin123`

> Par défaut, la base SQLite (`db.sqlite3`) est utilisée. Aucune configuration PostgreSQL n'est requise pour démarrer.

### Installation complète avec PostgreSQL

```powershell
cd EVMS
.\setup.ps1 -DbPassword "VOTRE_MOT_DE_PASSE_POSTGRES"
```

Le mot de passe est celui défini lors de l'installation de PostgreSQL 16 (utilisateur `postgres`).

### 1. Créer l'environnement virtuel

```bash
cd evms
python -m venv venv
source venv/bin/activate        # Linux/Mac
# ou
venv\Scripts\activate           # Windows
```

### 2. Installer les dépendances

```bash
pip install -r requirements.txt
```

### 3. Configurer la base de données

Créer la base PostgreSQL :
```sql
CREATE DATABASE evms_db;
CREATE USER evms_user WITH PASSWORD 'evms_pass';
GRANT ALL PRIVILEGES ON DATABASE evms_db TO evms_user;
```

Copier et remplir le fichier `.env` :
```bash
cp .env.example .env
# Éditez .env avec vos paramètres DB
```

### 4. Initialiser Django

```bash
python manage.py makemigrations
python manage.py migrate
python manage.py collectstatic --noinput
python manage.py seed_data          # Données de démonstration
```

> **Développement sans PostgreSQL** : définir `USE_SQLITE=True` dans `.env` pour utiliser SQLite localement.

### 5. Lancer le serveur

```bash
python manage.py runserver
```

Ouvrir : **http://127.0.0.1:8000**

---

## 🔑 Comptes de démonstration

| Rôle | Identifiant | Mot de passe |
|------|-------------|--------------|
| Administrateur | `admin` | `admin123` |
| Agent sécurité | `security` | `security123` |
| Employé | `marie` | `marie123` |

---

## 🌐 URLs principales

| URL | Description |
|-----|-------------|
| `/` | Redirection vers le tableau de bord |
| `/accounts/login/` | Page de connexion |
| `/dashboard/` | Tableau de bord |
| `/visits/` | Liste des visites |
| `/visits/request/` | Formulaire public (sans connexion) |
| `/visits/invite/` | Créer une invitation |
| `/visits/pending/` | Visites en attente |
| `/visitors/` | Liste des visiteurs |
| `/security/` | Poste de garde |
| `/security/checkin/` | Check-in visiteur |
| `/security/checkout/` | Check-out visiteur |
| `/dashboard/reports/` | Rapports et statistiques |
| `/accounts/users/` | Gestion des utilisateurs (admin) |
| `/admin/` | Interface admin Django |

---

## 🏗️ Architecture

```
evms/
├── evms/               # Configuration du projet
│   ├── settings.py
│   ├── urls.py
│   └── context_processors.py
├── accounts/           # Authentification & rôles
│   ├── models.py       # Custom User (admin/security/employee)
│   ├── views.py
│   ├── services.py     # Logique métier
│   ├── decorators.py   # RBAC decorators
│   └── mixins.py       # RBAC mixins (CBV)
├── visitors/           # Données visiteurs
│   ├── models.py       # Visitor
│   └── services.py
├── visits/             # Demandes de visites
│   ├── models.py       # VisitRequest, VisitSession
│   └── services.py
├── qr_codes/           # Génération et validation QR
│   ├── models.py       # QRCode
│   └── services.py
├── security_gate/      # Poste de garde
│   ├── views.py
│   └── services.py     # Check-in / Check-out
├── dashboard/          # Analytics
│   └── views.py
├── notifications/      # Emails
│   └── services.py
├── templates/          # Templates HTML globaux
├── static/             # CSS, JS
└── media/              # QR codes, uploads
```

## 🔐 Rôles et permissions

| Fonctionnalité | Admin | Sécurité | Employé |
|----------------|-------|----------|---------|
| Tableau de bord | ✅ | ✅ | ✅ |
| Voir toutes les visites | ✅ | ✅ | ✅ |
| Créer une invitation | ✅ | ✅ | ✅ |
| Approuver/Rejeter | ✅ | ✅ | ❌ |
| Check-in / Check-out | ✅ | ✅ | ❌ |
| Gérer les utilisateurs | ✅ | ❌ | ❌ |
| Accès admin Django | ✅ | ❌ | ❌ |

## 📧 Configuration email

Pour les emails réels, dans `.env` :
```
EMAIL_BACKEND=django.core.mail.backends.smtp.EmailBackend
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_HOST_USER=votre@email.com
EMAIL_HOST_PASSWORD=votre_mot_de_passe
```

En développement, les emails sont affichés dans la console par défaut.

## 🐳 Docker (optionnel)

Un `Dockerfile` et `docker-compose.yml` peuvent être ajoutés pour le déploiement en production.

---

Développé pour la gestion sécurisée des visiteurs en entreprise.
