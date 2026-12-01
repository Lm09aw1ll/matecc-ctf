# matecc-ctf

Kit pratique en français pour tester et documenter la sécurité web dans un CTF ou un laboratoire explicitement autorisé.

## Contenu

- Rapport Word avec 58 contrôles, commandes, résultats attendus, registre d’exécution et fiche de constat.
- Source Markdown du rapport pour faciliter les modifications et les contributions.
- Un script exécutable par contrôle dans scripts/tests/. Chaque entrée réutilise le lanceur commun; les vérifications susceptibles de modifier des données restent manuelles.
- Ressources OWASP, PortSwigger, labs et projets GitHub d’aide/benchmark CTF, dont des outils autour de l’IA.

[Télécharger le rapport Word](docs/Rapport_tests_securite_web_CTF.docx) · [Lire la source Markdown](docs/rapport-securite-web.md) · [Voir le script](scripts/web_ctf_checks.sh)

## Démarrage

~~~bash
git clone https://github.com/Lm09aw1ll/matecc-ctf.git
cd matecc-ctf
cp .env.example .env
# Remplacer les valeurs fictives par celles du CTF autorisé.
set -a
. ./.env
set +a
./scripts/tests/RECON-01.sh
~~~

Les scripts utilisent les variables exportées par le shell; ils ne chargent pas automatiquement le fichier .env. Le rapport reste un plan de test : aucun résultat n’est déclaré sans vérification sur la cible.

Pour exécuter un autre contrôle, lancer le fichier correspondant, par exemple scripts/tests/ACCESS-01.sh ou scripts/tests/XSS-01.sh. La liste complète se trouve dans scripts/tests/README.md.

## Périmètre des contrôles

Reconnaissance, configuration, authentification, sessions, autorisation et IDOR/BOLA, CSRF/CORS, XSS, injections, fichiers, traversal, SSRF, XXE, API, GraphQL, WebSocket, logique métier, limites de débit, journaux, sécurité client, données et dépendances.

Respecter le périmètre et les règles du challenge. Utiliser des comptes et objets jetables. Le script évite les scans massifs et indique les cas à réaliser manuellement.

## Ressources

- OWASP WSTG : https://owasp.org/www-project-web-security-testing-guide/
- OWASP ASVS : https://asvs.owasp.org/
- PortSwigger Academy : https://portswigger.net/web-security
- OWASP Juice Shop : https://github.com/juice-shop/juice-shop
- OWASP ZAP : https://github.com/zaproxy/zaproxy
- PayloadsAllTheThings : https://github.com/swisskyrepo/PayloadsAllTheThings
- SecLists : https://github.com/danielmiessler/SecLists
- Agents et benchmarks CTF assistés par IA : https://github.com/0ca/BoxPwnr, https://github.com/NYU-LLM-CTF/NYU_CTF_Bench, https://github.com/amazon-science/CTF-Dojo

Ne pas transmettre de cookies, jetons, flags ni données privées à un service externe. Vérifier les hypothèses de l’IA sur le challenge.

## Arborescence

~~~text
docs/
  Rapport_tests_securite_web_CTF.docx
  rapport-securite-web.md
scripts/
  web_ctf_checks.sh
.env.example
~~~
