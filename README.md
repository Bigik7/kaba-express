# Kaba Express

**Kaba Express** est une application de livraison express à Lomé (Togo). Elle relie les clients, les livreurs (salariés de la flotte et partenaires freelances), les admins de zone et le Super Admin.

Ce dépôt est le monorepo du projet : le design system Flutter, les trois applications (client, livreur, back-office), l'API NestJS et le site de démo statique.

Démo en ligne : https://kaba-express-demo.vercel.app

## Fonctionnalités

- Connexion par numéro de téléphone (+228) et code OTP à 6 chiffres.
- Sessions JWT avec jetons de rafraîchissement (rotation ; une réutilisation révoque la famille de jetons).
- Comptes et profils : `GET/PATCH /api/me`, `GET/PATCH /api/couriers/me`.
- Zones du Grand Lomé stockées en polygones PostGIS, avec détection de zone (`GET /api/zones/contains`).
- Rôles et cloisonnement côté serveur : Super Admin (toutes les zones) et Admin de zone (sa zone uniquement).
- Règles inter-zones pour les livreurs salariés et freelances (RG-17).
- Parcours client en mode démo : choix du véhicule, prix en FCFA arrondi à 50, commande, suivi en 5 étapes avec QR et PIN de retrait.
- Nouvelle direction artistique « Lomé Urban Courier » appliquée aux trois apps.

## Architecture et stack

| Dossier | Contenu |
| --- | --- |
| `packages/kaba_design_system/` | Charte « Lomé Urban Courier » : tokens, thème, composants, tests, vitrine `example/` |
| `packages/kaba_core/` | Modèles, enums, règles inter-zones, passerelle `KabaGateway`, client HTTP (Dio) et Socket.IO |
| `apps/client_app/` | App client (Flutter) |
| `apps/courier_app/` | App livreur (Flutter) |
| `apps/backoffice_web/` | Back-office web (Flutter) : Super Admin et Admin de zone |
| `backend/` | API NestJS, migrations PostGIS, seed Grand Lomé, gardes RBAC |
| `demo/` | Page d'accueil du site de démo statique |
| `scripts/` | `check_flutter.sh`, `build_demo_web.sh` |

Stack : Flutter / Dart, Riverpod, go_router, NestJS, PostgreSQL 16 + PostGIS, Redis (prévu pour le temps réel), Docker Compose.

## Installation et lancement

### Backend

Prérequis : Node.js 22 et Docker.

```bash
cd backend
cp .env.example .env
docker compose up -d
npm ci
npm test
npm run build
npm run start:dev
```

Santé : `GET http://localhost:3000/api/health`.

### Apps Flutter

Prérequis : Flutter 3.50 (Dart 3.14).

```bash
chmod +x scripts/check_flutter.sh
./scripts/check_flutter.sh
```

Ou app par app :

```bash
cd apps/client_app && flutter pub get && flutter run
cd apps/courier_app && flutter pub get && flutter run
cd apps/backoffice_web && flutter pub get && flutter run -d chrome
```

### Site de démo statique (sans backend)

```bash
./scripts/build_demo_web.sh
python3 -m http.server 8080 --directory build/kaba-demo-site
```

### Comptes de développement

En mode mock (`OTP_PROVIDER=mock`), le code OTP est `123456`. Les numéros de test (Super Admin `+228 90 00 00 01`, admins de zone, livreurs, client `+228 90 20 00 01`) sont listés dans le seed et servent uniquement au développement local.

## Roadmap

### Déjà fait
- [x] Phase 1 : design system Flutter « Lomé Urban Courier ».
- [x] Phase 2 : socle monorepo, Docker Compose (PostGIS, Redis), schéma de base, gardes Super Admin / Admin de zone.
- [x] Sprint 1 : authentification OTP, jetons JWT, comptes et profils, gestion des admins de zone et des livreurs.
- [x] Site de démo web statique et refonte de la direction artistique.

### Prochaines étapes
- [ ] Sprint 2 : commande, tarification selon la distance et paiement en espèces.
- [ ] PIN de livraison à 4 chiffres.
- [ ] Envoi réel des OTP par SMS ou WhatsApp (`OTP_PROVIDER=sms|whatsapp`).
- [ ] Suivi en temps réel des livreurs (Socket.IO, Redis).
- [ ] Polygones précis des zones du Grand Lomé (aujourd'hui des rectangles indicatifs).
- [ ] Paiements mobile money (TMoney, Flooz) et publication sur les stores.
