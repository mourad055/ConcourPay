# ConcourPay - RAG Context File (Contexte pour Récupération Augmentée)

**Dernière mise à jour** : 5 Mai 2026

---

## 1. RÉSUMÉ EXÉCUTIF

**ConcourPay** est une plateforme Laravel 13 moderne pour la gestion intégrée :
- Inscriptions à des concours
- Paiements via Mobile Money (MTN, Orange, Moov)
- Notifications multi-canaux (SMS, Email, PDF)
- Génération de récépissés et suivi des transactions

**Stack**: Laravel 13, PHP 8.3+, SQLite/MySQL, Redis, Tailwind CSS, Vite

**Status**: ✅ Routes API `/api/v1/*` complètement opérationnelles (13 endpoints)

---

## 2. ARCHITECTURE GLOBALE

### Pattern Architectural
- **Event-Driven**: Événements déclenchent les workflows
- **Service Layer**: Logique métier centralisée
- **Adapter Pattern**: Abstraction pour SMS, PDF, notifications
- **Queue Processing**: Traitement asynchrone robuste

### Composants Principaux

```
┌─────────────────────────────────────────────────────────────┐
│                    Clients (Web/Mobile)                      │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP/REST
┌────────────────────────▼────────────────────────────────────┐
│              Laravel API Controllers                         │
│  ┌──────────────────┬──────────────────┬──────────────────┐ │
│  │ Inscriptions API │  Paiements API   │  Webhooks API    │ │
│  └──────────────────┴──────────────────┴──────────────────┘ │
└────────────────────────┬────────────────────────────────────┘
                         │
        ┌────────────────┼────────────────┐
        ▼                ▼                ▼
   ┌─────────────┐ ┌────────────┐ ┌─────────────────┐
   │   Services  │ │   Events   │ │   Listeners     │
   │             │ │            │ │                 │
   │ • Inscr.    │ │ • Inscr.   │ │ • Generate Reçu│
   │ • Paiement  │ │ • Paiement │ │ • Send Notif.   │
   │ • Notif.    │ │ • Confirm  │ │ • Log Events    │
   │ • Reçu      │ │            │ │                 │
   └─────────────┘ └────────────┘ └─────────────────┘
        │                              │
        └──────────────┬───────────────┘
                       │
        ┌──────────────┼──────────────┐
        ▼              ▼              ▼
   ┌─────────┐   ┌──────────┐  ┌──────────┐
   │  Queue  │   │ Database │  │Adapters  │
   │  Jobs   │   │ Models   │  │          │
   │         │   │          │  │ • SMS    │
   │ • Gener.│   │ • Models │  │ • PDF    │
   │ • Send  │   │ • Notif. │  │ • Email  │
   │ • Webhook   │ • Transact  │          │
   └─────────┘   └──────────┘  └──────────┘
        │              │              │
        └──────────────┼──────────────┘
                       │
        ┌──────────────┴──────────────┐
        ▼                             ▼
   ┌──────────────┐          ┌────────────────┐
   │ SQLite/MySQL │          │ Mobile Money   │
   │ Database     │          │ API Providers  │
   └──────────────┘          └────────────────┘
```

---

## 3. SERVICES MÉTIER

### InscriptionService
```php
public function creer(array $data): Inscription
```
- Crée une inscription candidat-concours unique
- Valide que le concours est ouvert
- Génère numéro d'inscription (CP-AAAA-NNNNN)
- Crée paiement associé (EN_ATTENTE)
- Dispatche événement `InscriptionCreee`

### PaiementService
```php
public function initier(array $data): Paiement
public function traiterWebhook(array $payload, string $signature): void
```
- Initie paiement via agrégateur Mobile Money
- Détecte fournisseur par préfixe téléphone
- Crée transaction mobile money
- Traite webhooks de confirmation asynchrone
- Met à jour statut inscription quand paiement confirmé

### NotificationService
```php
public function envoyerConfirmation(Inscription $inscription): void
```
- Envoie SMS confirmation (via contrat SMSInterface)
- Envoie Email confirmation
- Crée traces notifications en base
- Gère erreurs d'envoi

