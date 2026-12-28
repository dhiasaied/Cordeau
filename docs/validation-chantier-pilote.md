# Plan de validation sur un chantier pilote

Ce document décrit comment vérifier Cordeau sur un vrai chantier avant de le généraliser. Il distingue ce que les tests automatiques vérifient déjà de ce qui doit être observé sur place.

**Aucun chantier pilote n'a encore eu lieu.** Les cases sont à cocher pendant l'essai.

## Objectifs

1. Chaque intervenant retrouve ses tâches et ses documents sans aide.
2. Les saisies faites sans réseau arrivent toutes au serveur.
3. Personne ne voit ni ne modifie ce que son rôle interdit.
4. L'équipe préfère Cordeau à ses échanges actuels pour les sujets couverts.

## Cadre proposé

| Élément | Proposition |
| --- | --- |
| Durée | 4 semaines : 1 de préparation, 2 d'usage, 1 de bilan |
| Chantier | En cours, avec au moins une zone sans réseau (sous-sol, noyau) |
| Participants | Au moins une personne par rôle, dont deux entreprises |
| Appareils | Au moins deux modèles de téléphone et une tablette |
| Secours | Les outils habituels restent en service pendant tout l'essai |

### Responsabilités

| Rôle dans l'essai | Mission |
| --- | --- |
| Pilote | Tient ce document, décide de poursuivre ou d'arrêter |
| Référent technique | Serveur, sauvegardes, accès, incidents |
| Correspondants | Un par entreprise, recueillent les retours |

## Phase 1 : préparation

- [ ] Le serveur est installé avec un certificat TLS valide
- [ ] Les variables de configuration sont relues, l'inscription libre est désactivée si besoin
- [ ] Une sauvegarde automatique est présente dans `data/backups`
- [ ] Les sauvegardes sont copiées chaque jour sur une autre machine
- [ ] Une restauration complète a été réussie sur une machine d'essai
- [ ] L'application signée avec une clé propre est installée sur tous les appareils
- [ ] Le chantier est créé et les intervenants sont invités avec le bon rôle
- [ ] Les plans en vigueur sont déposés
- [ ] Les participants savent quelles données sont enregistrées, pourquoi et pendant combien de temps
- [ ] Les règles de prise de photos sont rappelées (personnes, riverains)
- [ ] Une séance de prise en main de 30 minutes a eu lieu

## Phase 2 : vérification par scénario

Chaque scénario se joue sur les appareils du chantier. Notez la date, l'appareil et le résultat.

### Rôles et accès

- [ ] **R1.** Une entreprise ne voit pas les contrats, ni dans les plans, ni dans l'historique
- [ ] **R2.** Une entreprise ne peut ni créer de tâche, ni valider la sienne
- [ ] **R3.** Un bureau d'études ne voit pas un compte rendu en brouillon
- [ ] **R4.** Une personne retirée du chantier n'y a plus accès après synchronisation
- [ ] **R5.** Un code d'invitation refuse une autre adresse e-mail et un second usage

### Tâches et planning

- [ ] **T1.** Une tâche confiée apparaît chez la personne, avec une notification
- [ ] **T2.** Elle passe de « À faire » à « À valider », puis est refusée et reprise
- [ ] **T3.** Un blocage exige un motif et prévient l'architecte
- [ ] **T4.** Une intervention déplacée est visible chez les autres

### Documents

- [ ] **D1.** Une nouvelle version devient « En vigueur » et l'ancienne reste consultable
- [ ] **D2.** Un visa avec réserves affiche son motif
- [ ] **D3.** Un plan réel (grand format, fichier lourd) s'ouvre dans un délai acceptable
- [ ] **D4.** Un PDF et un DWG s'ouvrent dans une application de l'appareil

### Observations

- [ ] **O1.** Une observation est repérée au bon endroit sur le plan
- [ ] **O2.** Une action est demandée, réalisée avec photo, validée, puis l'observation est clôturée
- [ ] **O3.** La clôture est refusée tant qu'une action reste ouverte

