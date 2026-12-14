# DecenTube

Plateforme vidéo décentralisée et open source, construite et gérée par des agents IA sous la gouvernance de ses utilisateurs.

- **10 %** des bénéfices (en crypto) pour le fondateur
- **90 %** pour la communauté : créateurs, hébergeurs de nœuds, modération et budget de tokens IA

## Structure
- `orchestrator/` : répartit les tâches entre les agents (Claude Agent SDK)
- `agents/` : rôle et consignes de chaque agent
- `contracts/` : smart contracts (répartition 10/90)
- `docs/` : vision, gouvernance, garde-fous

## Garde-fous
Trésorerie en multisig humain, audit humain des contrats, arrêt d'urgence contrôlé par la DAO. Voir `docs/garde-fous.md`.

## Lancer
```bash
pip install -r orchestrator/requirements.txt
export ANTHROPIC_API_KEY=...
python orchestrator/main.py "Forker PeerTube et intégrer le contrat de répartition"
```
Licence : AGPL-3.0

## Tests du contrat
```bash
git submodule update --init
forge test
```

## Instance PeerTube de test
```bash
cd peertube && cp .env.exemple .env   # puis changer les mots de passe
docker compose up -d
```
Ouvrir http://localhost:9000 (compte `root`, mot de passe `PT_INITIAL_ROOT_PASSWORD`).
