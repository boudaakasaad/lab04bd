
-- =====================================================
-- LAB 4 : OPERATIONS CRUD AVANCEES
-- Base de donnees : bibliotheque
-- =====================================================

USE bibliotheque;


-- =====================================================
-- 1. VERIFICATION DES CONTRAINTES DE CLES ETRANGERES
-- =====================================================

SELECT
    kcu.TABLE_NAME,
    kcu.CONSTRAINT_NAME,
    kcu.COLUMN_NAME,
    kcu.REFERENCED_TABLE_NAME,
    rc.DELETE_RULE,
    rc.UPDATE_RULE
FROM information_schema.KEY_COLUMN_USAGE kcu
JOIN information_schema.REFERENTIAL_CONSTRAINTS rc
    ON kcu.CONSTRAINT_SCHEMA = rc.CONSTRAINT_SCHEMA
    AND kcu.CONSTRAINT_NAME = rc.CONSTRAINT_NAME
WHERE kcu.CONSTRAINT_SCHEMA = DATABASE()
AND kcu.REFERENCED_TABLE_NAME IS NOT NULL;


-- =====================================================
-- 2. AJOUT DU STATUT DANS LA TABLE EMPRUNT
-- A executer uniquement si la colonne n'existe pas
-- =====================================================

ALTER TABLE emprunt
ADD COLUMN statut ENUM('EN_COURS', 'RETOURNE')
DEFAULT 'EN_COURS';


-- =====================================================
-- 3. TRIGGER : MISE A JOUR DE LA DISPONIBILITE
-- L'ouvrage devient disponible apres son retour
-- =====================================================

DROP TRIGGER IF EXISTS trg_emprunt_update;

DELIMITER //

CREATE TRIGGER trg_emprunt_update
AFTER UPDATE ON emprunt
FOR EACH ROW
BEGIN
    IF OLD.statut = 'EN_COURS'
       AND NEW.statut = 'RETOURNE' THEN

        UPDATE ouvrage
        SET disponible = TRUE
        WHERE id = NEW.ouvrage_id;

    END IF;
END //

DELIMITER ;


-- =====================================================
-- 4. PROCEDURE : RETOURNER UN LIVRE
-- =====================================================

DROP PROCEDURE IF EXISTS retourner_livre;

DELIMITER //

CREATE PROCEDURE retourner_livre(
    IN p_ouvrage_id INT,
    IN p_abonne_id INT
)
BEGIN
    DECLARE v_statut VARCHAR(20);
    DECLARE v_date_fin DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_statut = NULL;

    SELECT statut, date_fin
    INTO v_statut, v_date_fin
    FROM emprunt
    WHERE ouvrage_id = p_ouvrage_id
      AND abonne_id = p_abonne_id
      AND statut = 'EN_COURS'
    ORDER BY date_debut DESC
    LIMIT 1
    FOR UPDATE;

    IF v_statut IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Aucun emprunt actif trouve';
    END IF;

    UPDATE emprunt
    SET statut = 'RETOURNE'
    WHERE ouvrage_id = p_ouvrage_id
      AND abonne_id = p_abonne_id
      AND statut = 'EN_COURS';

    COMMIT;
END //

DELIMITER ;


-- =====================================================
-- 5. EXECUTION DE LA PROCEDURE DE RETOUR
-- =====================================================

CALL retourner_livre(3, 1);


-- =====================================================
-- 6. VERIFICATION DU RETOUR
-- =====================================================

SELECT *
FROM emprunt
WHERE ouvrage_id = 3;

SELECT id, titre, disponible
FROM ouvrage
WHERE id = 3;


-- =====================================================
-- FIN DU LAB 4 - PARTIES CI-DESSUS
-- =====================================================
