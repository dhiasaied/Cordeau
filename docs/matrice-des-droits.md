# Matrice des droits

Les droits s'attachent au **rôle tenu sur un chantier**, pas au compte : une même personne peut être architecte sur un chantier et entreprise sur un autre.

Le serveur vérifie chaque demande avec cette table. L'application lit la même table, dans `packages/core/lib/src/permissions.dart`, uniquement pour masquer ce qui serait refusé.

| Droit | Maître d'ouvrage | Architecte | Bureau d'études | Entreprise |
| --- | :---: | :---: | :---: | :---: |
| Modifier la fiche du chantier | **oui** | **oui** | non | non |
| Inviter des intervenants | **oui** | **oui** | non | non |
| Changer un rôle, retirer un intervenant | **oui** | non | non | non |
| Créer une tâche | **oui** | **oui** | **oui** | non |
| Modifier ou supprimer une tâche | **oui** | **oui** | les siennes | non |
| Mettre à jour le statut et l'avancement | les siennes | **oui** | les siennes | les siennes |
| Valider ou refuser l'achèvement | **oui** | **oui** | les siennes | non |
| Gérer les interventions du planning | **oui** | **oui** | les siennes | les siennes |
| Déposer un document | **oui** | **oui** | **oui** | **oui** |
| Publier une nouvelle version, archiver | **oui** | **oui** | les siennes | les siennes |
| Donner un visa sur une version | non | **oui** | **oui** | non |
| Consulter les contrats | **oui** | **oui** | non | non |
| Créer une observation | **oui** | **oui** | **oui** | **oui** |
| Modifier ou traiter une observation | les siennes | **oui** | les siennes | les siennes |
| Clôturer une observation | **oui** | **oui** | les siennes | non |
| Demander une action corrective | **oui** | **oui** | **oui** | non |
| Déclarer une action réalisée | les siennes | **oui** | les siennes | les siennes |
| Valider une action corrective | **oui** | **oui** | les siennes | non |
| Écrire dans le journal de chantier | non | **oui** | **oui** | **oui** |
| Corriger une page du journal | non | les siennes | les siennes | les siennes |
| Ajouter une photo | **oui** | **oui** | **oui** | **oui** |
| Modifier ou supprimer une photo | les siennes | **oui** | les siennes | les siennes |
| Organiser les visites | **oui** | **oui** | les siennes | non |
| Rédiger les comptes rendus | **oui** | **oui** | non | non |
| Participer aux discussions | **oui** | **oui** | **oui** | **oui** |
| Générer un rapport PDF | **oui** | **oui** | **oui** | non |
| Consulter l'historique | **oui** | **oui** | **oui** | **oui** |

« Les siennes » désigne :

| Droit | Ce qui compte comme « sien » |
| --- | --- |
| Statut et avancement d'une tâche, action réalisée | Ce qui est **confié** à la personne |
| Interventions, observations | Ce qu'elle a **créé** ou ce qui lui est **confié** |
| Tout le reste | Ce qu'elle a **créé** |

## Règles complémentaires

**Invitations.** Un maître d'ouvrage peut inviter tous les rôles. Un architecte invite des bureaux d'études et des entreprises. Seuls un maître d'ouvrage ou un architecte ouvrent un chantier. Un chantier garde toujours au moins un maître d'ouvrage dès qu'il en a un.

**Contrats.** Un document de catégorie « Contrat » reste entre le maître d'ouvrage et l'architecte, avec tout ce qui s'y rattache : versions, messages, observations repérées dessus, actions et photos. Les autres rôles ne les reçoivent ni dans l'application, ni dans les fichiers, ni dans l'historique.

**Comptes rendus.** Un brouillon n'est visible que des personnes qui peuvent rédiger les comptes rendus. Une fois diffusé, il est visible de tous et ne se modifie plus.

**Suppressions.** Les observations, les actions correctives, les pages du journal, les versions et les comptes rendus ne se suppriment pas : ils forment la mémoire du chantier. Un message ne se supprime que par son auteur.

## Parcours d'une tâche

```mermaid
stateDiagram-v2
    [*] --> aFaire
    aFaire: À faire
    enCours: En cours
    bloquee: Bloquée
    aValider: À valider
    terminee: Terminée
    aFaire --> enCours: personne en charge
    aFaire --> bloquee: personne en charge
    enCours --> bloquee: personne en charge
    bloquee --> enCours: personne en charge
    enCours --> aFaire: personne en charge
    bloquee --> aFaire: personne en charge
    enCours --> aValider: personne en charge
    aValider --> terminee: valideur
    aValider --> enCours: valideur (refus)
    terminee --> enCours: valideur (réouverture)
```

La « personne en charge » détient le droit de mettre à jour le statut ; le « valideur » détient le droit de valider l'achèvement. Une tâche bloquée porte toujours un motif.

## Parcours d'une observation

1. L'observation est **ouverte**.
2. Une action corrective est demandée : l'observation passe **en traitement**.
3. La personne en charge déclare l'action **réalisée**. Quand toutes les actions le sont, l'observation passe **à vérifier**.
4. Une personne habilitée **valide** ou **refuse** chaque action. Un refus ramène l'observation en traitement.
5. L'observation se **clôture** lorsque toutes ses actions sont validées. Le serveur refuse une clôture plus précoce.