### RecuService
```php
public function generer(Paiement $paiement): RecuPaiement
```
- Génère PDF récépissé (via contrat PDFInterface)
- Sauvegarde fichier PDF
- Crée enregistrement RecuPaiement en base

---

## 3B. ROUTES API V1

### Configuration Routes (`routes/api.php`)
Toutes les routes sont préfixées par `/api/v1/` (automatiquement géré par Laravel 13).

### Authentication Routes (Public)
```
POST   /api/v1/auth/register          - AuthController@register
POST   /api/v1/auth/login             - AuthController@login
POST   /api/v1/auth/logout            - AuthController@logout [auth:sanctum]
```

### Concours Routes (Public)
```
GET    /api/v1/concours               - ConcoursController@index
GET    /api/v1/concours/{id}          - ConcoursController@show
```

### Inscription Routes
```
POST   /api/v1/inscriptions           - InscriptionController@store [auth:sanctum]
GET    /api/v1/inscriptions/{id}      - InscriptionController@show [auth:sanctum]
GET    /api/v1/inscriptions/{id}/statut - InscriptionController@statut [auth:sanctum]
```

### Payment Routes
```
GET    /api/v1/paiements/moyens       - PaiementController@moyens (Public)
POST   /api/v1/paiements/webhook      - PaiementController@webhook (Webhook)
POST   /api/v1/paiements/initier      - PaiementController@initier [auth:sanctum]
GET    /api/v1/paiements/{id}/statut  - PaiementController@statut [auth:sanctum]
```

### Receipt Routes
```
GET    /api/v1/recus/{id}             - RecuController@show [auth:sanctum]
```

### Middlewares API
- `ForceJsonResponse` : Force toutes les réponses en JSON
- `VerifyHmacSignature` : Valide les signatures HMAC des webhooks
- `auth:sanctum` : Authentification via Laravel Sanctum

### Response Format
```json
{
  "data": [],
  "message": "Description du résultat"
}
```

### HTTP Status Codes
- `200 OK` : Requête réussie
- `201 Created` : Ressource créée
- `400 Bad Request` : Erreur de validation
- `401 Unauthorized` : Authentification requise
- `403 Forbidden` : Accès refusé
- `404 Not Found` : Ressource non trouvée
- `422 Unprocessable Entity` : Erreur de validation
- `500 Internal Server Error` : Erreur serveur

---

## 3B. MODÈLES DE DONNÉES

### Entity Relationship Diagram (ERD)

