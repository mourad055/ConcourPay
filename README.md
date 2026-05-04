# 🎯 ConcourPay - Système de Gestion d'Inscriptions et Paiements

<p align="center">
  <strong>Plateforme de gestion intégrée pour les inscriptions aux concours avec système de paiement par Mobile Money</strong>
</p>

---

## 📋 Table des Matières

- [À propos](#-à-propos)
- [Fonctionnalités Clés](#-fonctionnalités-clés)
- [Architecture](#-architecture)
- [Prérequis](#-prérequis)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Utilisation](#-utilisation)
- [Structure du Projet](#-structure-du-projet)
- [Base de Données](#-base-de-données)
- [Développement](#-développement)
- [Tests](#-tests)
- [Déploiement](#-déploiement)
- [Contribution](#-contribution)
- [Licence](#-licence)

---

## 🚀 À propos

**ConcourPay** est une plateforme Laravel moderne conçue pour gérer :
- ✅ Les inscriptions aux concours
- ✅ Le traitement des paiements par Mobile Money
- ✅ La génération de récépissés
- ✅ Les notifications multi-canaux (SMS, Email, PDF)
- ✅ Le suivi des transactions

Construite avec **Laravel 13**, elle utilise une architecture événementielle et une gestion des files d'attente robuste pour les traitements asynchrones.

---

## ✨ Fonctionnalités Clés

### 1. Gestion des Inscriptions
- Création d'inscriptions pour les candidats
- Association candidat-concours unique (contrainte unique composite)
- Suivi du statut d'inscription (EN_ATTENTE, CONFIRMÉE, REJETÉE)
- Génération automatique de numéros d'inscription

### 2. Système de Paiement
- Support multiple des fournisseurs de Mobile Money
- Processus de paiement en deux étapes (initiation → confirmation)
- Gestion des frais de transaction
- Suivi du statut de paiement (EN_ATTENTE, CONFIRMÉ, ÉCHOUÉ)

### 3. Notifications
- **SMS** : Notifications instantanées via adaptateur SMS
- **Email** : Confirmations et reçus
- **PDF** : Génération automatique de récépissés
- Canal de notification : SMS, EMAIL, PDF

### 4. Transactions Mobile Money
- Support de multiples fournisseurs (MTN, Orange, Moov, etc.)
- Webhooks pour confirmation asynchrone
- Suivi des références externes
- Gestion des réponses de confirmation

### 5. Gestion des Événements
- **InscriptionCreee** : Déclenche les traitements d'inscription
- **InscriptionPayee** : Marque l'inscription comme payée
- **PaiementInitie** : Lance le processus de paiement
- **PaiementConfirme** : Confirme un paiement reçu

### 6. Jobs Asynchrones
- `GenerateRecuJob` : Génération de récépissés en arrière-plan
- `SendConfirmationJob` : Envoi de confirmations
- `WebhookProcessJob` : Traitement des webhooks de paiement

---

## 🏗️ Architecture

### Pattern Utilisés
- **Event Sourcing** : Utilisation d'événements pour déclencher les processus
- **Service Layer** : Logique métier centralisée dans les services
- **Adapter Pattern** : Adaptateurs pour SMS, PDF, notifications
- **Queue Processing** : Traitement asynchrone des jobs longs

### Diagramme des Flux

```
Candidat
    ↓
Inscription (Creation)
    ├→ InscriptionCreee (Event)
    │   ├→ GenerateRecuPaiement (Listener)
    │   └→ LogPaiementConfirme (Listener)
    ↓
Paiement (Initiation)
    ├→ PaiementInitie (Event)
    │   └→ SendConfirmationNotifications (Listener)
    ↓
Transaction Mobile Money
    ├→ Appel API Fournisseur
    └→ En attente de Webhook
    ↓
Webhook Reçu
    ├→ WebhookProcessJob (Job)
    ├→ PaiementConfirme (Event)
    ├→ GenerateRecuJob (Job)
    └→ SendConfirmationJob (Job)
```

---

## 🔧 Prérequis

- **PHP** : 8.3+
- **Composer** : Dernière version
- **Node.js** : 18+
- **npm** : 9+
- **SQLite** ou **MySQL**
- **Redis** (optionnel, pour les caches)

---

## 📦 Installation

### 1. Cloner le repository
```bash
git clone https://github.com/your-repo/concourpay.git
cd concourpay/backend
```

### 2. Installation des dépendances
```bash
composer install
npm install
```

### 3. Configuration automatique
```bash
composer run setup
```

Cette commande exécute :
- Installation des dépendances Composer
- Génération du fichier `.env`
- Génération de la clé d'application
- Migration de la base de données
- Installation des dépendances npm
- Build des assets

### 4. Vérification
```bash
php artisan tinker
```

---

## ⚙️ Configuration

### Variables d'environnement (`.env`)

```env
# Application
APP_NAME="ConcourPay"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:8000

# Database
DB_CONNECTION=sqlite
# DB_DATABASE=/path/to/database.sqlite

# Queue
QUEUE_CONNECTION=sync # ou 'database'

# Cache
CACHE_DRIVER=file

# Mail (pour les notifications email)
MAIL_DRIVER=log
MAIL_FROM_ADDRESS=noreply@concourpay.com
MAIL_FROM_NAME="ConcourPay"

# SMS Gateway (adapter selon votre fournisseur)
SMS_PROVIDER=dummy
SMS_API_KEY=your-api-key

# Mobile Money Providers
MTN_API_KEY=your-key
ORANGE_API_KEY=your-key
```

### Configuration des Files d'Attente

Pour utiliser une queue asynchrone (recommandé en production) :

1. Changer `QUEUE_CONNECTION` à `database` dans `.env`
2. Exécuter les migrations
3. Lancer le worker queue :
   ```bash
   php artisan queue:listen --tries=3 --timeout=60
   ```

---

## 🎯 Utilisation

### Démarrage du serveur de développement
```bash
composer run dev
```

Cette commande lance en parallèle :
- Serveur PHP (`php artisan serve`)
- Worker queue (`php artisan queue:listen`)
- Logs en temps réel (`php artisan pail`)
- Vite dev server (`npm run dev`)

### API Endpoints (à implémenter)

#### Inscriptions
```bash
POST   /api/inscriptions           # Créer une inscription
GET    /api/inscriptions           # Lister les inscriptions
GET    /api/inscriptions/{id}      # Détails d'une inscription
PATCH  /api/inscriptions/{id}      # Mettre à jour
DELETE /api/inscriptions/{id}      # Supprimer
```

#### Paiements
```bash
POST   /api/paiements              # Initier un paiement
GET    /api/paiements/{id}         # Détails d'un paiement
POST   /api/paiements/{id}/confirmer # Confirmer un paiement
```

#### Webhooks
```bash
POST   /api/webhooks/mobile-money  # Webhook Mobile Money
```

---

## 📁 Structure du Projet

```
backend/
├── app/
│   ├── Adapters/               # Adaptateurs (SMS, PDF)
│   │   ├── SMSAdapter.php
│   │   ├── PDFAdapter.php
│   │   └── AgregateurAdapter.php
│   ├── Contracts/              # Interfaces
│   │   ├── SMSInterface.php
│   │   ├── PDFInterface.php
│   │   └── AgregateurInterface.php
│   ├── Enums/                  # Énumérés
│   │   ├── StatutPaiement.php
│   │   ├── StatutInscription.php
│   │   ├── CanalNotification.php
│   │   └── TypeNotification.php
│   ├── Events/                 # Événements
│   │   ├── InscriptionCreee.php
│   │   ├── InscriptionPayee.php
│   │   ├── PaiementInitie.php
│   │   └── PaiementConfirme.php
│   ├── Exceptions/             # Exceptions métier
│   │   ├── Inscription/
│   │   └── Paiement/
│   ├── Http/
│   │   ├── Controllers/Api/    # Contrôleurs API
│   │   ├── Requests/           # Form Requests
│   │   └── Resources/          # API Resources
│   ├── Jobs/                   # Jobs asynchrones
│   │   ├── GenerateRecuJob.php
│   │   ├── SendConfirmationJob.php
│   │   └── WebhookProcessJob.php
│   ├── Listeners/              # Event Listeners
│   │   ├── GenerateRecuPaiement.php
│   │   ├── LogPaiementConfirme.php
│   │   └── SendConfirmationNotifications.php
│   ├── Models/                 # Modèles Eloquent
│   │   ├── Candidat.php
│   │   ├── Concours.php
│   │   ├── Inscription.php
│   │   ├── Paiement.php
│   │   ├── RecuPaiement.php
│   │   ├── FournisseurMobileMoney.php
│   │   ├── TransactionMobileMoney.php
│   │   ├── MoyenPaiement.php
│   │   ├── Notification.php
│   │   └── User.php
│   ├── Services/               # Services métier
│   │   ├── InscriptionService.php
│   │   ├── PaiementService.php
│   │   ├── NotificationService.php
│   │   └── RecuService.php
│   └── Providers/              # Service Providers
│       └── AppServiceProvider.php
├── bootstrap/
│   ├── app.php
│   └── providers.php
├── config/                     # Configuration
│   ├── app.php
│   ├── database.php
│   ├── mail.php
│   ├── queue.php
│   └── ...
├── database/
│   ├── migrations/             # Migrations SQL
│   │   ├── 2026_05_02_113619_create_candidats_table.php
│   │   ├── 2026_05_02_113620_create_concours_table.php
│   │   ├── 2026_05_02_113622_create_inscriptions_table.php
│   │   ├── 2026_05_02_113623_create_paiements_table.php
│   │   └── ...
│   ├── factories/              # Model Factories
│   ├── seeders/                # Database Seeders
│   └── database.sqlite         # Base de données locale
├── routes/
│   ├── web.php
│   └── console.php
├── resources/
│   ├── css/
│   ├── js/
│   └── views/
├── tests/
│   ├── Feature/
│   └── Unit/
├── storage/
├── public/
├── artisan                     # CLI Laravel
├── composer.json
├── package.json
├── phpunit.xml
├── .env.example
├── README.md
└── vite.config.js
```

---

## 📊 Base de Données

### Schéma

#### Candidats
```sql
candidats
  ├── id (PK)
  ├── nom
  ├── prenoms
  ├── date_naissance
  ├── telephone (UNIQUE)
  ├── email (UNIQUE)
  ├── password
  └── timestamps
```

#### Concours
```sql
concours
  ├── id (PK)
  ├── titre
  ├── description
  ├── date_ouverture
  ├── date_cloture
  ├── montant_inscription
  ├── est_actif
  └── timestamps
```

#### Inscriptions
```sql
inscriptions
  ├── id (PK)
  ├── candidat_id (FK)
  ├── concours_id (FK)
  ├── numero_inscription (UNIQUE)
  ├── statut (EN_ATTENTE, CONFIRMÉE, REJETÉE)
  ├── montant
  ├── date_inscription
  └── timestamps
  └── UNIQUE(candidat_id, concours_id)
```

#### Paiements
```sql
paiements
  ├── id (PK)
  ├── inscription_id (FK, UNIQUE)
  ├── moyen_paiement_id (FK)
  ├── montant
  ├── frais
  ├── montant_total
  ├── statut (EN_ATTENTE, CONFIRMÉ, ÉCHOUÉ)
  ├── date_demande
  ├── date_confirmation
  └── timestamps
```

#### Fournisseurs Mobile Money
```sql
fournisseurs_mobile_money
  ├── id (PK)
  ├── nom (MTN, Orange, Moov, etc.)
  ├── code (UNIQUE)
  ├── prefixes (JSON: ["655", "656", "657"])
  ├── est_actif
  └── timestamps
```

#### Transactions Mobile Money
```sql
transactions_mobile_money
  ├── id (PK)
  ├── paiement_id (FK, UNIQUE)
  ├── fournisseur_id (FK)
  ├── numero_telephone
  ├── reference_externe (UNIQUE)
  ├── statut (INITIEE, CONFIRMEE, ECHOUEE)
  ├── code_reponse
  ├── message_reponse
  ├── payload_webhook (JSON)
  ├── date_initiation
  ├── date_confirmation
  └── timestamps
```

#### Notifications
```sql
notifications
  ├── id (PK)
  ├── candidat_id (FK)
  ├── type (INSCRIPTION, PAIEMENT, RECU)
  ├── canal (SMS, EMAIL, PDF)
  ├── contenu
  ├── statut (EN_ATTENTE, ENVOYEE, ECHOUEE)
  └── timestamps
```

#### Récus de Paiement
```sql
recus_paiement
  ├── id (PK)
  ├── paiement_id (FK, UNIQUE)
  ├── numero_recu (UNIQUE)
  ├── chemin_fichier
  └── timestamps
```

---

## 🔄 Workflows Principaux

### Workflow 1 : Inscription d'un Candidat
```
1. POST /api/inscriptions
   └─ InscriptionService::creer()
      ├─ Valider les données
      ├─ Créer l'inscription
      ├─ Générer numero_inscription
      └─ Dispatcher InscriptionCreee

2. InscriptionCreee Event
   ├─ GenerateRecuPaiement Listener
   │  └─ Générer le reçu initial
   └─ LogPaiementConfirme Listener
      └─ Logger l'événement
```

### Workflow 2 : Initiation d'un Paiement
```
1. POST /api/paiements
   └─ PaiementService::initier()
      ├─ Valider inscription
      ├─ Créer paiement
      ├─ Calculer frais
      └─ Dispatcher PaiementInitie

2. PaiementInitie Event
   └─ SendConfirmationNotifications Listener
      └─ Notifier candidat (SMS/Email)

3. PaiementService::callMobileMoneyAPI()
   ├─ Appeler API fournisseur
   ├─ Créer TransactionMobileMoney
   └─ Queue WebhookProcessJob
```

### Workflow 3 : Confirmation de Paiement (via Webhook)
```
1. POST /api/webhooks/mobile-money
   └─ Queue WebhookProcessJob

2. WebhookProcessJob::handle()
   ├─ Valider la signature webhook
   ├─ Mettre à jour TransactionMobileMoney
   ├─ Dispatcher PaiementConfirme
   └─ UpdateInscription (statut = CONFIRMÉE)

3. PaiementConfirme Event
   ├─ GenerateRecuJob
   │  └─ Générer récépissé final (PDF)
   ├─ SendConfirmationJob
   │  └─ Envoyer confirmations (SMS/Email)
   └─ LogPaiementConfirme Listener
      └─ Logger l'événement
```

---

## 💻 Développement

### Commands Utiles

```bash
# Artisan commands
php artisan migrate              # Exécuter les migrations
php artisan migrate:refresh      # Reset et re-migrate
php artisan seed                 # Seeders
php artisan tinker               # REPL interactif

# Queue
php artisan queue:listen         # Écouter la queue
php artisan queue:failed         # Voir les jobs échoués
php artisan queue:retry all      # Retry tous les jobs

# Event
php artisan event:list           # Lister les événements

# Cache
php artisan cache:clear          # Vider le cache
php artisan config:clear         # Vider la config en cache

# Tests
php artisan test                 # Exécuter les tests
php artisan test --filter=Test   # Tests spécifiques

# Dev server
composer run dev                 # Démarrer tous les services
```

### Créer une Migration

```bash
php artisan make:migration create_table_name
php artisan make:migration add_column_to_table --table=table_name
```

### Créer un Model avec migration

```bash
php artisan make:model ModelName -m
php artisan make:model ModelName -mcs  # Inclut Controller, Seeder
```

### Créer un Event

```bash
php artisan make:event EventName
php artisan make:listener ListenerName --event=EventName
```

### Créer un Job

```bash
php artisan make:job JobName
php artisan make:job JobName --sync  # Job synchrone
```

---

## ✅ Tests

### Structure des Tests
```
tests/
├── Feature/
│   ├── InscriptionTest.php
│   ├── PaiementTest.php
│   └── WebhookTest.php
└── Unit/
    ├── Services/
    ├── Models/
    └── Events/
```

### Exécuter les tests
```bash
# Tous les tests
php artisan test

# Tests spécifiques
php artisan test tests/Feature/InscriptionTest.php

# Avec couverture
php artisan test --coverage

# Tests rapides
php artisan test --parallel
```

### Exemple de Test
```php
namespace Tests\Feature;

use Tests\TestCase;
use App\Models\Candidat;

class InscriptionTest extends TestCase
{
    public function test_can_create_inscription()
    {
        $candidat = Candidat::factory()->create();
        
        $response = $this->postJson('/api/inscriptions', [
            'candidat_id' => $candidat->id,
            'concours_id' => 1,
            // ...
        ]);

        $response->assertStatus(201);
        $this->assertDatabaseHas('inscriptions', [
            'candidat_id' => $candidat->id,
        ]);
    }
}
```

---

## 🚀 Déploiement

### Checklist Pré-Déploiement

- [ ] `APP_DEBUG=false` dans `.env`
- [ ] `APP_ENV=production`
- [ ] Clé d'application générée
- [ ] Base de données configurée (MySQL/PostgreSQL)
- [ ] Redis configuré pour cache/queue
- [ ] Certificats SSL activés
- [ ] Variables d'environnement sensibles sécurisées
- [ ] Logs configurés
- [ ] Backups en place

### Déploiement sur Serveur

```bash
# 1. Cloner le repository
git clone ...
cd backend

# 2. Installer les dépendances
composer install --no-dev --optimize-autoloader
npm install --production

# 3. Configuration
cp .env.example .env
# Éditer .env avec les vraies valeurs
php artisan key:generate

# 4. Base de données
php artisan migrate --force

# 5. Optimiser
php artisan config:cache
php artisan route:cache
php artisan view:cache

# 6. Build assets
npm run build

# 7. Permissions
chmod -R 775 storage bootstrap/cache

# 8. Queue (en background)
php artisan queue:listen --daemon
```

### Docker (optionnel)

Créer un `Dockerfile` :
```dockerfile
FROM php:8.3-fpm
# ...
```

---

## 🤝 Contribution

### Comment Contribuer

1. Fork le repository
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

### Code Style

- Suivre [PSR-12](https://www.php-fig.org/psr/psr-12/)
- Utiliser Laravel conventions
- Format avec `php artisan pint`
- Tests pour chaque feature

---

## 📄 Licence

Ce projet est licencié sous la licence MIT. Voir [LICENSE](LICENSE) pour plus de détails.

---

## 📞 Support & Contact

Pour toute question ou problème :
- 📧 Email : support@concourpay.com
- 🐛 Issues : [GitHub Issues](https://github.com/your-repo/concourpay/issues)
- 💬 Discussions : [GitHub Discussions](https://github.com/your-repo/concourpay/discussions)

---

**Dernière mise à jour** : Mai 2026
