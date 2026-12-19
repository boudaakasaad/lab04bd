# lab04bd
### Introduction et vérification de la base de données

Dans cette première étape du Lab 4, j'ai préparé mon environnement de travail et vérifié la base de données `bibliotheque`. J'ai utilisé la commande `USE bibliotheque` pour sélectionner la base de données, puis `SHOW TABLES` pour vérifier la présence des quatre tables : `AUTEUR`, `OUVRAGE`, `ABONNE` et `EMPRUNT`.

J'ai également vérifié la structure des tables avec la commande `DESCRIBE` afin de confirmer la présence des colonnes et des clés nécessaires aux prochaines opérations CRUD.

### Insertion simple d'un auteur

Dans cette étape, j'ai utilisé la commande `INSERT INTO` pour ajouter un nouvel auteur dans la table `AUTEUR`. J'ai inséré les informations de Victor Hugo en précisant son identifiant, son nom, son prénom et sa date de naissance. Ensuite, j'ai utilisé `SELECT *` pour vérifier l'insertion.

### Gestion des contraintes lors de l'insertion

Lors de l'insertion multiple des ouvrages, j'ai rencontré une erreur liée au champ `isbn`, qui est obligatoire et ne possède pas de valeur par défaut. J'ai corrigé la requête en ajoutant une valeur ISBN pour chaque ouvrage afin de respecter les contraintes de la table.

### Utilisation de AUTO_INCREMENT

J'ai vérifié la structure de la table `AUTEUR` avec la commande `SHOW CREATE TABLE`. J'ai constaté que la colonne `id` utilise la propriété `AUTO_INCREMENT`. Cette propriété permet de générer automatiquement un identifiant lors de l'ajout d'un nouvel auteur, sans préciser son ID dans la requête `INSERT`.

### Gestion des contraintes et des erreurs d'insertion

Dans cette étape, j'ai étudié le rôle des contraintes d'intégrité dans une base de données. J'ai notamment testé une insertion avec un identifiant d'auteur inexistant afin de comprendre le fonctionnement de la clé étrangère `FOREIGN KEY`. Cette contrainte permet d'empêcher l'insertion de données qui ne respectent pas les relations entre les tables.

### Opérations UPDATE Complexes

Dans cette partie, j'ai étudié les opérations de mise à jour avancées avec la commande `UPDATE`. J'ai travaillé sur la modification d'une valeur avec `WHERE`, les calculs sur les dates avec `DATE_ADD()` et les sous-requêtes avec `EXISTS` pour mettre à jour des données à partir d'une autre table. J'ai également appris à vérifier les données avant d'effectuer une mise à jour.

### Vérification de la suppression

J'ai vérifié les résultats avec `SELECT` après la suppression. L'auteur numéro 1, son ouvrage associé et l'emprunt correspondant ont été supprimés avec succès. Les autres auteurs et ouvrages sont toujours présents dans la base de données.
### Suppression Conditionnelle et Sûre

J'ai utilisé `SELECT COUNT(*)` pour vérifier le nombre d'emprunts dont la date de fin dépasse un an. Le résultat était de 0 ligne. J'ai ensuite exécuté la commande `DELETE` avec la même condition pour effectuer une suppression contrôlée.

### Transaction : Emprunt d'un ouvrage

J'ai utilisé une transaction pour enregistrer un emprunt et modifier la disponibilité de l'ouvrage. Les opérations sont regroupées avec `START TRANSACTION` et validées avec `COMMIT`. En cas d'erreur, `ROLLBACK` permet d'annuler les modifications.
## Gestion des Rollbacks et Erreurs

Dans cette partie, j'ai étudié la gestion des transactions et l'annulation des modifications avec `ROLLBACK`. J'ai appris à utiliser `START TRANSACTION` pour commencer une transaction et `ROLLBACK` pour annuler les opérations en cas d'erreur.

J'ai également découvert les points de sauvegarde avec `SAVEPOINT` et la commande `ROLLBACK TO SAVEPOINT`, qui permettent d'annuler une partie d'une transaction sans supprimer toutes les modifications.

Enfin, j'ai étudié l'importance de la gestion des erreurs pour garantir la cohérence et l'intégrité des données dans une base de données MySQL.

## Transactions et Conflits de Concurrence

### 1. Types de conflits
- Locking : attente de libération d'un verrou.
- Deadlock : blocage mutuel entre deux transactions.
- Dirty Read : lecture de données non validées.
- Non-Repeatable Read : changement d'une valeur entre deux lectures.

### 2. Niveaux d'isolation
Étude des différents niveaux d'isolation et vérification du niveau par défaut de MySQL InnoDB (`REPEATABLE READ`).

Modification du niveau d'isolation avec `SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED`.

### 3. Gestion des transactions
Utilisation des commandes :
- `START TRANSACTION`
- `COMMIT`
- `ROLLBACK`

### 4. Conflits de concurrence
Simulation de verrouillage entre deux sessions MySQL. Observation d'un dépassement du temps d'attente des verrous (`Lock Wait Timeout`).

### 5. Bonnes pratiques
- Accéder aux données dans le même ordre.
- Garder les transactions courtes.
- Limiter les verrouillages inutiles.

### Conclusion
Compréhension des transactions, des niveaux d'isolation et des conflits pouvant apparaître dans un environnement multi-utilisateurs.


## Performance des Écritures