```
┌─────────────────────┐
│    candidats        │
├─────────────────────┤
│ id (PK)             │
│ nom                 │
│ prenoms             │
│ date_naissance      │
│ telephone (UNIQUE)  │
│ email (UNIQUE)      │
│ password            │
│ timestamps          │
└──────────┬──────────┘
           │ 1:N
           │
        ┌──┴─────────────────────────────────────┐
        │                                        │
        ▼                                        ▼
┌──────────────────────┐            ┌──────────────────────┐
│   inscriptions       │            │    concours          │
├──────────────────────┤            ├──────────────────────┤
│ id (PK)              │            │ id (PK)              │
│ candidat_id (FK)     │            │ titre                │
│ concours_id (FK)     │            │ description          │
│ numero_inscription   │            │ date_ouverture       │
│ statut               │            │ date_cloture         │
│ montant              │            │ montant_inscription  │
│ date_inscription     │            │ est_actif            │
│ U(candidat, concours)│            │ timestamps           │
│ timestamps           │            └──────────────────────┘
└──────────┬───────────┘
           │ 1:1
           │
           ▼
┌──────────────────────┐
│     paiements        │
├──────────────────────┤
│ id (PK)              │
│ inscription_id (FK)  │
│ moyen_paiement_id    │
│ montant              │
│ frais                │
│ montant_total        │
│ statut               │
│ date_demande         │
│ date_confirmation    │
│ timestamps           │
└──────────┬───────────┘
           │ 1:1
           │
           ├──────────────────┬──────────────────────────┐
           │                  │                          │
           ▼                  ▼                          ▼
   ┌─────────────┐    ┌──────────────────────┐  ┌──────────────┐
   │moyens_     │    │transactions_mobile_  │  │recus_        │
   │paiement     │    │money                 │  │paiement      │
   ├─────────────┤    ├──────────────────────┤  ├──────────────┤
   │ id (PK)     │    │ id (PK)              │  │ id (PK)      │
   │ nom         │    │ paiement_id (FK)     │  │ paiement_id  │
   │ code        │    │ fournisseur_id (FK)  │  │ numero_recu  │
   │ est_actif   │    │ numero_telephone     │  │ chemin_fichier
   │ timestamps  │    │ reference_externe    │  │ timestamps   │
   └─────────────┘    │ statut               │  └──────────────┘
                      │ code_reponse         │
                      │ payload_webhook      │
                      │ date_initiation      │
                      │ date_confirmation    │
                      │ timestamps           │
                      └──────────┬───────────┘
                                 │ N:1
                                 │
                                 ▼
                    ┌────────────────────────┐
                    │fournisseurs_mobile_    │
                    │money                   │
                    ├────────────────────────┤
                    │ id (PK)                │
                    │ nom (MTN, Orange)      │
                    │ code (UNIQUE)          │
                    │ prefixes (JSON)        │
                    │ est_actif              │
                    │ timestamps             │
                    └────────────────────────┘

┌──────────────────────────────────┐
│       notifications              │
├──────────────────────────────────┤
│ id (PK)                          │
│ candidat_id (FK)                 │
│ type (INSCRIPTION, PAIEMENT)     │
│ canal (SMS, EMAIL, PDF)          │
│ contenu                          │
│ statut (EN_ATTENTE, ENVOYEE)     │
│ timestamps                       │
└──────────────────────────────────┘
```

### Descriptions des Tables

#### `candidats`
Stocke les informations des candidats qui s'inscrivent
- Authentification : password haché
- Unique : telephone, email
- Relations : inscriptions (1:N)

#### `concours`
Les concours disponibles pour inscription
- Dates d'ouverture/clôture
- Montant d'inscription fixe
- Statut actif/inactif

#### `inscriptions`
Chaque inscription d'un candidat à un concours
- Statut : EN_ATTENTE → CONFIRMÉE → REJETÉE
- Numéro unique généré automatiquement
- Contraint unique : (candidat_id, concours_id)
- Montant copié du concours

#### `paiements`
Suivi des paiements pour chaque inscription
- Relation 1:1 avec inscriptions (unicité garantie)
- Calcul automatique des frais
- Statut : EN_ATTENTE → CONFIRMÉ → ÉCHOUÉ

#### `fournisseurs_mobile_money`
Configuration des opérateurs Mobile Money
- Codes : MTN, ORANGE, MOOV, etc.
- Prefixes en JSON pour validation des numéros
- Logique de détection d'opérateur basée sur prefix

#### `transactions_mobile_money`
Trace complète des appels API Mobile Money
- Reference_externe : ID retourné par l'API
- Payload_webhook : Données reçues en confirmation
- Statut : INITIEE → CONFIRMEE → ECHOUEE
- Dates précises d'initiation et confirmation

#### `recus_paiement`
Génération et stockage des récépissés
- Relation 1:1 avec paiements
- Chemin fichier : lien vers le PDF généré
- Timestamps pour tracer génération

#### `notifications`
Journal des notifications envoyées
- Types : INSCRIPTION, PAIEMENT, RECU
- Canaux : SMS, EMAIL, PDF
- Statut de livraison

#### `moyens_paiement`
Configuration des moyens de paiement disponibles
- Lien vers les fournisseurs
- Configuration par défaut

---

## 4. SERVICES ET LOGIQUE MÉTIER

### Service: InscriptionService
**Responsabilités**:
- Créer/mettre à jour/supprimer inscriptions
- Valider unicité (candidat-concours)
- Générer numéro d'inscription
- Dispatcher événement InscriptionCreee

