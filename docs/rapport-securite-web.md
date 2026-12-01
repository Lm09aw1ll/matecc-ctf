---
title: "Rapport de tests de sécurité web"
subtitle: "Référentiel pratique pour applications web et API en environnement CTF"
date: "1er décembre 2026"
lang: fr-FR
---

# Sommaire {.unnumbered}

- [Objet du document](#objet-du-document)
- [Synthèse de mission](#synthese-de-mission)
- [Règles de test](#regles-de-test)
- [Préparation de l’environnement](#preparation-de-lenvironnement)
- [Méthode et notation](#methode-et-notation)
- [Inventaire de la cible](#inventaire-de-la-cible)
- [Catalogue des tests](#catalogue-des-tests)
- [Utilisation des outils](#utilisation-des-outils)
- [Procédure d’usage de l’IA](#procedure-dusage-de-lia)
- [Registre d’exécution](#registre-dexecution)
- [Fiche de constat](#fiche-de-constat)
- [Recommandations générales](#recommandations-generales)
- [Ressources et dépôts](#ressources-et-depots)
- [Références de couverture](#references-de-couverture)
- [Conclusion](#conclusion)

# Objet du document

Ce rapport fournit une méthode d’évaluation réutilisable pour une application web ou une API de CTF. Il décrit les vérifications, les commandes et les scripts à adapter au routage de la cible. Les tests couvrent la reconnaissance, l’authentification, les autorisations, les IDOR, les CSRF, les XSS, les injections, les fichiers, les API, la logique métier, la configuration, les données et la journalisation.

Aucune cible, capture HTTP, source applicative ou observation de test n’a été fournie. Le présent document est donc un plan d’exécution professionnel, pas un rapport de résultats. Le statut initial de chaque test est « À exécuter ». Il faut consigner les observations réelles avant de conclure qu’un contrôle est présent ou absent.

# Synthèse de mission

| Champ | Valeur à compléter |
| --- | --- |
| Événement ou challenge | À compléter |
| URL de base autorisée | À compléter |
| Environnement | CTF, laboratoire ou préproduction à préciser |
| Périmètre confirmé | Hôtes, chemins, ports et API autorisés |
| Date et durée des tests | À compléter |
| Comptes de test | Utilisateur A, utilisateur B, rôle privilégié |
| Outils et versions | À compléter |
| Résultat global | À établir après exécution |

# Règles de test

Exécuter les commandes uniquement contre l’instance CTF ou le laboratoire explicitement autorisé. Remplacer chaque valeur fictive par une valeur de test. Utiliser des comptes et des objets jetables pour les opérations qui modifient l’état. Les scripts fournis privilégient les requêtes de lecture; les tests qui changent des données, envoient un courriel, suppriment un objet, déclenchent une charge coûteuse ou peuvent affecter d’autres joueurs restent manuels.

Ne pas lancer de force brute, de déni de service, de scan massif, de fuzzing sans limite, ni de test sur des systèmes tiers. Pour les cas nécessitant une interaction avec un navigateur ou une fonction d’administration, suivre le protocole du CTF et limiter la preuve à un compte de test. Si la réponse révèle des données qui ne sont pas nécessaires à la preuve, interrompre le test et ne pas les recopier.

Les commandes supposent Bash, curl et Python 3. Les commandes Burp Suite, ZAP, ffuf, openssl et websocat ne sont nécessaires que si l’outil correspondant est installé. Les variables sensibles doivent rester locales et être supprimées des journaux partagés.

# Préparation de l’environnement

Créer une configuration locale avec l’URL et les comptes fournis par le challenge. Ne pas enregistrer les cookies ou jetons dans le rapport.

    export BASE_URL='https://ctf.example'
    export HOST='ctf.example'
    export TEST_PATH='/api/profile'
    export COOKIE_A='session=REMPLACER_PAR_SESSION_A'
    export COOKIE_B='session=REMPLACER_PAR_SESSION_B'
    export OBJECT_PATH_A='/api/orders/1001'
    export OBJECT_PATH_B='/api/orders/1002'
    export PARAM='q'
    export CALLBACK_URL='https://callback-controle.example/ctf'
export BURP_CA_PEM='/chemin/vers/ca-burp.pem'

Le script compagnon est lancé avec un identifiant de test et les variables utiles. Exemple :

    chmod +x web_ctf_checks.sh
    ./web_ctf_checks.sh RECON-01
    ./web_ctf_checks.sh ACCESS-01

Pour inspecter les échanges dans Burp, ajouter le proxy local à curl :

    export HTTPS_PROXY='http://127.0.0.1:8080'
    curl -i --cacert "$BURP_CA_PEM" "$BASE_URL/"

Exporter l’autorité de certification de Burp et la passer à curl avec --cacert. Cela fait confiance au certificat d’interception local sans désactiver la validation TLS de la cible.

# Méthode et notation

Cartographier les pages, API, rôles et transitions métier avant de tester. Capturer une requête légitime, la rejouer sans modification, puis varier une seule donnée à la fois. Comparer les réponses entre deux sessions de test et entre les rôles. Garder une preuve minimale : requête, réponse pertinente, compte utilisé, horodatage et effet observé.

Prioriser les constats selon l’impact démontré, la facilité de reproduction, les privilèges requis et l’étendue des données ou fonctions concernées. Utiliser CVSS si le règlement le demande; préciser alors la version du calculateur et le vecteur. Les niveaux ci-dessous sont une aide de triage et ne remplacent pas le barème officiel du CTF.

| Niveau | Critère indicatif |
| --- | --- |
| Critique | Compromission étendue, exécution de code ou accès massif sans barrière réaliste |
| Élevé | Accès non autorisé à des données sensibles ou à une fonction privilégiée |
| Moyen | Impact réel mais limité, préconditions notables ou portée réduite |
| Faible | Information limitée ou défaut de défense en profondeur sans impact démontré |
| Informatif | Observation utile, sans vulnérabilité exploitable confirmée |

Statuts utilisés : À exécuter, Confirmé, Non observé, Non applicable, Bloqué. « Non observé » signifie que le test n’a pas confirmé le défaut dans les conditions précises décrites; ce n’est pas une preuve absolue d’absence.

# Inventaire de la cible

| Élément | À renseigner |
| --- | --- |
| Hôtes et ports autorisés |  |
| Pages et chemins importants |  |
| Endpoints API et versions |  |
| Rôles et comptes disponibles |  |
| Objets appartenant aux comptes A et B |  |
| Données ou actions interdites |  |
| Fenêtre et limites de débit |  |
| Points de contact ou consignes CTF |  |

# Catalogue des tests

Chaque test indique l’objectif, une commande de départ, le sous-commande du script compagnon et le comportement attendu. Les routes d’exemple sont fictives. Adapter les paramètres à l’application; une réponse différente n’est pas automatiquement une vulnérabilité.

## Reconnaissance et configuration

### RECON-01 Cartographie des réponses HTTP

Objectif : identifier les codes, redirections, types de contenu et en-têtes renvoyés sur les pages de base.

Commande :

    curl -sS -D - -o /dev/null "$BASE_URL/"

Script :

    ./web_ctf_checks.sh RECON-01

Attendu : les réponses ne révèlent pas de détails internes et les redirections aboutissent à une origine attendue. Consigner les en-têtes, sans interpréter un code isolé comme preuve.

### RECON-02 Découverte de fichiers publics

Objectif : vérifier quelques ressources standard exposées par conception ou par erreur.

Commande :

    for p in robots.txt sitemap.xml .well-known/security.txt; do curl -sS -o /dev/null -w "$p %{http_code}\n" "$BASE_URL/$p"; done

Script :

    ./web_ctf_checks.sh RECON-02

Attendu : aucun fichier de sauvegarde, secret, dépôt, configuration ou export privé n’est publiquement lisible. Limiter la vérification à une liste courte et au périmètre autorisé.

### RECON-03 Méthodes HTTP

Objectif : examiner les méthodes annoncées sans exécuter de suppression ou de modification.

Commande :

    curl -sS -i -X OPTIONS "$BASE_URL$TEST_PATH"

Script :

    ./web_ctf_checks.sh RECON-03

Attendu : seules les méthodes utiles sont annoncées et le contrôle d’autorisation s’applique aussi aux méthodes non standard. Ne pas envoyer DELETE, PUT ou PATCH sans objet jetable prévu par le CTF.

### RECON-04 Certificat et protocole TLS

Objectif : vérifier le nom, la validité et la négociation TLS du service.

Commande :

    openssl s_client -connect "$HOST:443" -servername "$HOST" -brief </dev/null

Script :

    ./web_ctf_checks.sh RECON-04

Attendu : certificat valide pour le nom ciblé, chaîne vérifiable et protocole moderne. Un certificat CTF auto-signé peut être prévu par l’exercice; le noter comme contrainte de laboratoire.

### RECON-05 En-têtes de sécurité

Objectif : relever CSP, HSTS, X-Content-Type-Options, Referrer-Policy, Permissions-Policy et protections d’intégration.

Commande :

    curl -sS -D - -o /dev/null "$BASE_URL/"

Script :

    ./web_ctf_checks.sh RECON-05

Attendu : les en-têtes conviennent au contexte et ne remplacent pas les contrôles serveur. Noter les absences comme points de configuration, puis démontrer séparément l’impact.

### RECON-06 CORS

Objectif : vérifier si une origine étrangère peut lire des réponses authentifiées.

Commande :

    curl -sS -i -H 'Origin: https://origine-inconnue.invalid' -H "Cookie: $COOKIE_A" "$BASE_URL$TEST_PATH"

Script :

    ./web_ctf_checks.sh RECON-06

Attendu : l’origine non approuvée n’est pas autorisée avec des identifiants. Vérifier Access-Control-Allow-Origin, Access-Control-Allow-Credentials et la variation selon Origin.

### RECON-07 Cache et confidentialité

Objectif : vérifier les directives de cache sur une page ou API authentifiée.

Commande :

    curl -sS -D - -o /dev/null -H "Cookie: $COOKIE_A" "$BASE_URL$TEST_PATH"

Script :

    ./web_ctf_checks.sh RECON-07

Attendu : les réponses contenant des données privées portent des directives adaptées, et une réponse de A n’est jamais servie à B. Vérifier le cache avec deux sessions de test seulement.

### RECON-08 Messages d’erreur et modes debug

Objectif : repérer traces, chemins, noms de tables, variables d’environnement ou erreurs détaillées.

Commande :

    curl -sS -i "$BASE_URL/$TEST_PATH?probe=%25"

Script :

    ./web_ctf_checks.sh RECON-08

Attendu : l’erreur est générique côté client et un identifiant de corrélation permet l’investigation côté serveur. Ne pas provoquer de charge ou d’erreur en boucle.

## Authentification et sessions

### AUTH-01 Énumération de comptes

Objectif : comparer les réponses pour un identifiant existant et un identifiant fictif sur une seule tentative chacun.

Commande :

    curl -sS -i -X POST "$BASE_URL/login" -H 'Content-Type: application/x-www-form-urlencoded' --data 'username=compte-fictif&password=mot-de-passe-fictif'

Script :

    ./web_ctf_checks.sh AUTH-01

Attendu : messages, codes, tailles et durées ne divulguent pas l’existence du compte. Ne pas automatiser de liste de noms ou de mots de passe.

### AUTH-02 Politique de mot de passe et limitation

Objectif : contrôler les règles et la limitation avec des comptes de test, sans force brute.

Commande :

    curl -sS -i -X POST "$BASE_URL/login" -H 'Content-Type: application/x-www-form-urlencoded' --data 'username=COMPTE_TEST&password=VALEUR_INCORRECTE'

Script :

    ./web_ctf_checks.sh AUTH-02

Attendu : les règles annoncées sont appliquées et les tentatives répétées déclenchent une limitation proportionnée. Le test manuel se limite au nombre d’essais permis par le règlement.

### AUTH-03 Réinitialisation et récupération

Objectif : tester expiration, usage unique, liaison au compte, anti-énumération et invalidation après changement.

Commande :

    curl -sS -i -X POST "$BASE_URL/password/reset-request" -H 'Content-Type: application/json' --data '{"email":"adresse-de-test@example.invalid"}'

Script :

    ./web_ctf_checks.sh AUTH-03

Attendu : un jeton court, aléatoire, à usage unique, lié au compte et invalidé après emploi. Le script ne déclenche pas l’envoi; vérifier manuellement avec la boîte de test fournie.

### AUTH-04 MFA et changements d’état

Objectif : vérifier que les routes sensibles exigent le second facteur et que l’étape MFA ne peut pas être sautée.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/account/security"

Script :

    ./web_ctf_checks.sh AUTH-04

Attendu : les opérations protégées refusent une session non vérifiée. Tester les transitions avec un compte CTF; ne pas verrouiller un compte tiers.

### AUTH-05 Cookies et fixation de session

Objectif : contrôler Secure, HttpOnly, SameSite, rotation après connexion et renouvellement après élévation.

Commande :

    curl -sS -D - -o /dev/null "$BASE_URL/login"

Script :

    ./web_ctf_checks.sh AUTH-05

Attendu : les attributs sont adaptés; l’identifiant de session change après authentification et après changement de privilège.

### AUTH-06 Déconnexion et expiration

Objectif : vérifier que la déconnexion invalide la session côté serveur et que les pages privées ne sont plus récupérables.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/logout"

Script :

    ./web_ctf_checks.sh AUTH-06

Attendu : le jeton est invalidé; un accès ultérieur avec l’ancien cookie est refusé. Rejouer uniquement avec un compte de test.

### AUTH-07 JWT et jetons porteurs

Objectif : inspecter algorithme, audience, expiration, émetteur, portée et informations confidentielles.

Commande :

    python3 -c 'import base64,sys; t=sys.argv[1].split("."); print(base64.urlsafe_b64decode(t[0]+"==")); print(base64.urlsafe_b64decode(t[1]+"=="))' "$JWT_TEST"

Script :

    ./web_ctf_checks.sh AUTH-07

Attendu : le jeton est signé et validé côté serveur, ses claims sont contrôlés et aucune donnée secrète n’est encodée en clair. Le décodage local ne vérifie pas la signature.

### AUTH-08 OAuth et fédération

Objectif : vérifier state, nonce, PKCE, redirect URI, audience et liaison de compte.

Commande :

    curl -sS -i "$BASE_URL/oauth/authorize"

Script :

    ./web_ctf_checks.sh AUTH-08

Attendu : les paramètres sont liés à la transaction et les URI de retour sont strictement validées. Vérifier le parcours réel dans le navigateur et les comptes de test.

## Autorisation et IDOR

### ACCESS-01 IDOR lecture horizontale

Objectif : vérifier qu’un utilisateur ne peut lire l’objet d’un autre en changeant son identifiant.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL$OBJECT_PATH_B"

Script :

    ./web_ctf_checks.sh ACCESS-01

Attendu : refus ou réponse expurgée, même si l’identifiant est deviné ou visible dans l’interface. Comparer à la lecture du même objet par son propriétaire B.

### ACCESS-02 IDOR écriture et suppression

Objectif : contrôler modification et suppression d’un objet appartenant à B.

Commande :

    curl -sS -i -X PATCH -H "Cookie: $COOKIE_A" -H 'Content-Type: application/json' "$BASE_URL$OBJECT_PATH_B" --data '{"label":"CTF-test"}'

Script :

    ./web_ctf_checks.sh ACCESS-02

Attendu : refus sans changement. Cette requête modifie potentiellement l’état : ne l’utiliser que sur un objet jetable explicitement prévu par le challenge; sinon rejouer dans Burp sans cliquer sur Send.

### ACCESS-03 Contrôle vertical des rôles

Objectif : vérifier qu’un utilisateur standard ne peut appeler les routes réservées à un rôle supérieur.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/admin"

Script :

    ./web_ctf_checks.sh ACCESS-03

Attendu : refus côté serveur, même si le bouton d’administration est masqué dans l’interface.

### ACCESS-04 Autorisation par fonction et méthode

Objectif : comparer le contrôle d’accès sur les variantes GET, POST et API d’une même fonction.

Commande :

    curl -sS -i -X OPTIONS -H "Cookie: $COOKIE_A" "$BASE_URL$TEST_PATH"

Script :

    ./web_ctf_checks.sh ACCESS-04

Attendu : chaque méthode et chaque route vérifient le rôle et l’état métier côté serveur. Les méthodes de mutation restent des tests manuels sur données jetables.

### ACCESS-05 Exposition et modification de propriétés

Objectif : détecter des champs sensibles renvoyés ou modifiables par mass assignment.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL$TEST_PATH"

Script :

    ./web_ctf_checks.sh ACCESS-05

Attendu : la réponse et les mises à jour ne contiennent que les champs autorisés au rôle. Ne pas envoyer de champ admin ou de propriété sensible sans objet jetable.

### ACCESS-06 Isolation entre tenants

Objectif : vérifier l’isolation des données, recherches, exports et compteurs entre deux organisations de test.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/api/tenant/ID_TENANT_B/records"

Script :

    ./web_ctf_checks.sh ACCESS-06

Attendu : l’appartenance est vérifiée au serveur pour chaque objet et chaque export. Le changement de tenant ne doit pas s’appuyer uniquement sur un champ fourni par le client.

## CSRF, CORS et intégration navigateur

### CSRF-01 Requête de changement d’état

Objectif : vérifier la protection des changements de profil, e-mail, mot de passe, préférences ou paiement.

Commande d’observation :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/account/profile"

Script :

    ./web_ctf_checks.sh CSRF-01

Attendu : chaque opération à effet exige un jeton imprévisible lié à la session ou une défense équivalente, et vérifie l’origine lorsque pertinent. Reproduire la soumission depuis une page locale uniquement sur un compte de test.

### CSRF-02 Jeton CSRF

Objectif : vérifier absence, valeur incorrecte, réutilisation, liaison de session et fuite dans les journaux ou URL.

Commande :

    curl -sS -i -X POST "$BASE_URL/account/preferences" -H "Cookie: $COOKIE_A" -H 'Content-Type: application/x-www-form-urlencoded' --data 'theme=test'

Script :

    ./web_ctf_checks.sh CSRF-02

Attendu : la requête sans jeton valide est refusée et ne modifie rien. Utiliser Burp Repeater sur un compte jetable pour les variantes de jeton.

### CSRF-03 SameSite et cookies

Objectif : examiner le comportement du navigateur lorsque la requête vient d’un autre site.

Commande :

    curl -sS -D - -o /dev/null "$BASE_URL/login"

Script :

    ./web_ctf_checks.sh CSRF-03

Attendu : SameSite est défini de façon cohérente et complète les protections CSRF. SameSite seul ne suffit pas à protéger chaque flux.

### BROWSER-01 Clickjacking

Objectif : vérifier si les pages sensibles peuvent être intégrées dans une iframe non approuvée.

Commande :

    curl -sS -D - -o /dev/null "$BASE_URL/account"

Script :

    ./web_ctf_checks.sh BROWSER-01

Attendu : CSP frame-ancestors ou X-Frame-Options protège les pages sensibles, selon les besoins de l’application.

## XSS et injections

### XSS-01 XSS réfléchie

Objectif : repérer une entrée renvoyée dans HTML sans encodage adapté au contexte.

Commande :

    curl -sS -G "$BASE_URL/search" --data-urlencode 'q=<xss-probe-481>'

Script :

    ./web_ctf_checks.sh XSS-01

Attendu : la valeur est encodée selon le contexte HTML, attribut, JavaScript ou URL. Une simple réflexion n’est pas une XSS confirmée; vérifier le DOM et l’exécution uniquement dans le navigateur du laboratoire.

### XSS-02 XSS stockée

Objectif : vérifier les commentaires, profils, tickets et autres contenus affichés à un autre utilisateur.

Commande d’observation :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/comments"

Script :

    ./web_ctf_checks.sh XSS-02

Attendu : l’entrée stockée est encodée pour chaque contexte avant affichage. Publier uniquement un marqueur inoffensif dans un espace de test; ne pas cibler un compte administrateur tiers.

### XSS-03 XSS DOM

Objectif : repérer les sources contrôlées par l’utilisateur et les sinks DOM dangereux.

Commande :

    curl -sS "$BASE_URL/" | rg -n 'innerHTML|outerHTML|document.write|eval\('

Script :

    ./web_ctf_checks.sh XSS-03

Attendu : les données non fiables sont traitées avec des API DOM sûres; CSP limite l’impact et ne remplace pas la correction.

### INJ-01 Injection SQL dans une recherche

Objectif : vérifier qu’une valeur spéciale ne change pas la structure de la requête ni ne révèle une erreur SQL.

Commande :

    curl -sS -G "$BASE_URL/search" --data-urlencode "q='"

Script :

    ./web_ctf_checks.sh INJ-01

Attendu : requête paramétrée, réponse contrôlée et absence d’erreur interne. Comparer seulement des requêtes de lecture à faible volume.

### INJ-02 Injection NoSQL ou filtre JSON

Objectif : vérifier que les objets JSON ne sont pas interprétés comme opérateurs non autorisés.

Commande :

    curl -sS -i -G "$BASE_URL/api/search" --data-urlencode 'filter[$ne]=null'

Script :

    ./web_ctf_checks.sh INJ-02

Attendu : validation de type et de schéma côté serveur, sans élargissement de résultats ni contournement d’authentification.

### INJ-03 Injection de commande

Objectif : repérer un paramètre transmis à un processus système sans exécuter d’action destructive.

Commande :

    curl -sS -G "$BASE_URL/lookup" --data-urlencode 'name=ctf-probe'

Script :

    ./web_ctf_checks.sh INJ-03

Attendu : appels système paramétrés et aucune interprétation de métacaractères. N’utiliser une preuve temporelle ou un callback que si le règlement autorise explicitement le test et que la cible est isolée.

### INJ-04 SSTI

Objectif : contrôler si un champ est évalué comme expression de template.

Commande :

    curl -sS -G "$BASE_URL/preview" --data-urlencode 'name={{7*7}}'

Script :

    ./web_ctf_checks.sh INJ-04

Attendu : la chaîne est traitée comme donnée et n’est pas évaluée. Tester d’abord une expression arithmétique inoffensive, sans accès système ni lecture de fichier.

### INJ-05 LDAP, XPath et paramètres dupliqués

Objectif : vérifier l’échappement des filtres d’annuaire et XML ainsi que le traitement des paramètres répétées.

Commande :

    curl -sS -i -G "$BASE_URL/search" --data-urlencode 'q=test' --data-urlencode 'q=autre'

Script :

    ./web_ctf_checks.sh INJ-05

Attendu : validation stricte des valeurs, comportement déterministe des paramètres dupliqués et absence de fuite d’erreurs internes.

### INJ-06 Désérialisation et validation de schéma

Objectif : contrôler les formats acceptés et les propriétés inattendues sans envoyer de gadget exécutable.

Commande :

    curl -sS -i -X POST "$BASE_URL/api/profile" -H "Cookie: $COOKIE_A" -H 'Content-Type: application/json' --data '{"displayName":"ctf-probe","unknownField":true}'

Script :

    ./web_ctf_checks.sh INJ-06

Attendu : schéma strict, propriétés inconnues rejetées ou ignorées sans effet privilégié. L’opération doit utiliser un compte et un objet jetables.

## Fichiers, traversal, SSRF et XML

### FILE-01 Téléversement de fichiers

Objectif : vérifier extension, type réel, nom, taille, stockage et accès après téléversement.

Commande :

    printf 'ctf upload canary\n' > canary.txt
    curl -sS -i -H "Cookie: $COOKIE_A" -F 'file=@canary.txt;type=text/plain' "$BASE_URL/upload"

Script :

    ./web_ctf_checks.sh FILE-01

Attendu : noms générés côté serveur, validation du contenu, taille limitée et stockage non exécutable hors webroot. Utiliser uniquement un fichier canari inoffensif et supprimer l’objet si le règlement l’autorise.

### FILE-02 Traversal et inclusion de fichier

Objectif : contrôler la normalisation des chemins et les accès hors du répertoire autorisé.

Commande :

    curl -sS -i -G "$BASE_URL/download" --data-urlencode 'file=CANARY_IN_SCOPE.txt'

Script :

    ./web_ctf_checks.sh FILE-02

Attendu : le serveur résout le chemin dans un répertoire autorisé. Utiliser un fichier canari fourni par le challenge; ne pas lire de fichier système réel.

### FILE-03 Archives et noms de fichiers

Objectif : vérifier traversal dans les archives, liens symboliques, collisions et limites d’extraction.

Commande :

    file archive-test.zip

Script :

    ./web_ctf_checks.sh FILE-03

Attendu : extraction dans une zone isolée, chemins normalisés, limites de taille et de nombre de fichiers. Ne pas créer d’archive-bombe ni d’archive susceptible de saturer le service.

### SSRF-01 Requête serveur vers une URL

Objectif : repérer une fonction de récupération d’URL et vérifier son filtrage avec un callback contrôlé.

Commande :

    curl -sS -i -G "$BASE_URL/fetch" --data-urlencode "url=$CALLBACK_URL"

Script :

    ./web_ctf_checks.sh SSRF-01

Attendu : destinations autorisées par liste positive, validation DNS et adresse après résolution, limitation des redirections et des protocoles. Ne pas viser des adresses internes ou des métadonnées cloud.

### XML-01 XXE et parseur XML

Objectif : déterminer si le parseur désactive les entités externes et les DTD.

Commande :

    curl -sS -i -X POST "$BASE_URL/import" -H 'Content-Type: application/xml' --data-binary @xxe-canary.xml

Script :

    ./web_ctf_checks.sh XML-01

Attendu : DTD et entités externes désactivées. Le fichier xxe-canary.xml doit pointer uniquement vers un endpoint callback que tu contrôles; ne pas lire de fichier local.

## API, GraphQL et WebSocket

### API-01 Inventaire et versions

Objectif : identifier les versions, chemins oubliés, endpoints de debug et formats alternatifs.

Commande :

    curl -sS -i "$BASE_URL/openapi.json"

Script :

    ./web_ctf_checks.sh API-01

Attendu : seules les API supportées sont exposées; les versions retirées et endpoints de test sont désactivés ou protégés.

### API-02 BOLA et autorisation par objet

Objectif : reprendre les tests IDOR sur chaque endpoint API acceptant un identifiant d’objet.

Commande :

    curl -sS -i -H "Authorization: Bearer $TOKEN_A" "$BASE_URL/api/orders/ID_B"

Script :

    ./web_ctf_checks.sh API-02

Attendu : le serveur vérifie l’utilisateur et le tenant propriétaire pour chaque requête, y compris les exports et téléchargements.

### API-03 Propriétés sensibles et mass assignment

Objectif : vérifier les champs retournés et les propriétés acceptées par les API.

Commande :

    curl -sS -i -H "Authorization: Bearer $TOKEN_A" "$BASE_URL/api/me"

Script :

    ./web_ctf_checks.sh API-03

Attendu : filtrage par rôle, schéma explicite et absence de champs secrets. Les appels de modification restent manuels sur données jetables.

### API-04 Limites de ressources

Objectif : évaluer pagination, taille de page, profondeur, lots et limites de débit à faible volume.

Commande :

    curl -sS -i -G "$BASE_URL/api/items" --data-urlencode 'limit=10'

Script :

    ./web_ctf_checks.sh API-04

Attendu : plafonds côté serveur et réponses 429 ou équivalent après la limite prévue. Ne pas lancer de test de charge.

### API-05 GraphQL

Objectif : examiner introspection, autorisation des résolveurs, profondeur et quantité de champs.

Commande :

    curl -sS -i -X POST "$BASE_URL/graphql" -H 'Content-Type: application/json' --data '{"query":"{ __typename }"}'

Script :

    ./web_ctf_checks.sh API-05

Attendu : autorisation par objet et champ, limites de complexité, de profondeur et de lots. Une introspection activée n’est pas à elle seule une vulnérabilité.

### API-06 WebSocket

Objectif : vérifier authentification, autorisation des messages, origine et expiration de session.

Commande :

    websocat -v "$BASE_URL"

Script :

    ./web_ctf_checks.sh API-06

Attendu : handshake et messages contrôlés; la reconnexion ne contourne pas les rôles. Remplacer l’URL par le schéma ws ou wss exact fourni par l’application.

### API-07 OAuth et scopes API

Objectif : vérifier audience, portée, durée et révocation des jetons d’API.

Commande :

    curl -sS -i -H "Authorization: Bearer $TOKEN_A" "$BASE_URL/api/me"

Script :

    ./web_ctf_checks.sh API-07

Attendu : chaque jeton ne permet que les opérations et ressources correspondant à son audience et à ses scopes.

## Logique métier, disponibilité et journalisation

### LOGIC-01 Prix, quantités et coupons

Objectif : vérifier qu’un prix, un total, une remise ou une quantité ne peut pas être manipulé côté client.

Commande :

    curl -sS -i "$BASE_URL/cart"

Script :

    ./web_ctf_checks.sh LOGIC-01

Attendu : calculs critiques côté serveur et limites métier explicites. Tester les modifications sur panier de test, jamais sur une transaction réelle.

### LOGIC-02 Séquence de workflow

Objectif : tenter l’accès direct à une étape sans satisfaire les étapes précédentes.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/checkout/confirm"

Script :

    ./web_ctf_checks.sh LOGIC-02

Attendu : transitions vérifiées côté serveur; un identifiant de page ou un champ caché ne suffit pas à autoriser l’étape.

### LOGIC-03 Répétition et idempotence

Objectif : vérifier qu’une action répétée ne crée pas plusieurs paiements, crédits ou demandes.

Commande :

    curl -sS -i -H 'Idempotency-Key: ctf-test-unique' -H "Cookie: $COOKIE_A" "$BASE_URL/api/action-status"

Script :

    ./web_ctf_checks.sh LOGIC-03

Attendu : opérations idempotentes ou protégées contre le rejeu. N’effectuer les répétitions que sur une fonction sans effet financier et avec un compte jetable.

### LOGIC-04 Conditions de concurrence

Objectif : rechercher une double consommation ou une course entre vérification et mise à jour.

Commande :

    Burp Repeater : envoyer simultanément deux requêtes identiques sur un objet de test jetable.

Script :

    ./web_ctf_checks.sh LOGIC-04

Attendu : invariants atomiques côté serveur. Exécuter seulement dans un environnement isolé, sur des objets jetables et si le règlement autorise explicitement ce test.

### AVAIL-01 Limitation de débit

Objectif : vérifier les limites sur une route publique ou un endpoint de test, à cadence basse.

Commande :

    for i in 1 2 3; do curl -sS -o /dev/null -w '%{http_code}\n' "$BASE_URL/api/status"; sleep 1; done

Script :

    ./web_ctf_checks.sh AVAIL-01

Attendu : limites adaptées aux routes sensibles, réponse documentée et absence de verrouillage global. Le script ne fait que trois requêtes espacées.

### LOG-01 Journalisation et alertes

Objectif : vérifier que les événements d’authentification et d’accès refusé sont traçables sans exposer les secrets.

Commande :

    curl -sS -i -H 'X-Request-ID: ctf-test-log-001' "$BASE_URL/admin"

Script :

    ./web_ctf_checks.sh LOG-01

Attendu : l’événement est corrélable côté défense, les secrets et cookies ne sont pas journalisés, et les erreurs client ne contiennent pas de traces internes.

## Client, données et chaîne logicielle

### CLIENT-01 Secrets dans le client

Objectif : examiner HTML et JavaScript livré pour repérer clés privées, jetons durables ou secrets de service.

Commande :

    curl -sS "$BASE_URL/" | rg -n -i 'api[_-]?key|secret|token|password'

Script :

    ./web_ctf_checks.sh CLIENT-01

Attendu : seules des clés publiques prévues pour le client sont exposées. Une correspondance textuelle doit être vérifiée manuellement avant de conclure.

### CLIENT-02 Source maps et fichiers statiques

Objectif : repérer les fichiers source et configurations livrés par erreur.

Commande :

    curl -sS -o /dev/null -w '%{http_code}\n' "$BASE_URL/main.js.map"

Script :

    ./web_ctf_checks.sh CLIENT-02

Attendu : aucune information sensible n’est incluse dans les artefacts publics; retirer ou protéger les sources maps selon le contexte.

### CLIENT-03 postMessage et stockage navigateur

Objectif : vérifier origine, validation des messages, stockage local et données sensibles côté navigateur.

Commande :

    curl -sS "$BASE_URL/" | rg -n 'postMessage|addEventListener\(.message|localStorage|sessionStorage'

Script :

    ./web_ctf_checks.sh CLIENT-03

Attendu : origine exacte et schéma de données vérifiés; données sensibles absentes du stockage accessible aux scripts.

### DATA-01 Données personnelles et réponses excessives

Objectif : vérifier minimisation des données, exports, journaux et réponses API.

Commande :

    curl -sS -i -H "Cookie: $COOKIE_A" "$BASE_URL/api/me"

Script :

    ./web_ctf_checks.sh DATA-01

Attendu : seules les données nécessaires au rôle et à l’action sont renvoyées; les exports sont protégés comme les pages.

### SUPPLY-01 Dépendances et intégrité des ressources

Objectif : repérer versions obsolètes connues, dépendances non maîtrisées, scripts tiers et absence d’intégrité.

Commande :

    curl -sS "$BASE_URL/" | rg -o 'https?://[^" ]+\.js[^" ]*'

Script :

    ./web_ctf_checks.sh SUPPLY-01

Attendu : dépendances inventoriées et maintenues, ressources tierces limitées, intégrité des scripts statiques vérifiée lorsque nécessaire. Confirmer les versions avec les sources du challenge.

# Utilisation des outils

## curl et Burp Suite

Utiliser curl pour établir une ligne de base et Burp Repeater pour modifier une requête capturée. Comparer d’abord A et B avec la même méthode, le même chemin et le même objet. Intruder ou ffuf ne doivent servir qu’à une petite liste, à faible cadence et lorsque le règlement autorise explicitement l’énumération.

Commande ffuf à faible cadence sur une route autorisée :

    ffuf -w wordlist-courte.txt -u "$BASE_URL/FUZZ" -rate 2 -t 1 -maxtime 30 -mc 200,204,301,302,401,403

La taille de wordlist doit rester limitée. Ne pas lancer de récursion ou de scan de sous-domaines sans autorisation explicite.

## OWASP ZAP

ZAP peut servir de proxy pour l’exploration manuelle et d’aide à la revue passive. Démarrer en mode passif. Un scan actif envoie des charges et peut modifier ou perturber l’application; le réserver au laboratoire isolé et aux règles du CTF.

Exemple d’exploration locale d’un laboratoire :

    docker run --rm -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t "$BASE_URL" -m 1

Vérifier la documentation du projet pour le tag et les options du moment avant exécution.

## Contrôle des scripts

Avant d’exécuter un dépôt trouvé en ligne, lire son README, vérifier sa provenance et ses dépendances, examiner les commandes qui touchent au réseau, puis le lancer dans un conteneur ou une VM de test. Ne jamais fournir de cookie, jeton, flag ou fichier privé à un service tiers sans vérifier la politique de confidentialité du CTF et de l’outil.

# Procédure d’usage de l’IA

L’IA peut aider à classer une observation, expliquer une réponse HTTP, proposer une hypothèse et relire un script. Elle peut inventer des endpoints, confondre un comportement normal avec une faille ou proposer une commande inadaptée. Vérifier chaque affirmation sur la cible et dans la documentation officielle.

Pour obtenir une aide exploitable, fournir :

- l’énoncé exact et les limites du challenge;
- les routes et rôles déjà identifiés;
- une requête et sa réponse expurgées des cookies, jetons, mots de passe et flags;
- l’hypothèse testée et le résultat attendu;
- les commandes déjà exécutées et leurs sorties utiles;
- les outils disponibles et les contraintes de débit ou de mutation.

Demander une seule expérience à la fois :

    Analyse cette requête HTTP et sa réponse pour un challenge CTF autorisé. Résume le comportement observé, propose trois hypothèses classées, puis une seule expérience de faible impact pour départager les deux premières. Donne la commande exacte avec des variables de remplacement, explique le résultat attendu pour chaque issue, et précise les limites de ton analyse. N’invente ni endpoint ni résultat. Ne propose aucune action destructive ou hors périmètre.

Après chaque test, transmettre uniquement la sortie nécessaire. Demander à l’IA d’expliquer pourquoi le résultat confirme ou rejette l’hypothèse, puis reproduire manuellement la conclusion. Un agent autonome ne doit pas recevoir un accès réseau général à partir d’un simple nom de challenge.

# Registre d’exécution

Renseigner le statut et le numéro de preuve après chaque vérification. Les lignes commencent toutes à « À exécuter ».

| Test | Statut | Preuve ou constat |
| --- | --- | --- |
| RECON-01 | À exécuter |  |
| RECON-02 | À exécuter |  |
| RECON-03 | À exécuter |  |
| RECON-04 | À exécuter |  |
| RECON-05 | À exécuter |  |
| RECON-06 | À exécuter |  |
| RECON-07 | À exécuter |  |
| RECON-08 | À exécuter |  |
| AUTH-01 | À exécuter |  |
| AUTH-02 | À exécuter |  |
| AUTH-03 | À exécuter |  |
| AUTH-04 | À exécuter |  |
| AUTH-05 | À exécuter |  |
| AUTH-06 | À exécuter |  |
| AUTH-07 | À exécuter |  |
| AUTH-08 | À exécuter |  |
| ACCESS-01 | À exécuter |  |
| ACCESS-02 | À exécuter |  |
| ACCESS-03 | À exécuter |  |
| ACCESS-04 | À exécuter |  |
| ACCESS-05 | À exécuter |  |
| ACCESS-06 | À exécuter |  |
| CSRF-01 | À exécuter |  |
| CSRF-02 | À exécuter |  |
| CSRF-03 | À exécuter |  |
| BROWSER-01 | À exécuter |  |
| XSS-01 | À exécuter |  |
| XSS-02 | À exécuter |  |
| XSS-03 | À exécuter |  |
| INJ-01 | À exécuter |  |
| INJ-02 | À exécuter |  |
| INJ-03 | À exécuter |  |
| INJ-04 | À exécuter |  |
| INJ-05 | À exécuter |  |
| INJ-06 | À exécuter |  |
| FILE-01 | À exécuter |  |
| FILE-02 | À exécuter |  |
| FILE-03 | À exécuter |  |
| SSRF-01 | À exécuter |  |
| XML-01 | À exécuter |  |
| API-01 | À exécuter |  |
| API-02 | À exécuter |  |
| API-03 | À exécuter |  |
| API-04 | À exécuter |  |
| API-05 | À exécuter |  |
| API-06 | À exécuter |  |
| API-07 | À exécuter |  |
| LOGIC-01 | À exécuter |  |
| LOGIC-02 | À exécuter |  |
| LOGIC-03 | À exécuter |  |
| LOGIC-04 | À exécuter |  |
| AVAIL-01 | À exécuter |  |
| LOG-01 | À exécuter |  |
| CLIENT-01 | À exécuter |  |
| CLIENT-02 | À exécuter |  |
| CLIENT-03 | À exécuter |  |
| DATA-01 | À exécuter |  |
| SUPPLY-01 | À exécuter |  |

# Fiche de constat

Dupliquer cette fiche pour chaque vulnérabilité confirmée.

| Champ | Contenu |
| --- | --- |
| Identifiant | WEB-FIND-XX |
| Titre | Nom précis du défaut |
| Sévérité et justification | Impact, portée, préconditions |
| Actif et endpoint | Hôte, méthode, route, paramètre |
| Rôle et session | Compte de test utilisé, sans secret |
| Préconditions | État nécessaire pour reproduire |
| Étapes | Séquence minimale et répétable |
| Preuve | Requête/réponse expurgée, capture ou hash |
| Résultat attendu | Comportement sécurisé |
| Résultat observé | Fait mesuré, sans interprétation excessive |
| Impact | Données ou actions réellement accessibles |
| Recommandation | Correction testable |
| Retest | Résultat après correction |

## Format d’une preuve

Conserver une requête reproductible et la réponse utile. Masquer les cookies, Authorization, e-mails personnels, jetons, secrets et flags. Ne garder qu’un échantillon minimal de données. Ajouter l’horodatage, l’identifiant du test et le compte de test. Pour une XSS, prouver le contexte d’exécution dans un navigateur du laboratoire avec une action inoffensive; une chaîne réfléchie seule n’est pas une preuve d’exécution.

# Recommandations générales

Appliquer l’autorisation côté serveur à chaque route, objet, champ et action. Utiliser des requêtes paramétrées et une validation de schéma. Encoder les sorties selon le contexte, protéger les opérations avec état contre CSRF, sécuriser les sessions et limiter les jetons par audience et portée. Valider les destinations SSRF après résolution DNS, limiter les redirections et désactiver les entités XML externes. Conserver les fichiers hors webroot, les servir avec un type contrôlé et limiter la taille.

Centraliser les contrôles de rôles et de tenants, imposer des limites de débit et de ressources, éviter les détails internes dans les erreurs, journaliser les événements de sécurité sans données secrètes, puis retester chaque correction avec la preuve originale et un cas négatif.

# Ressources et dépôts

## Référentiels de test

- [OWASP Web Security Testing Guide version stable](https://owasp.org/www-project-web-security-testing-guide/). Référence pour la méthodologie et les scénarios de test. La version publiée v4.2 est stable; la branche 5.0 est en développement.
- [OWASP Application Security Verification Standard](https://asvs.owasp.org/). Exigences vérifiables pour les contrôles d’applications web; version stable consultée : ASVS 5.0.0.
- [OWASP Top 10 2025](https://top10.owasp.org/2025/). Vue d’ensemble des risques web de la version 2025.
- [OWASP API Security Top 10 2023](https://owasp.org/API-Security/editions/2023/en/0x00-header/). Référence sur BOLA, authentification, propriété des objets, ressources et inventaire d’API.
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/). Fiches pratiques sur XSS, CSRF, SSRF, téléversement, sessions, JWT et autres contrôles.

## Entraînement et laboratoires web

- [PortSwigger Web Security Academy](https://portswigger.net/web-security). Cours et laboratoires interactifs gratuits par vulnérabilité.
- [OWASP Juice Shop](https://github.com/juice-shop/juice-shop). Application volontairement vulnérable à installer localement pour s’entraîner.
- [OWASP ZAP](https://github.com/zaproxy/zaproxy). Proxy et outil d’analyse web; commencer par l’exploration passive dans un environnement autorisé.

## Références et outils en dépôt GitHub

- [PayloadsAllTheThings](https://github.com/swisskyrepo/PayloadsAllTheThings). Exemples classés par vulnérabilité, dont IDOR, XSS, CSRF, SQLi, SSRF, XXE, GraphQL et logique métier. Lire le contexte et adapter au laboratoire plutôt que copier une charge au hasard.
- [SecLists](https://github.com/danielmiessler/SecLists). Listes de chemins et chaînes de test. Utiliser des listes courtes et une cadence faible dans les CTF.
- [ffuf](https://github.com/ffuf/ffuf). Fuzzer web rapide; borner le débit, le nombre de threads et la durée.
- [BoxPwnr](https://github.com/0ca/BoxPwnr). Projet de recherche et de benchmark d’agents LLM sur des plateformes de challenges. Les résultats ne garantissent pas la résolution d’un challenge donné.
- [NYU CTF Bench](https://github.com/NYU-LLM-CTF/NYU_CTF_Bench). Corpus et scripts de recherche pour évaluer des agents LLM sur des challenges CTF.
- [CTF Dojo](https://github.com/amazon-science/CTF-Dojo). Projet de recherche sur l’entraînement d’agents de langage à partir de trajectoires CTF.

## Méthode pour choisir une ressource

Commencer par l’OWASP WSTG pour structurer le test, puis utiliser l’ASVS pour traduire le contrôle attendu en exigence vérifiable. Pour pratiquer une vulnérabilité, préférer les laboratoires PortSwigger ou Juice Shop. Utiliser PayloadsAllTheThings pour comprendre les variantes, SecLists et ffuf seulement pour une découverte bornée, puis ZAP ou Burp pour rejouer les requêtes. Les agents CTF sont des aides expérimentales : ils peuvent consommer des ressources, envoyer des requêtes inattendues ou divulguer du contexte à un fournisseur de modèle. Les exécuter dans un environnement isolé et vérifier chaque action.

# Références de couverture

Le catalogue suit les familles du WSTG : collecte d’information, configuration, identité, authentification, autorisation, sessions, validation des entrées, erreurs, cryptographie, logique métier et sécurité côté client. Les cas API reprennent notamment les thèmes BOLA, authentification, autorisation de fonction et de propriété, consommation de ressources, SSRF, mauvaise configuration, inventaire et consommation d’API tierces.

# Conclusion

Ce document donne un cadre de test étendu, des commandes de départ, un script compagnon et des ressources de référence. Les constats, niveaux de risque et conclusions restent à établir sur l’instance du CTF, avec des preuves reproductibles et les limites propres au règlement du challenge.