### 1. Insertions Massives
Réalisation d'une insertion multiple dans la table `ouvrage` avec une seule requête INSERT permettant d'ajouter trois livres simultanément.

### 2. Index et Écritures
Utilisation de la commande `SHOW INDEX FROM ouvrage` pour examiner les index existants : PRIMARY, isbn, fk_ouvrage_auteur et idx_ouvrage_disponible.

Compréhension de l'impact des index sur les performances des opérations INSERT, UPDATE et DELETE.

### 3. Mise à jour en lot
Exécution d'une mise à jour sur plusieurs lignes avec la commande UPDATE et la condition BETWEEN.

Vérification des modifications avec SELECT et analyse du résultat :
- Rows matched : 6
- Changed : 4
- Warnings : 0

### 4. Bonnes pratiques
- Privilégier les insertions multiples.
- Éviter les index inutiles.
- Fractionner les mises à jour volumineuses.
- Surveiller les temps d'exécution et les verrouillages.

### Conclusion
Compréhension des techniques d'optimisation des écritures et de leur importance pour améliorer les performances des bases de données MySQL.

### Exercice pratique – Gestion complète d'un emprunt

Création et exécution de la procédure stockée `emprunter_livre` pour gérer automatiquement un emprunt. La procédure vérifie l'existence de l'abonné et la disponibilité de l'ouvrage, puis contrôle le nombre d'emprunts en cours. Après validation, elle insère l'emprunt dans la table `emprunt`. Le trigger `trg_emprunt_insert` met automatiquement à jour la disponibilité de l'ouvrage.

**Résultat :** l'emprunt du livre « Notre-Dame de Paris » a été enregistré avec succès, et sa disponibilité est passée à `0`.


### Exercice pratique – Retour d'un livre

Ajout d'une colonne `statut` dans la table `emprunt` pour conserver l'historique des emprunts. Création d'une procédure stockée `retourner_livre` permettant de vérifier l'existence d'un emprunt actif et de modifier son statut en `RETOURNE`.

Un trigger `AFTER UPDATE` met automatiquement à jour la disponibilité de l'ouvrage dans la table `ouvrage`.

**Résultat :** le retour du livre « Notre-Dame de Paris » a été effectué avec succès. Son statut est devenu `RETOURNE` et sa disponibilité est passée à `1`.


### Gestion des contraintes et dépendances

Utilisation des vues `information_schema.KEY_COLUMN_USAGE` et `information_schema.REFERENTIAL_CONSTRAINTS` pour examiner les clés étrangères de la base de données `bibliotheque`.

Identification des relations entre les tables `auteur`, `ouvrage`, `abonne` et `emprunt`, ainsi que des règles `ON DELETE` et `ON UPDATE`.

**Résultat :** les trois clés étrangères utilisent actuellement `RESTRICT` pour la suppression et `CASCADE` pour la mise à jour. Cette configuration protège les données liées contre les suppressions accidentelles.
<img width="772" height="325" alt="15" src="https://github.com/user-attachments/assets/d4def559-2911-4574-8c78-b79a15ec28e1" />
<img width="464" height="304" alt="14" src="https://github.com/user-attachments/assets/7ba73e13-0f8a-48c5-a768-5b9eeee8d1f9" />
<img width="332" height="443" alt="13" src="https://github.com/user-attachments/assets/5f4809a6-119c-490d-af32-4883f9beba92" />
<img width="236" height="407" alt="12" src="https://github.com/user-attachments/assets/c0a84290-0c55-4374-aa10-a9f729c86d04" />
<img width="464" height="482" alt="11" src="https://github.com/user-attachments/assets/4d0dba13-d234-489a-b28e-1e42cb3718c0" />
<img width="593" height="455" alt="10" src="https://github.com/user-attachments/assets/638b1c36-c7d3-4031-a344-04de097d4bc0" />
<img width="959" height="376" alt="9" src="https://github.com/user-attachments/assets/379407c6-4c93-4589-bee0-9c2f0d938eef" />
<img width="417" height="423" alt="8" src="https://github.com/user-attachments/assets/bef061f8-1fcc-4e47-83f9-788e62e2fc16" />
<img width="386" height="386" alt="7" src="https://github.com/user-attachments/assets/606b1545-9c52-4f31-bbf4-3f59ce1c271c" />
<img width="417" height="195" alt="6" src="https://github.com/user-attachments/assets/a2d75056-2147-469b-909c-65b0c1834106" />
<img width="335" height="239" alt="5" src="https://github.com/user-attachments/assets/4408ec5b-a5d2-4f96-b630-ca7c9b8f63c2" />
<img width="946" height="366" alt="4" src="https://github.com/user-attachments/assets/5be20f0b-e8ef-47fa-b85e-2e1767cabe09" />
<img width="595" height="260" alt="3" src="https://github.com/user-attachments/assets/bebc4cf3-71ba-42db-852e-e9ed77d1eca8" />
<img width="483" height="290" alt="2" src="https://github.com/user-attachments/assets/8a2ac7fb-4670-4f9a-8467-883b4082cfe8" />
<img width="462" height="203" alt="1" src="https://github.com/user-attachments/assets/5cb05a1d-7efb-4df5-ab38-8d443fa3a9ea" />
<img width="446" height="300" alt="0" src="https://github.com/user-attachments/assets/e2af8be9-1df0-4edc-9cd9-a183b85bc191" />