**Méthodes clés**:
```php
creer(array $data): Inscription
- Validation
- Auto-génération numéro_inscription
- Créer en BD
- Dispatcher InscriptionCreee

mettrAJour(Inscription $inscription, array $data): void
- Update champs

changer_statut(Inscription $inscription, string $statut): void
- Validation transition d'état
- Update + Log
```

### Service: PaiementService
**Responsabilités**:
- Initiation de paiements
- Appels API Mobile Money
- Confirmation de paiements
- Gestion des frais

**Méthodes clés**:
```php
initier(Inscription $inscription): Paiement
- Créer paiement
- Calculer frais
- Dispatcher PaiementInitie

callMobileMoneyAPI(Paiement $paiement): TransactionMobileMoney
- Valider numéro téléphone
- Détecter opérateur par prefix
- Appeler API
- Créer transaction
- Queue WebhookProcessJob

confirmer(TransactionMobileMoney $transaction): void
- Valider signature webhook
- Update statuts
- Dispatcher PaiementConfirme
```

### Service: NotificationService
**Responsabilités**:
- Orchestrer envois multi-canal
- Router vers adaptateurs appropriés

**Méthodes clés**:
```php
envoyer(Notification $notification): void
- Selon canal SMS/EMAIL/PDF
- Appeler adaptateur
- Update statut

envoyer_sms(string $numero, string $message): bool
envoyer_email(string $email, string $subject, string $body): bool
generer_pdf(Paiement $paiement): string
```

### Service: RecuService
**Responsabilités**:
- Génération de PDFs de reçus
- Stockage fichiers

**Méthodes clés**:
```php
generer(Paiement $paiement): RecuPaiement
- Créer PDF avec données paiement
- Sauvegarder fichier
- Créer enregistrement RecuPaiement

obtenir_chemin(RecuPaiement $recu): string
```

---

## 5. ÉVÉNEMENTS ET LISTENERS

### Event: InscriptionCreee
**Dispatché par** : InscriptionService::creer()
**Données** :
```php
public function __construct(
    public Inscription $inscription
) {}
```
**Listeners** :
- GenerateRecuPaiement : Génère reçu initial
- LogPaiementConfirme : Log l'événement

---

### Event: InscriptionPayee
**Dispatché par** : Mise à jour statut inscription
**Données** :
```php
public function __construct(
    public Inscription $inscription,
    public Paiement $paiement
) {}
```

---

### Event: PaiementInitie
**Dispatché par** : PaiementService::initier()
**Données** :
```php
public function __construct(
    public Paiement $paiement
) {}
```
**Listeners** :
- SendConfirmationNotifications : Notifie candidat

---

### Event: PaiementConfirme
**Dispatché par** : WebhookProcessJob lors confirmation
**Données** :
```php
public function __construct(
    public Paiement $paiement,
    public TransactionMobileMoney $transaction
) {}
```
**Listeners** :
- GenerateRecuJob : Queue génération PDF
- SendConfirmationJob : Queue envoi confirmations
- LogPaiementConfirme : Log l'événement

---

### Listener: GenerateRecuPaiement
- Implémente ShouldQueue
- Écoute InscriptionCreee
- Appelle RecuService::generer()

### Listener: SendConfirmationNotifications
- Implémente ShouldQueue
- Écoute PaiementInitie
- Crée notifications SMS + Email
- Queues les envois

### Listener: LogPaiementConfirme
- Implémente ShouldQueue
- Écoute PaiementConfirme
- Log l'événement dans logs métier

---

## 6. JOBS ASYNCHRONES

### Job: GenerateRecuJob
**Déclenché par** : PaiementConfirme event listener
**Responsabilités** :
- Récupérer Paiement + Inscription + Candidat
- Appeler RecuService::generer()
- Gérer erreurs
**Queue** : default
**Retries** : 3
**Timeout** : 60s

---

