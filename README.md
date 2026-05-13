<div align="center">

<img src="screen/Splash Screen.png" alt="E-Commerce App Logo" width="180"/>

# 🛍️ Application Flutter E-Commerce — MongoDB

### *Premium Shopping Experience · Full-Stack Mobile App*

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Django](https://img.shields.io/badge/Django-4.2-092E20?style=for-the-badge&logo=django&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-7.x-47A248?style=for-the-badge&logo=mongodb&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.11-3776AB?style=for-the-badge&logo=python&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-purple?style=for-the-badge)

</div>

---

## 📋 Table des Matières

- [📖 À propos du Projet](#-à-propos-du-projet)
- [✨ Fonctionnalités](#-fonctionnalités)
- [📸 Captures d'Écran](#-captures-décran)
- [🏗️ Architecture du Projet](#️-architecture-du-projet)
- [🛠️ Technologies Utilisées](#️-technologies-utilisées)
- [⚙️ Installation & Configuration](#️-installation--configuration)
- [🚀 Lancement de l'Application](#-lancement-de-lapplication)
- [🔌 API Endpoints](#-api-endpoints)
- [👥 Auteur](#-auteur)

---

## 📖 À propos du Projet

**Application Flutter E-Commerce** est une application mobile complète de commerce électronique construite avec **Flutter** (frontend mobile) et **Django REST Framework** (backend API), utilisant **MongoDB** comme base de données NoSQL.

Le projet propose une expérience utilisateur premium avec un design sombre élégant, une gestion complète des produits, des commandes, un système d'authentification sécurisé avec OTP, et un tableau de bord administrateur complet.

---

## ✨ Fonctionnalités

### 👤 Côté Client
- 🔐 **Authentification complète** — Inscription, Connexion, Vérification OTP par email
- 🔑 **Mot de passe oublié** — Réinitialisation sécurisée via OTP
- 🛍️ **Catalogue Produits** — Parcourir et rechercher des produits
- 📦 **Détail Produit** — Fiche complète avec images
- 🛒 **Panier d'achats** — Gestion dynamique du panier
- 💳 **Commandes** — Passer et suivre ses commandes
- ❤️ **Wishlist** — Sauvegarder ses produits favoris
- 👤 **Profil utilisateur** — Modifier ses informations personnelles
- 🌍 **Multilingue** — Support FR / EN via Flutter Localizations
- 🌙 **Mode sombre** — Interface premium dark mode

### 🛠️ Côté Administrateur
- 📊 **Tableau de bord** — Vue d'ensemble des ventes et statistiques
- 📈 **Graphiques** — Ventes par jour, par pays, par produit
- 📦 **Gestion des produits** — Ajouter, modifier, supprimer
- 🧾 **Gestion des commandes** — Suivre et mettre à jour les statuts
- ⚠️ **Alertes stock faible** — Notification des produits en rupture

---

## 📸 Captures d'Écran

<div align="center">

| Splash Screen | Connexion | Tableau de Bord |
|:---:|:---:|:---:|
| <img src="screen/Splash Screen.png" width="200"/> | <img src="screen/Écran de connexion.png" width="200"/> | <img src="screen/Tableau de bord administrateur.png" width="200"/> |

| Gestion des Produits | Historique des Commandes | Menu Admin |
|:---:|:---:|:---:|
| <img src="screen/Gestion des produits.png" width="200"/> | <img src="screen/Historique des commandes.png" width="200"/> | <img src="screen/Menu administrateur.png" width="200"/> |

</div>

---

## 🏗️ Architecture du Projet

```
Projet-Module/
│
├── 📁 Backend/                          # API Django REST
│   ├── 📁 api/
│   │   ├── mongo.py                     # Connexion MongoDB
│   │   ├── views.py                     # Logique métier & endpoints
│   │   └── urls.py                      # Routes de l'API
│   ├── 📁 ecommerce/                    # Configuration Django
│   ├── manage.py
│   ├── requirements.txt
│   ├── .env.example                     # Variables d'environnement (template)
│   └── create_admin.py                  # Script création admin
│
├── 📁 Projet-Module-DB-Flutter/         # Application Flutter
│   └── 📁 lib/
│       ├── main.dart                    # Point d'entrée
│       ├── 📁 config/                   # Configuration (API URL, thème...)
│       ├── 📁 models/                   # Modèles de données
│       ├── 📁 providers/                # State management (Provider)
│       ├── 📁 screens/                  # Écrans de l'application
│       │   ├── 📁 admin/               # Écrans admin
│       │   ├── login_screen.dart
│       │   ├── product_list.dart
│       │   ├── product_detail.dart
│       │   ├── cart_screen.dart
│       │   ├── checkout_screen.dart
│       │   ├── client_orders_screen.dart
│       │   ├── profile_screen.dart
│       │   └── splash_screen.dart
│       ├── 📁 services/                 # Services HTTP (appels API)
│       ├── 📁 utils/                    # Utilitaires
│       └── 📁 widgets/                  # Composants réutilisables
│
└── 📁 screen/                           # Captures d'écran
```

---

## 🛠️ Technologies Utilisées

### Frontend Mobile
| Technologie | Version | Usage |
|---|---|---|
| **Flutter** | 3.x | Framework mobile cross-platform |
| **Dart** | 3.x | Langage de programmation |
| **Provider** | ^6.1.1 | State Management |
| **fl_chart** | ^0.65.0 | Graphiques et statistiques |
| **http** | ^1.1.0 | Requêtes HTTP vers l'API |
| **shared_preferences** | ^2.2.2 | Stockage local (token JWT) |
| **google_fonts** | ^7.0.2 | Typographie premium |
| **flutter_animate** | ^4.5.2 | Animations fluides |
| **shimmer** | ^3.0.0 | Effet de chargement |
| **intl** | ^0.20.2 | Internationalisation |

### Backend API
| Technologie | Version | Usage |
|---|---|---|
| **Python** | 3.11+ | Langage backend |
| **Django** | 4.2.7 | Framework web |
| **Django REST Framework** | 3.14.0 | Construction de l'API REST |
| **PyMongo** | 4.6.0 | Driver MongoDB |
| **PyJWT** | 2.8.0 | Authentification JWT |
| **python-decouple** | 3.8 | Gestion des variables d'env |

### Base de Données
| Technologie | Usage |
|---|---|
| **MongoDB** | Base de données principale (NoSQL) |

---

## ⚙️ Installation & Configuration

### Prérequis

Assurez-vous d'avoir installé :
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (≥ 3.0)
- [Python](https://www.python.org/downloads/) (≥ 3.11)
- [MongoDB](https://www.mongodb.com/try/download/community) (Community Edition)
- [Git](https://git-scm.com/)

---

### 🔧 Configuration du Backend

**1. Cloner le dépôt**
```bash
git clone https://github.com/Hardrach/Application-Flutter-E-Commerce-bas-e-sur-MongoDB.git
cd Application-Flutter-E-Commerce-bas-e-sur-MongoDB
```

**2. Créer un environnement virtuel Python**
```bash
cd Backend
python -m venv env

# Windows
env\Scripts\activate

# macOS/Linux
source env/bin/activate
```

**3. Installer les dépendances**
```bash
pip install -r requirements.txt
```

**4. Configurer les variables d'environnement**
```bash
cp .env.example .env
```

Ouvrir `.env` et remplir les valeurs :
```env
DEBUG=True
SECRET_KEY=votre_clé_secrète_django_très_longue_et_complexe
EMAIL_HOST_USER=votre_email@gmail.com
EMAIL_HOST_PASSWORD=votre_mot_de_passe_application_gmail
```

> **💡 Conseil Gmail :** Pour `EMAIL_HOST_PASSWORD`, utilisez un [App Password Gmail](https://myaccount.google.com/apppasswords), pas votre mot de passe principal.

**5. Démarrer MongoDB**
```bash
# Assurez-vous que MongoDB est démarré localement
# Sur Windows (si installé comme service) :
net start MongoDB
```

**6. Créer un compte administrateur**
```bash
python create_admin.py
```

**7. Lancer le serveur Django**
```bash
python manage.py runserver 0.0.0.0:8000
```

L'API sera accessible sur : `http://localhost:8000/api/`

---

### 📱 Configuration du Frontend Flutter

**1. Installer les dépendances Flutter**
```bash
cd Projet-Module-DB-Flutter
flutter pub get
```

**2. Configurer l'URL de l'API**

Dans `lib/config/`, trouver le fichier de configuration et mettre à jour l'URL de base de l'API :
```dart
// Pour émulateur Android
const String baseUrl = 'http://10.0.2.2:8000/api';

// Pour appareil physique (remplacer par l'IP de votre machine)
const String baseUrl = 'http://192.168.X.X:8000/api';
```

---

## 🚀 Lancement de l'Application

**Lancer sur émulateur/appareil :**
```bash
cd Projet-Module-DB-Flutter
flutter run
```

**Lancer sur un appareil spécifique :**
```bash
flutter devices          # Lister les appareils disponibles
flutter run -d <device_id>
```

**Build APK de production :**
```bash
flutter build apk --release
```

---

## 🔌 API Endpoints

### 🔐 Authentification
| Méthode | Endpoint | Description |
|---|---|---|
| `POST` | `/api/auth/register/` | Inscription utilisateur |
| `POST` | `/api/auth/login/` | Connexion (admin & client) |
| `POST` | `/api/auth/verify-otp/` | Vérification OTP email |
| `POST` | `/api/auth/resend-otp/` | Renvoyer l'OTP |
| `POST` | `/api/auth/forgot-password/` | Demander réinitialisation |
| `POST` | `/api/auth/verify-reset-otp/` | Vérifier OTP de reset |
| `POST` | `/api/auth/reset-password/` | Nouveau mot de passe |
| `PUT` | `/api/auth/update-profile/` | Mettre à jour le profil |
| `DELETE` | `/api/auth/delete-account/` | Supprimer le compte |

### 🛍️ Produits
| Méthode | Endpoint | Description |
|---|---|---|
| `GET` | `/api/products/` | Lister tous les produits |
| `POST` | `/api/products/` | Créer un produit (admin) |
| `GET` | `/api/products/<id>/` | Détail d'un produit |
| `PUT` | `/api/products/<id>/` | Modifier un produit (admin) |
| `DELETE` | `/api/products/<id>/` | Supprimer un produit (admin) |

### 🧾 Commandes
| Méthode | Endpoint | Description |
|---|---|---|
| `POST` | `/api/orders/create/` | Passer une commande |
| `GET` | `/api/orders/user/` | Commandes de l'utilisateur |
| `GET` | `/api/orders/all/` | Toutes les commandes (admin) |
| `GET` | `/api/orders/count/` | Nombre de commandes |
| `PUT` | `/api/orders/update-status/` | Mettre à jour le statut |

### 📊 Statistiques (Admin)
| Méthode | Endpoint | Description |
|---|---|---|
| `GET` | `/api/stats/total-sales/` | Ventes totales |
| `GET` | `/api/stats/sales-by-country/` | Ventes par pays |
| `GET` | `/api/stats/sales-by-product/` | Ventes par produit |
| `GET` | `/api/stats/sales-by-day/` | Ventes par jour |

---

## 📁 Structure de la Base de Données (MongoDB)

Les collections principales utilisées :

| Collection | Description |
|---|---|
| `users` | Utilisateurs (clients & admins) |
| `products` | Catalogue des produits |
| `orders` | Commandes passées |
| `otp_codes` | Codes OTP temporaires |

---

## 👥 Auteur

<div align="center">

**Développé par [Hardrach](https://github.com/Hardrach)**

*Projet Full-Stack — Flutter + Django REST + MongoDB*

---

⭐ **Si ce projet vous a été utile, n'hésitez pas à lui donner une étoile !** ⭐

</div>

---

<div align="center">
  <sub>Made with ❤️ using Flutter & Django</sub>
</div>
