# Feuille de route du MVP

*Rédigée par l'agent architecte. Chaque étape est relue par l'agent relecteur avant d'être fusionnée.*

## Objectif du MVP
Une personne peut publier une vidéo, une autre peut la regarder et payer un pourboire en crypto, et le pourboire est réparti 10/90 automatiquement. Le tout sur un testnet, sans argent réel.

## Phase 1 : socle vidéo
| Tâche | Agent | Critère de fin |
|---|---|---|
| Écrire `docker-compose.yml` et déployer une instance PeerTube de test | DevOps | `docker compose up` suffit ; une vidéo est publiée et lisible |
| Documenter l'installation | Développeur | Un testeur externe suit le guide de zéro et lance le projet en moins de 15 min (temps noté dans l'issue) |

## Phase 2 : paiements 10/90 (testnet)
| Tâche | Agent | Critère de fin |
|---|---|---|
| Tests Foundry du contrat (fait) | Développeur | Partage 10/90, arrondis, pause et retraits couverts ; 8 tests sur 8 réussis |
| Choisir le réseau (Base Sepolia ou Polygon Amoy) | Architecte | Décision écrite avec justification |
| Créer le multisig Safe de test (gardien et trésorerie) | Trésorier + humains | Adresse du Safe publiée ; elle est nécessaire au déploiement car `guardian` est immuable |
| Script de déploiement du `RevenueSplitter` (gardien = Safe) | Développeur | Contrat déployé sur le testnet, adresse publiée |
| Plugin PeerTube « Pourboire » relié au contrat | Développeur | Un pourboire de test arrive dans le contrat et `owed[founder]` vaut exactement 10 % du montant |
| Tests automatiques sur GitHub (CI) (fait) | DevOps | Chaque pull request lance `forge test` |
| Revue sécurité du contrat et du plugin | Sécurité | Rapport publié dans `docs/` |

## Phase 3 : gouvernance et redistribution
| Tâche | Agent | Critère de fin |
|---|---|---|
| Pause d'urgence par le Safe | Trésorier + humains | Le Safe active puis lève la pause sur le testnet |
| Retrait des 90 % par le Safe | Trésorier + humains | Un retrait de test via `withdraw` arrive dans le Safe |
| Règle de partage des 90 % (créateurs, nœuds, budget IA) | Architecte | Proposition soumise au vote |
| Espace de vote (Snapshot) | DevOps | Un premier vote de test est clôturé |

## Phase 4 : agents en production
| Tâche | Agent | Critère de fin |
|---|---|---|
| Agent de modération branché sur les signalements PeerTube | Modération | Un signalement de test est traité et journalisé |
| Agent trésorier qui prépare les répartitions | Trésorier | Une transaction est proposée au multisig, jamais signée par l'agent |
| Orchestrateur planifié (clé API, budget plafonné) | DevOps | Tourne seul chaque jour ; plafond fixé dans la Console Anthropic et vérifié chaque mois ; aucune clé privée de portefeuille n'est donnée aux agents |

## Choix de conception
- **Pause partielle, voulue** : la pause bloque les nouveaux paiements, mais les retraits restent possibles, pour que l'argent déjà reçu ne soit jamais bloqué.

## Hors MVP (plus tard)
Stockage IPFS/Arweave, recommandations ouvertes, application mobile, token de gouvernance (après avis juridique).

## Conditions avant le mainnet
1. Audit humain du contrat.
2. Avis juridique (MiCA, responsabilité des contenus).
3. Multisig en place, avec des signataires humains identifiés.