### Job: SendConfirmationJob
**Déclenché par** : PaiementConfirme event listener
**Responsabilités** :
- Récupérer Paiement + Candidat
- Préparer message
- Appeler NotificationService
**Queue** : default
**Retries** : 5 (plus d'essais pour notifications)
**Timeout** : 30s

---

### Job: WebhookProcessJob
**Déclenché par** : POST /api/webhooks/mobile-money
**Responsabilités** :
- Valider signature webhook
- Extraire référence externe
- Trouver TransactionMobileMoney
- Mettre à jour statut
- Dispatcher PaiementConfirme si succès
- Gestion des erreurs
**Queue** : default
**Retries** : 5 (critique pour paiements)
**Timeout** : 120s

---

## 7. ADAPTERS (PATTERN ADAPTER)

### Contracts

#### SMSInterface
```php
interface SMSInterface {
    public function envoyer(string $numero, string $message): bool;
}
```

#### PDFInterface
```php
interface PDFInterface {
    public function generer(array $data): string; // Retourne chemin fichier
}
```

#### AgregateurInterface
```php
interface AgregateurInterface {
    public function envoyer_notification(Notification $notif): bool;
}
```

### Adapters Implémentés

#### SMSAdapter
- Implémente SMSInterface
- Intègre avec API SMS (ex: Twilio, Nexmo)
- Gestion erreurs et retry
- Logging

#### PDFAdapter
- Implémente PDFInterface
- Génère PDFs via TCPDF/MPDF
- Templates avec données paiement
- Sauvegarde en storage/reçus/

#### AgregateurAdapter
- Implémente AgregateurInterface
- Orchestre envois multi-canal
- Route selon CanalNotification enum

---

## 8. ÉNUMÉRATIONS (ENUMS)

### StatutInscription
```php
enum StatutInscription: string {
    case EN_ATTENTE = 'EN_ATTENTE';
    case CONFIRMEE = 'CONFIRMEE';
    case REJETEE = 'REJETEE';
}
```

### StatutPaiement
```php
enum StatutPaiement: string {
    case EN_ATTENTE = 'EN_ATTENTE';
    case CONFIRME = 'CONFIRME';
    case ECHOUE = 'ECHOUE';
}
```

### CanalNotification
```php
enum CanalNotification: string {
    case SMS = 'SMS';
    case EMAIL = 'EMAIL';
    case PDF = 'PDF';
}
```

### TypeNotification
```php
enum TypeNotification: string {
    case INSCRIPTION = 'INSCRIPTION';
    case PAIEMENT = 'PAIEMENT';
    case RECU = 'RECU';
}
```

---

## 9. WORKFLOWS CLÉS

### Workflow A : Inscription Candidat
```
Étape 1: POST /api/inscriptions
         └─ Valider candidat existe
         └─ Valider concours actif
         └─ Valider pas déjà inscrit

Étape 2: InscriptionService::creer()
         ├─ Générer numéro_inscription unique
         ├─ Créer en BD
         ├─ Dispatcher InscriptionCreee

Étape 3: Listeners déclenchés async
         ├─ GenerateRecuPaiement
         │  └─ RecuService::generer() → PDF initial
         └─ LogPaiementConfirme
            └─ Log dans logs/

Résultat: Inscription créée, Candidat notifié
```

### Workflow B : Initiation Paiement
```
Étape 1: POST /api/paiements
         └─ Valider inscription existe
         └─ Valider pas déjà payée

Étape 2: PaiementService::initier()
         ├─ Copier montant inscription
         ├─ Déterminer fournisseur par prefix téléphone
         ├─ Calculer frais (ex: 3% pour MTN)
         ├─ Créer Paiement en BD
         ├─ Dispatcher PaiementInitie

Étape 3: SendConfirmationNotifications Listener
         ├─ Créer Notification SMS
         ├─ Créer Notification EMAIL
         ├─ Queue SendConfirmationJob

Étape 4: PaiementService::callMobileMoneyAPI()
         ├─ POST requête à API fournisseur
         ├─ Passer montant_total, numéro, référence
         ├─ Obtenir reference_externe
         ├─ Créer TransactionMobileMoney
         └─ Queue WebhookProcessJob en attente webhook

Résultat: Paiement initié, Candidat reçoit SMS/Email
En attente: Confirmation via webhook
```

### Workflow C : Confirmation Paiement (Webhook)
```
Étape 1: POST /api/webhooks/mobile-money
         ├─ Valider signature webhook
         └─ Queue WebhookProcessJob

Étape 2: WebhookProcessJob::handle()
         ├─ Valider payload webhook
         ├─ Trouver TransactionMobileMoney par reference_externe
         ├─ Update TransactionMobileMoney.statut = CONFIRMEE
         ├─ Update Paiement.statut = CONFIRME
         ├─ Update Inscription.statut = CONFIRMEE
         └─ Dispatcher PaiementConfirme

Étape 3: Listeners PaiementConfirme déclenchés
         ├─ GenerateRecuJob
         │  └─ RecuService::generer() → PDF final
         ├─ SendConfirmationJob
         │  └─ NotificationService::envoyer() SMS/Email/PDF
         └─ LogPaiementConfirme
            └─ Log complet de transaction

Résultat: Paiement confirmé, Candidat reçoit reçu
```

### Workflow D : Gestion des Erreurs Paiement
```
Si timeout (pas de webhook après 30 min):
├─ Scheduled task vérifie transactions EN_ATTENTE
├─ Appel API de vérification statut
└─ Si confirmé distant, trigger Workflow C
   Sinon, markerpaiement comme ECHOUE

Si erreur API:
├─ TransactionMobileMoney.statut = ECHOUEE
├─ Paiement.statut = ECHOUE
├─ Notification d'erreur au candidat
└─ Possibilité retry

Si validation échouée:
├─ HTTP 422 Unprocessable Entity
├─ Retourner erreurs validation
└─ Candidat corrige et re-try
```

---

## 10. ROUTES ET ENDPOINTS API

### Inscriptions
```
POST   /api/inscriptions              CreateInscriptionController
       Body: { candidat_id, concours_id }
       Response: 201 + Inscription JSON

GET    /api/inscriptions              ListInscriptionsController
       Query: ?filter=status&page=1&per_page=20
       Response: 200 + Collection paginated

GET    /api/inscriptions/:id          ShowInscriptionController
       Response: 200 + Inscription JSON

PATCH  /api/inscriptions/:id          UpdateInscriptionController
       Body: { montant, statut }
       Response: 200 + Inscription JSON

DELETE /api/inscriptions/:id          DestroyInscriptionController
       Response: 204 No Content
```

### Paiements
```
POST   /api/paiements                 CreatePaiementController
       Body: { inscription_id, numero_telephone }
       Response: 201 + Paiement JSON + redirect URL paiement

GET    /api/paiements/:id             ShowPaiementController
       Response: 200 + Paiement JSON + TransactionMobileMoney

POST   /api/paiements/:id/confirmer   ConfirmPaiementController
       Body: { code_confirmation }
       Response: 200 + Paiement confirmé

GET    /api/reçus/:id                 ShowRecuController
       Response: 200 + File PDF
```

### Webhooks
```
POST   /api/webhooks/mobile-money     WebhookController
       Headers: X-Signature-SHA256
       Body: { reference_externe, statut, code_reponse }
       Response: 200 OK (async processing)
```

### Admin (à implémenter)
```
GET    /api/admin/stats               Statistiques globales
GET    /api/admin/transactions        Historique transactions
POST   /api/admin/fournisseurs        Gérer fournisseurs
```

---

## 11. CONFIGURATION & VARIABLES ENVIRONNEMENT

### Essentielles
```env
APP_NAME=ConcourPay
APP_ENV=production
APP_DEBUG=false
APP_URL=https://concourpay.com

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=concourpay
DB_USERNAME=root
DB_PASSWORD=secret

QUEUE_CONNECTION=database  # ou redis
CACHE_DRIVER=redis
SESSION_DRIVER=cookie

MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=
MAIL_PASSWORD=
MAIL_FROM_ADDRESS=noreply@concourpay.com
```

### Mobile Money Providers
```env
MTN_API_URL=https://api.mtn.cm/...
MTN_API_KEY=xxx
MTN_API_SECRET=yyy

ORANGE_API_URL=https://api.orange.cm/...
ORANGE_API_KEY=xxx

MOOV_API_URL=https://api.moov.cm/...
MOOV_API_KEY=xxx
```

### SMS Provider
```env
SMS_PROVIDER=twilio  # ou nexmo, aws-sns
TWILIO_ACCOUNT_SID=xxx
TWILIO_AUTH_TOKEN=yyy
TWILIO_FROM_NUMBER=+XXX
```

### Webhook Signature
```env
WEBHOOK_SECRET_KEY=xxx
WEBHOOK_SIGNATURE_ALGORITHM=sha256
```

---

## 12. DIRECTIVES DE DÉVELOPPEMENT

### Conventions de Code
1. **Nommage** : camelCase variables, PascalCase classes, snake_case BD
2. **PSR-12** : Format via `php artisan pint`
3. **Type hints** : Obligatoire pour paramètres/return
4. **Docblocks** : Pour classes publiques et méthodes complexes
5. **Tests** : Minimum 80% couverture

### Création Nouvelle Feature
1. Créer migration
2. Créer Model + Factory
3. Créer Service
4. Créer Event si workflow asynchrone
5. Créer Controller + Routes
6. Créer Tests (Feature + Unit)
7. Implémenter Listeners si événementielle

### Best Practices
- ✅ Valider en entrée (Form Requests)
- ✅ Exceptions métier custom
- ✅ Logging transactions critiques
- ✅ Database transactions pour opérations multi-étapes
- ✅ Retry policies sur jobs externes
- ✅ Monitoring webhooks (timeout, duplicates)
- ❌ Pas de logique métier en controllers
- ❌ Pas de N+1 queries (eager loading)
- ❌ Pas de secrets en code

### Testing
```bash
# Lancer tests
php artisan test

# Mode watch
php artisan test --watch

# Coverage report
php artisan test --coverage --min=80
```

### Déploiement
```bash
# Pre-deployment
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Post-deployment
php artisan migrate --force
php artisan queue:restart
```

---

## 13. FICHIERS CLÉS

### Structure Essentiels
```
app/
├── Services/
│   ├── InscriptionService.php
│   ├── PaiementService.php
│   ├── NotificationService.php
│   └── RecuService.php
├── Events/
│   ├── InscriptionCreee.php
│   ├── PaiementInitie.php
│   ├── PaiementConfirme.php
│   └── InscriptionPayee.php
├── Listeners/
│   ├── GenerateRecuPaiement.php
│   ├── SendConfirmationNotifications.php
│   └── LogPaiementConfirme.php
├── Jobs/
│   ├── GenerateRecuJob.php
│   ├── SendConfirmationJob.php
│   └── WebhookProcessJob.php
├── Models/
│   ├── Candidat.php
│   ├── Inscription.php
│   ├── Paiement.php
│   ├── TransactionMobileMoney.php
│   ├── FournisseurMobileMoney.php
│   ├── RecuPaiement.php
│   └── Notification.php
├── Adapters/
│   ├── SMSAdapter.php
│   ├── PDFAdapter.php
│   └── AgregateurAdapter.php
├── Contracts/
│   ├── SMSInterface.php
│   ├── PDFInterface.php
│   └── AgregateurInterface.php
├── Enums/
│   ├── StatutPaiement.php
│   ├── StatutInscription.php
│   ├── CanalNotification.php
│   └── TypeNotification.php
└── Http/
    ├── Controllers/Api/
    ├── Requests/
    └── Resources/

database/
└── migrations/
    ├── 2026_05_02_113619_create_candidats_table.php
    ├── 2026_05_02_113620_create_concours_table.php
    ├── 2026_05_02_113622_create_inscriptions_table.php
    ├── 2026_05_02_113623_create_paiements_table.php
    ├── 2026_05_02_113621_create_fournisseurs_mobile_money_table.php
    ├── 2026_05_02_113623_create_transactions_mobile_money_table.php
    ├── 2026_05_02_113624_create_notifications_table.php
    └── 2026_05_02_113625_create_recus_paiement_table.php

routes/
└── api.php (à créer avec endpoints)
```

---

## 14. CONCEPTS CLÉS

### Détection d'Opérateur Mobile Money
```
Préfixes stockés en JSON pour chaque fournisseur:
{
  "MTN": ["650", "651", "655", "656", "657", "658", "659"],
  "ORANGE": ["660", "661", "662", "663"],
  "MOOV": ["640", "641", "642", "643"]
}

Logique: Extraire 3 premiers chiffres du numéro → lookup → fournisseur détecté
```

### Signature Webhook
```
Algorithme: HMAC-SHA256
Clé: WEBHOOK_SECRET_KEY (env)
Message: JSON payload brut

Validation:
1. Extraire X-Signature-SHA256 du header
2. Calculer signature = base64(hmac_sha256($payload, $secret))
3. Comparer signatures
4. Si mismatch → 401 Unauthorized
```

### Fournisseurs Mobile Money
Chacun a son API unique pour:
- Initiation paiement: POST avec montant, numéro, référence
- Retour: reference_externe, code_reponse
- Webhook: Confirmation async après paiement

Implémentation: Adapter par fournisseur pour abstraction

### Retry Policy
```
Jobs:
- GenerateRecuJob: 3 retry, 60s timeout
- SendConfirmationJob: 5 retry, 30s timeout
- WebhookProcessJob: 5 retry, 120s timeout (critique)

API Calls:
- Timeout par défaut: 30s
- Retry: 3 tentatives avec backoff exponentiel
```

---

## 15. STACK TECHNOLOGIQUE COMPLÈTE

| Composant | Technologie | Version | Rôle |
|-----------|-------------|---------|------|
| Framework | Laravel | 13.0 | Core framework |
| PHP | PHP | 8.3+ | Langage |
| Database | MySQL/SQLite | Latest | Stockage principal |
| Cache | Redis | 6+ | Cache + Session |
| Queue | Database/Redis | - | Async jobs |
| Template | Blade | Built-in | Backend templating |
| Frontend | Vite | 8.0 | Build tool |
| Styles | Tailwind CSS | 4.0 | Styling |
| Testing | PHPUnit | 12.5 | Unit & Feature tests |
| Validation | Validator | Built-in | Form validation |
| Authentication | Sanctum | Built-in | API tokens |
| Logging | Monolog | Built-in | Logging |
| PDF | TCPDF/MPDF | Latest | PDF generation |
| SMS | Twilio/Nexmo | API | SMS sending |
| Monitoring | Sentry (opt) | Latest | Error tracking |

---

## 16. CHECKPOINTS DE VALIDATION

### Avant Merge d'une Feature
- [ ] Tests passent (100% des cas nominaux + edge cases)
- [ ] Code formaté (php artisan pint)
- [ ] Database migrations testées (up + down)
- [ ] Events/Jobs loggés et testés
- [ ] Adapters mockés en tests
- [ ] Webhooks validés avec signature
- [ ] Documentation mise à jour
- [ ] No console warnings/errors

### Avant Production
- [ ] APP_DEBUG=false
- [ ] Tous les secrets en .env (pas en code)
- [ ] HTTPS partout
- [ ] Database backups configurés
- [ ] Monitoring alertes en place
- [ ] Rate limiting sur API
- [ ] CORS configuré correctement
- [ ] Webhook timeout handlers
- [ ] Rollback plan documenté

---

## 17. POINTS IMPORTANTS À RETENIR

1. **Architecture Event-Driven** : Les workflows critiques se font via événements et jobs async
2. **Universalité Fournisseurs** : Adapter pattern permet d'ajouter facilement nouveaux fournisseurs MM
3. **Fiabilité Paiements** : Triple confirmation (initiation, webhook, vérification état)
4. **Traçabilité Complète** : Toutes les transactions logguées et timestampées
5. **Scalabilité** : Queue système permet prise de charge + workers parallèles
6. **Sécurité Webhooks** : Signature HMAC-SHA256 obligatoire
7. **Notifications Résilientes** : Retry policies + fallback channels
8. **Testing Asynchrone** : Jobs mockés en tests pour déterminisme

---

**Document généré** : Mai 2026
**Version** : 1.0
**Maintenance** : À mettre à jour lors d'ajouts majeures