### Terrain sans réseau

- [ ] **H1.** En mode avion : une page du journal, trois photos, une observation et un changement de statut
- [ ] **H2.** L'application est fermée puis rouverte, toujours sans réseau : rien n'est perdu
- [ ] **H3.** Au retour du réseau, les quatre types de saisie arrivent, une seule fois chacun
- [ ] **H4.** Le réseau est coupé pendant l'envoi des photos : elles repartent ensuite
- [ ] **H5.** Deux personnes changent le même statut hors ligne : le choix est demandé, rien n'est écrasé
- [ ] **H6.** Deux personnes changent des champs différents : les deux changements sont gardés
- [ ] **H7.** Une journée entière en sous-sol, puis synchronisation en une fois

### Usage sur place

- [ ] **U1.** Boutons utilisables avec des gants fins
- [ ] **U2.** Écran lisible en plein soleil et dans la pénombre
- [ ] **U3.** Statuts reconnaissables sans se fier à la couleur
- [ ] **U4.** Utilisable avec un texte agrandi et avec TalkBack ou VoiceOver
- [ ] **U5.** La batterie tient la journée avec un usage normal

### Rapport et exploitation

- [ ] **E1.** Le rapport PDF de la semaine est complet et exact
- [ ] **E2.** Le serveur redémarre sans perte après un arrêt brutal
- [ ] **E3.** Une restauration rend l'état attendu

## Phase 3 : mesures à relever

Aucune valeur n'est avancée ici : la colonne « Relevé » se remplit pendant l'essai. Les seuils sont des propositions à fixer avec l'équipe avant de commencer.

| Mesure | Comment la relever | Seuil proposé | Relevé |
| --- | --- | --- | --- |
| Saisies hors ligne perdues | Comparer une liste papier avec le serveur | 0 | |
| Accès contraires à la matrice | Scénarios R1 à R5 | 0 | |
| Participants actifs chaque semaine | Historique du chantier | 80 % | |
| Temps pour signaler une observation avec photo | Chronomètre, 5 personnes | 1 minute | |
| Conflits mal compris | Entretien | 0 | |
| Incidents bloquants ouverts | Journal des incidents | 0 | |

## Journal des incidents

| N° | Date | Appareil et rôle | Description | Gravité | Suite donnée |
| --- | --- | --- | --- | --- | --- |
| 1 | | | | | |

**Bloquant** : perte de données, accès interdit accordé, travail impossible. **Majeur** : contournement pénible. **Mineur** : gêne ou présentation.

## Décision

L'essai s'arrête immédiatement en cas de perte de données ou d'accès non autorisé.

- [ ] **Généraliser** : aucun incident bloquant, seuils atteints
- [ ] **Prolonger** : seuils partiellement atteints, corrections identifiées
- [ ] **Arrêter** : objectifs non atteints

| Nom | Rôle | Date | Signature |
| --- | --- | --- | --- |
| | | | |

## Déjà vérifié par les tests automatiques

| Sujet | Fichiers |
| --- | --- |
| Matrice des droits et parcours des tâches | `packages/core/test`, `server/test/permissions_test.dart`, `server/test/tasks_test.dart` |
| Comptes, sessions et invitations | `server/test/auth_test.dart` |
| Actions correctives, visas, comptes rendus, rapport | `server/test/field_test.dart` |
| Synchronisation côté serveur, rappels, sauvegarde | `server/test/tasks_test.dart` |
| Migration de la base | `server/test/migration_test.dart` |
| Hors ligne, reprise d'envoi et conflits | `app/test/sync_test.dart` |
| Parcours à l'écran et accessibilité | `app/test/journeys_test.dart` |
| Lisibilité des couleurs de statut | `app/test/palette_test.dart` |

Ces tests ne remplacent pas l'essai : ils ne disent rien du soleil, des gants, du réseau réel ni des habitudes de l'équipe.
