DROP TABLE SAE_Colouer;
DROP TABLE SAE_Document;
DROP TABLE SAE_Provision;
DROP TABLE SAE_Colocation;
DROP TABLE SAE_Location;
DROP TABLE SAE_ChargeLocation;
DROP TABLE SAE_Bail;
DROP TABLE SAE_Assurance;
DROP TABLE SAE_CompteurEauBatiment;
DROP TABLE SAE_FactureTravaux;
DROP TABLE SAE_Garage;
DROP TABLE SAE_Logement;
DROP TABLE SAE_Bien;
DROP TABLE SAE_ProtectionJuridique;
DROP TABLE SAE_ChargeElecBatiment;
DROP TABLE SAE_ChargeBatiment;
DROP TABLE SAE_Devis;
DROP TABLE SAE_Batiment;
DROP TABLE SAE_Locataire;

/*
Contraintes de clés primaires et secondaires nommés sous la forme : TableAcutelle_TableRéférencée
*/
CREATE TABLE SAE_Locataire(
   IDLocataire VARCHAR2(50),
   Nom VARCHAR2(50),
   Prenom VARCHAR2(50),
   Adresse VARCHAR2(255),
   CP VARCHAR2(5),
   Ville VARCHAR2(50),
   Telephone VARCHAR2(13),
   DateDeNaissance DATE,
   Lieu_de_naissance VARCHAR2(50),
   Mail VARCHAR2(255),
   Civilite CHAR(1),
   CONSTRAINT pk_SAE_Locataire PRIMARY KEY(IDLocataire)
);

CREATE TABLE SAE_Batiment(
   IDBatiment VARCHAR2(50),
   Adresse VARCHAR2(255),
   CP VARCHAR2(5),
   Ville VARCHAR2(50),
   DateConstruction DATE,
   BatActifON CHAR(1),
   CONSTRAINT pk_SAE_Batiment PRIMARY KEY(IDBatiment),
   CONSTRAINT chk_BatActifON CHECK (BatActifON IN ('O', 'N'))
);

CREATE TABLE SAE_Devis(
   NumDevis VARCHAR2(50),
   Entreprise VARCHAR2(50) NOT NULL,
   Montant DECIMAL(9,2),
   DateDevis DATE,
   DescriptionTravaux VARCHAR2(511),
   CONSTRAINT pk_SAE_Devis PRIMARY KEY(NumDevis)
);

CREATE TABLE SAE_ChargeBatiment(
   IDChargeBatiment VARCHAR2(50),
   AnneeCharge VARCHAR2(50),
   FrequenceChargeElec INT,
   electricite DECIMAL(9,2),
   TotalDesCotisations_TF NUMBER,
   OrdureMenagere DECIMAL(9,2),
   aDeclarer DECIMAL(9,2),
   Pourcentage DECIMAL(9,2),
   entretien DECIMAL(9,2),
   FrequenceChargeEau INT,
   eauConsommation NUMBER,
   eauTotalFacture DECIMAL(9,2),
   eauCompteur DECIMAL(9,2),
   eauPrixMoyenConso DECIMAL(9,2),
   CBActifON CHAR(1), -- Actif
   IDBatiment VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_ChargeBatiment PRIMARY KEY(IDChargeBatiment),
   CONSTRAINT fk_ChargeBatiment_Batiment FOREIGN KEY(IDBatiment) REFERENCES SAE_Batiment(IDBatiment),
   CONSTRAINT chk_CB_FreqChargeElec CHECK (FrequenceChargeElec BETWEEN 1 AND 12),
   CONSTRAINT chk_CB_TotalCotisations CHECK (TotalDesCotisations_TF >= 0),
   CONSTRAINT chk_CB_CoherenceTaxes CHECK (TotalDesCotisations_TF > OrdureMenagere),
   CONSTRAINT chk_CB_ActifON CHECK (CBActifON IN ('O', 'N'))
);

CREATE TABLE SAE_ChargeElecBatiment(
   IDChargeElec VARCHAR2(50) NOT NULL,
   MoisCharge VARCHAR2(9),
   ValeurCharge DECIMAL(9,2),
   ElecBatActifON CHAR(1), -- Actif
   IDChargeBatiment VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_ChargeElecBatiment PRIMARY KEY(IDChargeElec),
   CONSTRAINT fk_ChargeElecBat_ChargeBat FOREIGN KEY(IDChargeBatiment) REFERENCES SAE_ChargeBatiment(IDChargeBatiment),
   CONSTRAINT chk_MoisChargeElec CHECK (MoisCharge IN 
   ('Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre')), -- lower ou upper (int  ap)
   CONSTRAINT chk_ElecBat_ActifON CHECK (ElecBatActifON IN ('O','N'))
);

CREATE TABLE SAE_ProtectionJuridique(
   IDProtectionJuridique VARCHAR2(50) NOT NULL,
   ValeurPJ DECIMAL(9,2),
   nbLogements NUMBER,
   DatePJ DATE,
   augmentationPJ DECIMAL(9,2),
   PJActifON CHAR(1), -- Actif
   IDPJPrec VARCHAR2(50),
   CONSTRAINT pk_SAE_PJ PRIMARY KEY(IDProtectionJuridique),
   CONSTRAINT fk_PJPrec_PJ FOREIGN KEY(IDPJPrec) REFERENCES SAE_ProtectionJuridique(IDProtectionJuridique),
   CONSTRAINT chk_PJ_ActifON CHECK (PJActifON IN ('O', 'N'))
);

CREATE TABLE SAE_Bien(
   IDBien VARCHAR2(50),
   NumeroFiscal VARCHAR2(32),
   Surface DECIMAL(10,2),
   ComplementAdresse VARCHAR2(255),
   StatutDuBien VARCHAR2(12),
   IDBatiment VARCHAR2(50) NOT NULL,
   IDBienAssocier VARCHAR2(50),
   CONSTRAINT pk_SAE_Bien PRIMARY KEY(IDBien),
   CONSTRAINT fk_Bien_Batiment FOREIGN KEY(IDBatiment) REFERENCES SAE_Batiment(IDBatiment),
   CONSTRAINT fk_BienAsso_Bien FOREIGN KEY(IDBienAssocier) REFERENCES SAE_Bien(IDBien),
   CONSTRAINT chk_Bien_Surface CHECK (Surface > 0),
   CONSTRAINT chk_Bien_Statut CHECK (StatutDuBien IN ('Disponible', 'Loué', 'EnRenovation', 'Indisponible'))
);

CREATE TABLE SAE_Logement(
   IDBien VARCHAR2(50),
   NbDePiece NUMBER,
   Equipements VARCHAR2(255),
   CONSTRAINT pk_SAE_Logement PRIMARY KEY(IDBien),
   CONSTRAINT fk_Logement_Bien FOREIGN KEY(IDBien) REFERENCES SAE_Bien(IDBien)
);


CREATE TABLE SAE_Garage(
   IDBien VARCHAR2(50),
   Acces VARCHAR2(255),
   CONSTRAINT pk_SAE_Garage PRIMARY KEY(IDBien),
   CONSTRAINT fk_Garage_Bien FOREIGN KEY(IDBien) REFERENCES SAE_Bien(IDBien)
);

CREATE TABLE SAE_FactureTravaux(
   NumFacture VARCHAR2(50),
   MontantTTC DECIMAL(9,2),
   Entreprise VARCHAR2(50),
   NatureTravaux VARCHAR2(255),
   Reduction DECIMAL(6,5),
   MontantNonDeductible DECIMAL(9,2),
   montantADeclarer DECIMAL(9,2),
   DatePayement DATE,
   NumDevis VARCHAR2(50) NOT NULL,
   TravauxActifON CHAR(1), -- Actif
   IDBien VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_FactureTravaux PRIMARY KEY(NumFacture),
   CONSTRAINT fk_FacTravaux_Devis FOREIGN KEY(NumDevis) REFERENCES SAE_Devis(NumDevis),
   CONSTRAINT fk_FacTravaux_Bien FOREIGN KEY(IDBien) REFERENCES SAE_Bien(IDBien),
   CONSTRAINT chk_FactureTravaux_MontantTTC CHECK (MontantTTC >= MontantNonDeductible),
   CONSTRAINT chk_FT_Reduction CHECK (Reduction >= 0 AND Reduction <= 1),
   CONSTRAINT chk_Travaux_ActifON CHECK (TravauxActifON IN ('O', 'N'))
);



CREATE TABLE SAE_CompteurEauBatiment(
   NumCompteur VARCHAR2(50),
   IndiceCompteur NUMBER NOT NULL,
   MontantFacture DECIMAL(9,2),
   PartieFixe DECIMAL(9,2),
   partieVariable DECIMAL(9,2),
   DateChargeEau DATE,
   numCompteurPrec VARCHAR2(50),
   CEBBatActifON CHAR(1), -- Actif Oui/Non
   IDChargeBatiment VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_CompteurEauBat PRIMARY KEY(NumCompteur),
   CONSTRAINT fk_ComteurEauBatPrec_CEBSuiv FOREIGN KEY(numCompteurPrec) REFERENCES SAE_CompteurEauBatiment(NumCompteur),
   FOREIGN KEY(IDChargeBatiment) REFERENCES SAE_ChargeBatiment(IDChargeBatiment),
   CONSTRAINT chk_CEBat_ActifON CHECK (CEBBatActifON IN ('O', 'N'))
);

CREATE TABLE SAE_Assurance(
   numContrat VARCHAR2(50),
   Prime DECIMAL(9,2),
   quotiteJurisprudence DECIMAL(8,5),
   montantQuotite DECIMAL(9,2),
   total DECIMAL(9,2),
   augmentationTotal DECIMAL(8,5),
   DateAssurance DATE,
   IDProtectionJuridique VARCHAR2(50) NOT NULL,
   IDBatiment VARCHAR2(50) NOT NULL,
   numContratPrec VARCHAR2(50),
   AssuranceActifON CHAR(1), -- Actif
   CONSTRAINT pk_SAE_Assurance PRIMARY KEY(numContrat),
   CONSTRAINT fk_Assurance_PJ FOREIGN KEY(IDProtectionJuridique) REFERENCES SAE_ProtectionJuridique(IDProtectionJuridique),
   CONSTRAINT fk_Assurance_Batiment FOREIGN KEY(IDBatiment) REFERENCES SAE_Batiment(IDBatiment),
   CONSTRAINT fk_AssurancePrec_Assurance FOREIGN KEY(numContratPrec) REFERENCES SAE_Assurance(numContrat),
   CONSTRAINT chk_Assurance_ActifON CHECK (AssuranceActifON IN ('O', 'N'))
);

CREATE TABLE SAE_Bail(
   IDContrat VARCHAR2(50),
   LoyerTTC DECIMAL(9,2) NOT NULL,
   CautionTTC DECIMAL(9,2),
   IndiceInitial NUMBER NOT NULL,
   DateSignatureBail DATE,
   ValeurProvisionInitiale DECIMAL(9,2),
   BailActifON CHAR(1), -- Actif
   IDBien VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_Bail PRIMARY KEY(IDContrat),
   CONSTRAINT fk_Bail_Bien FOREIGN KEY(IDBien) REFERENCES SAE_Bien(IDBien),
   CONSTRAINT chk_Bail_ActifON CHECK (BailActifON IN ('O','N'))
);

CREATE TABLE SAE_ChargeLocation(
   IDChargeLocation VARCHAR2(50),
   dateCharge DATE,
   NbMoisOccupation NUMBER, 
   NouvelIndice NUMBER,
   AncienIndice NUMBER,
   consommation DECIMAL(9,2),
   prixConso DECIMAL(9,2),
   locationEau DECIMAL(9,2),
   totalChargeEau DECIMAL(9,2),
   ordureMenagere DECIMAL(9,2),
   electricite DECIMAL(9,2),
   entretien DECIMAL(9,2),
   totalCharge DECIMAL(9,2),
   resteACharge DECIMAL(9,2),
   nouvelleProvision DECIMAL(9,2),
   CLActifON CHAR(1), -- Actif
   IDChargeBatiment VARCHAR2(50) NOT NULL,
   IDContrat VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_ChargeLocation PRIMARY KEY(IDChargeLocation),
   CONSTRAINT fk_ChargeLoc_ChargeBat FOREIGN KEY(IDChargeBatiment) REFERENCES SAE_ChargeBatiment(IDChargeBatiment),
   CONSTRAINT fk_ChargeLoc_Bail FOREIGN KEY(IDContrat) REFERENCES SAE_Bail(IDContrat),
   CONSTRAINT chk_CL_ActifON CHECK (CLActifON IN ('O', 'N'))
);

CREATE TABLE SAE_Location(
   IDContrat VARCHAR2(50),
   DateFinBail DATE,
   DernierLoyerPayer DATE,
   PaiementsAEffectuer DECIMAL(9,2),
   paiementsAJour CHAR(1),
   IDLocataire VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_Location PRIMARY KEY(IDContrat),
   CONSTRAINT fk_Location_Locataire FOREIGN KEY(IDLocataire) REFERENCES SAE_Locataire(IDLocataire),
   CONSTRAINT fk_Location_Bail FOREIGN KEY(IDContrat) REFERENCES SAE_Bail(IDContrat),
   CONSTRAINT chk_Loc_paieAJour CHECK (paiementsAJour IN ('O','N'))
);

CREATE TABLE SAE_Provision(
   IDProvision VARCHAR2(50),
   ValeurProvision DECIMAL(9,2),
   DebutProvision DATE,
   FinProvision DATE,
   ProvisionActifON CHAR(1), -- Actif
   IDContrat VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_Provision PRIMARY KEY(IDProvision),
   CONSTRAINT fk_Provision_Bail FOREIGN KEY(IDContrat) REFERENCES SAE_Bail(IDContrat),
   CONSTRAINT chk_Provision_Montant CHECK (DebutProvision < FinProvision),
   CONSTRAINT chk_Provision_ActifON CHECK (ProvisionActifON IN ('O', 'N'))
);

CREATE TABLE SAE_Document(
   IDDocument VARCHAR2(50),
   NomDocument VARCHAR2(255),
   TypeDocument VARCHAR2(50),
   FileData BLOB,
   DateAjout DATE,
   ArchiverON CHAR(1), -- Actif
   IDContrat VARCHAR2(50) NOT NULL,
   CONSTRAINT pk_SAE_Document PRIMARY KEY(IDDocument),
   CONSTRAINT fk_Doc_Bail FOREIGN KEY(IDContrat) REFERENCES SAE_Bail(IDContrat),
   CONSTRAINT chk_Doc_ArchiverON CHECK (ArchiverON IN ('O', 'N'))
);

CREATE TABLE SAE_Colocation(
   IDContrat VARCHAR2(50),
   NbMaxColocataire NUMBER,
   nbActuelColocataire NUMBER,
   CONSTRAINT pk_SAE_Colocation PRIMARY KEY(IDContrat),
   CONSTRAINT fk_Colocation_Bail FOREIGN KEY(IDContrat) REFERENCES SAE_Bail(IDContrat)
);

CREATE TABLE SAE_Colouer(
   IDLocataire VARCHAR2(50),
   IDContrat VARCHAR2(50),
   DateDebutOccupation DATE,
   DateFinOccupation DATE,
   QuotiteLoyer DECIMAL(6,5),
   QuotiteProvisions DECIMAL(6,5),
   DernierLoyerPayer DATE,
   PaiementsAEffectuer DECIMAL(9,2),
   paiementsAJour CHAR(1),
   CONSTRAINT pk_SAE_Colouer PRIMARY KEY(IDLocataire, IDContrat),
   CONSTRAINT fk_Colouer_Locataire FOREIGN KEY(IDLocataire) REFERENCES SAE_Locataire(IDLocataire),
   CONSTRAINT fk_Colouer_Contrat FOREIGN KEY(IDContrat) REFERENCES SAE_Colocation(IDContrat),
   CONSTRAINT chk_Coloc_paieAJour CHECK (paiementsAJour IN ('O','N'))
);

-- TRIGGER CONTRAINTES
CREATE OR REPLACE TRIGGER trg_chk_CB_AnneeCharge
BEFORE INSERT OR UPDATE ON SAE_ChargeBatiment
FOR EACH ROW
DECLARE
    v_DateConstruction NUMBER(4);
BEGIN
    SELECT EXTRACT(YEAR FROM DateConstruction)
    INTO v_DateConstruction
    FROM SAE_Batiment
    WHERE SAE_Batiment.IDBatiment = :NEW.IDBatiment;

    IF TO_NUMBER(:NEW.AnneeCharge) < v_DateConstruction THEN
        RAISE_APPLICATION_ERROR(-20001, 'AnneeCharge doit etre >= a l''annee de construction.');
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_CalculateFTEntreprise
BEFORE INSERT OR UPDATE ON SAE_FactureTravaux
FOR EACH ROW
DECLARE
    v_Entreprise VARCHAR(50);
BEGIN
    SELECT Entreprise
    INTO v_Entreprise
    FROM SAE_Devis
    WHERE SAE_Devis.NumDevis = :NEW.NumDevis;

    IF v_Entreprise IS NOT NULL THEN 
        :NEW.Entreprise := v_Entreprise;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_chk_FT_DatePayement
BEFORE INSERT OR UPDATE ON SAE_FactureTravaux
FOR EACH ROW
DECLARE 
    v_DateDevis DATE;
BEGIN
    SELECT DateDevis
    INTO v_DateDevis
    FROM SAE_Devis
    WHERE SAE_Devis.NumDevis = :NEW.NumDevis;

    IF :NEW.DatePayement < v_DateDevis THEN
        RAISE_APPLICATION_ERROR(-20003, 'DatePayement doit etre >= a DateDevis.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_chk_Bail_DateSignature
BEFORE INSERT OR UPDATE ON SAE_Bail
FOR EACH ROW
DECLARE
    v_DateConstruction DATE;
BEGIN
    SELECT DateConstruction
    INTO v_DateConstruction
    FROM SAE_Batiment
    JOIN SAE_Bien ON SAE_Batiment.IDBatiment = SAE_Bien.IDBatiment
    WHERE SAE_Bien.IDBien = :NEW.IDBien;

    IF :NEW.DateSignatureBail < v_DateConstruction THEN
        RAISE_APPLICATION_ERROR(-20004, 'DateSignatureBail doit etre >= a DateConstruction.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_chk_CL_DateCharge
BEFORE INSERT OR UPDATE ON SAE_ChargeLocation
FOR EACH ROW
DECLARE
    v_DateSignatureBail DATE;
BEGIN
    SELECT DateSignatureBail
    INTO v_DateSignatureBail
    FROM SAE_Bail
    WHERE SAE_Bail.IDContrat = :NEW.IDContrat;

    IF :NEW.dateCharge < v_DateSignatureBail THEN
        RAISE_APPLICATION_ERROR(-20005, 'DateCharge doit etre >= a DateSignatureBail.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_chk_Location_DateDebut
BEFORE INSERT OR UPDATE ON SAE_Location
FOR EACH ROW
DECLARE
    v_DateSignatureBail DATE;
BEGIN
    SELECT DateSignatureBail
    INTO v_DateSignatureBail
    FROM SAE_Bail
    WHERE SAE_Bail.IDContrat = :NEW.IDContrat;

    IF :NEW.DateFinBail < v_DateSignatureBail THEN
        RAISE_APPLICATION_ERROR(-20006, 'DateFin doit etre > a DateSignatureBail.');
    END IF;
END;
/


-- TRIGGERS
-- Facture Travaux
CREATE OR REPLACE TRIGGER trg_CalculateMontantADeclarer
BEFORE INSERT OR UPDATE ON SAE_FactureTravaux
FOR EACH ROW
BEGIN
    IF :NEW.Reduction IS NULL THEN
        :NEW.Reduction := 0;
    END IF;

    :NEW.montantADeclarer := (:NEW.MontantTTC - :NEW.MontantNonDeductible) / (1 + :NEW.Reduction);
END;
/


-- SAE_Assurance
CREATE OR REPLACE FUNCTION calculateMontantQuotite(
    v_Prime SAE_Assurance.Prime%TYPE,
    v_quotiteJurisprudence SAE_Assurance.quotiteJurisprudence%TYPE  
) RETURN SAE_Assurance.montantQuotite%TYPE IS
BEGIN
    -- Retourner le produit de Prime et QuotiteJurisprudence
    IF v_Prime IS NULL OR v_quotiteJurisprudence IS NULL THEN
        RETURN NULL;
    END IF;
    RETURN v_Prime * v_quotiteJurisprudence;
END;
/

CREATE OR REPLACE TRIGGER trg_CalculateMontantQuotite
BEFORE INSERT OR UPDATE ON SAE_Assurance
FOR EACH ROW
BEGIN
    IF INSERTING OR (:NEW.Prime <> :OLD.Prime OR :NEW.QuotiteJurisprudence <> :OLD.QuotiteJurisprudence) THEN
        :NEW.montantQuotite := calculateMontantQuotite(:NEW.Prime, :NEW.QuotiteJurisprudence);
    END IF;
END;
/

CREATE OR REPLACE FUNCTION calculateAugmentationTotal(
    v_nvTotal SAE_Assurance.total%TYPE,
    v_numContratPrec SAE_Assurance.numContratPrec%TYPE
) RETURN DECIMAL IS
    v_AugTotal SAE_Assurance.augmentationTotal%TYPE;
BEGIN
    -- Vérifiez si les valeurs sont NULL ou 0
    IF v_nvTotal IS NULL OR v_nvTotal = 0 THEN
        RETURN NULL;
    END IF;

    SELECT APrec.total / v_nvTotal
    INTO v_AugTotal
    FROM SAE_Assurance APrec
    WHERE APrec.numContrat = v_numContratPrec;

    IF v_AugTotal IS NULL THEN
        RETURN NULL;
    END IF;

    RETURN 1 - v_AugTotal;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/


CREATE OR REPLACE TRIGGER trg_CalculateAugmentationTotal
BEFORE INSERT OR UPDATE ON SAE_Assurance
FOR EACH ROW
BEGIN
    -- montant quotite
    :NEW.montantQuotite := calculateMontantQuotite(:NEW.Prime, :NEW.quotiteJurisprudence);

    -- total
    IF :NEW.Prime IS NOT NULL AND :NEW.montantQuotite IS NOT NULL THEN
        :NEW.total := :NEW.Prime + :NEW.montantQuotite;
    ELSE
        :NEW.total := NULL;
    END IF;

    -- augmentation total
    IF :NEW.numContratPrec IS NOT NULL AND :NEW.total IS NOT NULL THEN
        :NEW.augmentationTotal := calculateAugmentationTotal(:NEW.total, :NEW.numContratPrec);
    ELSE
        :NEW.augmentationTotal := NULL;
    END IF;
END;
/


CREATE OR REPLACE PROCEDURE Update_Electricite_Batiment IS
BEGIN
    UPDATE SAE_ChargeBatiment CB
    SET CB.electricite = (
        SELECT SUM(CEB.ValeurCharge)
        FROM SAE_ChargeElecBatiment CEB
        WHERE CEB.IDChargeBatiment = CB.IDChargeBatiment
    );
END;
/


CREATE OR REPLACE TRIGGER trg_CalculateElectriciteBat
AFTER INSERT OR UPDATE ON SAE_ChargeElecBatiment
DECLARE
BEGIN
    Update_Electricite_Batiment;
END;
/



CREATE OR REPLACE TRIGGER trg_CalculateADeclarerBat
BEFORE INSERT OR UPDATE ON SAE_ChargeBatiment
FOR EACH ROW
BEGIN
    IF :NEW.TotalDesCotisations_TF IS NOT NULL AND :NEW.OrdureMenagere IS NOT NULL THEN
        :NEW.aDeclarer := :NEW.TotalDesCotisations_TF - :NEW.OrdureMenagere;
    ELSE
        :NEW.aDeclarer := NULL; 
    END IF;
END;
/


CREATE OR REPLACE PROCEDURE Update_All_ChargeBatiment IS
BEGIN
    -- Recalcule les données pour toutes les charges liées aux compteurs d'eau
    UPDATE SAE_ChargeBatiment CB
    SET CB.eauConsommation = (
        SELECT SUM(CEB.IndiceCompteur - CEB_PREV.IndiceCompteur)
        FROM SAE_CompteurEauBatiment CEB
        JOIN SAE_CompteurEauBatiment CEB_PREV ON CEB.numCompteurPrec = CEB_PREV.NumCompteur
        WHERE CEB.IDChargeBatiment = CB.IDChargeBatiment
    ),
    CB.eauTotalFacture = (
        SELECT SUM(CEB.MontantFacture)
        FROM SAE_CompteurEauBatiment CEB
        WHERE CEB.IDChargeBatiment = CB.IDChargeBatiment
    ),
    CB.eauCompteur = (
        SELECT SUM(CEB.PartieFixe)
        FROM SAE_CompteurEauBatiment CEB
        WHERE CEB.IDChargeBatiment = CB.IDChargeBatiment
    ),
    CB.eauPrixMoyenConso = (
        SELECT AVG(CEB.partieVariable)
        FROM SAE_CompteurEauBatiment CEB
        WHERE CEB.IDChargeBatiment = CB.IDChargeBatiment
    );
END;
/

CREATE OR REPLACE TRIGGER trg_CalculatePVCompteurBat
BEFORE INSERT OR UPDATE ON SAE_CompteurEauBatiment
FOR EACH ROW
BEGIN
    IF :NEW.MontantFacture IS NOT NULL AND :NEW.PartieFixe IS NOT NULL THEN
        :NEW.partieVariable := :NEW.MontantFacture - :NEW.PartieFixe;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_CalculateEauCompteurBat
AFTER INSERT OR UPDATE ON SAE_CompteurEauBatiment
BEGIN
    Update_All_ChargeBatiment;
END;
/



-- CHARGE LOCATION
CREATE OR REPLACE FUNCTION calculateChargeLocation(
    v_valeurCharge NUMBER,
    v_NbMoisOccupation NUMBER,
    v_nbLocation NUMBER
) RETURN NUMBER IS
BEGIN
    IF v_NbMoisOccupation IS NOT NULL AND v_valeurCharge IS NOT NULL AND v_NbMoisOccupation IS NOT NULL THEN
        RETURN ROUND(v_valeurCharge / (v_nbLocation * v_NbMoisOccupation), 2);
    ELSE
        RETURN NULL;
    END IF;
END;
/

create or replace FUNCTION calculateNbMoisOccupationCL (
    p_IDContrat VARCHAR2,
    p_IDChargeBatiment VARCHAR2
) RETURN NUMBER IS
    v_dateDebut DATE;
    v_dateFin DATE;
    v_anneeCharge NUMBER;
    v_nbMois NUMBER := 1;
BEGIN
    -- Récupérer la date de début et de fin de location
    BEGIN
        SELECT L.DateFinBail, L.DernierLoyerPayer
        INTO v_dateFin, v_dateDebut
        FROM SAE_Location L
        WHERE L.IDContrat = p_IDContrat;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_nbMois;
    END;

    -- Récupérer l'année de la charge bâtiment
    BEGIN
        SELECT TO_NUMBER(CB.AnneeCharge)
        INTO v_anneeCharge
        FROM SAE_ChargeBatiment CB
        WHERE CB.IDChargeBatiment = p_IDChargeBatiment;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_nbMois;
    END;
    
    IF v_dateDebut IS NULL OR v_dateFin IS NULL THEN
        RETURN v_nbMois;
    END IF;

    -- Vérifier si les dates sont dans l'année de la charge
    IF TO_NUMBER(TO_CHAR(v_dateDebut, 'YYYY')) = v_anneeCharge THEN
        -- Si la date de début est dans l'année de la charge, calculer le nombre de mois à partir de cette date
        v_nbMois := MONTHS_BETWEEN(LEAST(ADD_MONTHS(TO_DATE(v_anneeCharge || '-12-31', 'YYYY-MM-DD'), 1), v_dateFin), v_dateDebut);
    ELSIF TO_NUMBER(TO_CHAR(v_dateFin, 'YYYY')) = v_anneeCharge THEN
        -- Si la date de fin est dans l'année de la charge, calculer le nombre de mois jusqu'à  cette date
        v_nbMois := MONTHS_BETWEEN(v_dateFin, GREATEST(TO_DATE(v_anneeCharge || '-01-01', 'YYYY-MM-DD'), v_dateDebut));
    END IF;

    -- Arrondir le nb de mois au mois supérieur
    RETURN CEIL(v_nbMois);
END;
/ 

CREATE OR REPLACE TRIGGER trg_CreateLocCharges
BEFORE INSERT ON SAE_ChargeLocation
FOR EACH ROW
DECLARE 
    v_IDChargeBatiment SAE_ChargeBatiment.IDChargeBatiment%type;
BEGIN 
    SELECT IDChargeBatiment
    INTO v_IDChargeBatiment
    FROM SAE_Bail
    JOIN SAE_Bien ON SAE_Bien.IDBien = SAE_Bail.IDBien
    JOIN SAE_Batiment ON SAE_Batiment.IDBatiment = SAE_Bien.IDBatiment
    JOIN SAE_ChargeBatiment ON SAE_ChargeBatiment.IDBatiment = SAE_Batiment.IDBatiment 
    WHERE IDContrat = :NEW.IDContrat
    AND SAE_ChargeBatiment.CBActifON = 'O';

    -- IDChargeBatiment
    IF v_IDChargeBatiment IS NOT NULL THEN
        :NEW.IDChargeBatiment := v_IDChargeBatiment;
    ELSE
        RAISE_APPLICATION_ERROR(-20007, 'Aucune charge active associé au batiment du bien en location');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        NULL;
END;
/

CREATE OR REPLACE TRIGGER trg_CalculateLocCharges
BEFORE INSERT OR UPDATE ON SAE_ChargeLocation
FOR EACH ROW
DECLARE
    v_eauPrixMoyenConso DECIMAL(15,2);
    v_eauCompteur DECIMAL(15,2);
    v_OrdureMenagere DECIMAL(15,2);
    v_Electricite DECIMAL(15,2);
    v_Entretien DECIMAL(15,2);
    v_ValeurProvision DECIMAL(15,2);
    v_nbLocations INT;
    v_IDBatiment SAE_Batiment.IDBatiment%TYPE;
    v_NEWIDProvision SAE_Provision.IDProvision%TYPE;
BEGIN

    -- Si l'IDCB est null, on prend le dernier connu (solution temporaire)
    IF :NEW.IDChargeBatiment IS NULL THEN
        SELECT CB.IDChargeBatiment
        INTO :NEW.IDChargeBatiment
        FROM SAE_ChargeBatiment CB
        JOIN SAE_ChargeLocation CL ON CL.IDChargeBatiment = CB.IDChargeBatiment
        WHERE CL.IDContrat = :NEW.IDContrat
        FETCH FIRST 1 ROWS ONLY;
    END IF;
    
    -- Nombres de mois d'occupations (de l'année de la charge)
    :NEW.NbMoisOccupation := calculateNbMoisOccupationCL(:NEW.IDContrat, :NEW.IDChargeBatiment);

    -- CHARGES EAU
    -- consommation
    IF :NEW.NouvelIndice IS NOT NULL AND :NEW.AncienIndice IS NOT NULL THEN
        :NEW.consommation := :NEW.NouvelIndice - :NEW.AncienIndice;
    ELSE
        :NEW.consommation := :NEW.NouvelIndice;
    END IF;

    SELECT CB.eauPrixMoyenConso, CB.eauCompteur
    INTO v_eauPrixMoyenConso, v_eauCompteur
    FROM SAE_ChargeBatiment CB
    WHERE CB.IDChargeBatiment = :NEW.IDChargeBatiment;

    -- prixConso
    IF :NEW.consommation IS NOT NULL THEN
        :NEW.prixConso := :NEW.consommation * v_eauPrixMoyenConso;
    ELSE
        :NEW.prixConso := NULL;
    END IF;

    -- locationEau
    IF v_eauCompteur IS NOT NULL AND :NEW.NbMoisOccupation IS NOT NULL THEN
        :NEW.locationEau := v_eauCompteur * :NEW.NbMoisOccupation;
    ELSE
        :NEW.locationEau := NULL;
    END IF;

    -- totalChargeEau
    IF :NEW.prixConso IS NOT NULL AND :NEW.locationEau IS NOT NULL THEN
        :NEW.totalChargeEau := :NEW.prixConso + :NEW.locationEau;
    ELSE
        :NEW.totalChargeEau := NULL;
    END IF;

    -- AUTRES CHARGES
    SELECT CB.OrdureMenagere, CB.electricite, CB.entretien
    INTO v_OrdureMenagere, v_Electricite, v_Entretien
    FROM SAE_ChargeBatiment CB
    WHERE CB.IDChargeBatiment = :NEW.IDChargeBatiment;

    -- nombre de locations dans le batiment
    SELECT CB.IDBatiment
    INTO v_IDBatiment
    FROM SAE_ChargeBatiment CB
    WHERE CB.IDChargeBatiment = :NEW.IDChargeBatiment;

    SELECT COUNT(Ba.IDContrat)
    INTO v_nbLocations
    FROM SAE_Bail Ba
    JOIN SAE_Bien Bi ON Ba.IDBien = Bi.IDBien
    WHERE Bi.IDBatiment = v_IDBatiment;

    -- ordureMenagere
    :NEW.ordureMenagere := calculateChargeLocation(v_OrdureMenagere, :NEW.NbMoisOccupation, v_nbLocations);

    -- electricite
    :NEW.electricite := calculateChargeLocation(v_Electricite, :NEW.NbMoisOccupation, v_nbLocations);

    -- entretien
    -- nbMoisOccupation = 1 car on a le montant entretien une seule fois par an
    :NEW.entretien := calculateChargeLocation(v_Entretien, :NEW.NbMoisOccupation, v_nbLocations);

    -- totalCharge
    IF :NEW.totalChargeEau IS NOT NULL AND :NEW.ordureMenagere IS NOT NULL
       AND :NEW.electricite IS NOT NULL AND :NEW.entretien IS NOT NULL THEN
        :NEW.totalCharge := :NEW.locationEau + :NEW.totalChargeEau + :NEW.ordureMenagere + :NEW.electricite + :NEW.entretien;
    ELSE
        :NEW.totalCharge := NULL;
    END IF;

    -- Recuperation SAE_Provision actuel
    SELECT P.ValeurProvision, P.IDProvision
    INTO v_ValeurProvision, v_NEWIDProvision
    FROM SAE_Provision P
    WHERE P.IDContrat = :NEW.IDContrat
    AND :NEW.dateCharge BETWEEN P.DebutProvision AND P.FinProvision;

    -- resteACharge
    IF :NEW.totalCharge IS NOT NULL AND v_ValeurProvision IS NOT NULL THEN
        :NEW.resteACharge := :NEW.totalCharge - v_ValeurProvision;
    ELSE
        :NEW.resteACharge := NULL;
    END IF;

    -- SAE_Provision
    -- nouvelleProvision
    IF :NEW.totalCharge IS NOT NULL AND :NEW.NbMoisOccupation IS NOT NULL THEN
        :NEW.nouvelleProvision := :NEW.totalCharge / :NEW.NbMoisOccupation;
    ELSE
        :NEW.nouvelleProvision := NULL;
    END IF;
END;
/


-- SAE_Location
CREATE OR REPLACE TRIGGER trg_UpdatePaieAJourLoc
BEFORE INSERT OR UPDATE ON SAE_Location
FOR EACH ROW
BEGIN
    IF :NEW.PaiementsAEffectuer = 0 THEN
        :NEW.paiementsAJour := 'O';
    ELSE
        :NEW.paiementsAJour := 'N';
    END IF;
END;
/

-- SAE_Colouer
CREATE OR REPLACE FUNCTION locataireEstEnColocActuel(
    v_IDLocataire VARCHAR2,
    v_IDContrat VARCHAR2
) RETURN NUMBER IS 
    dateDebut DATE;
    dateFin DATE;
BEGIN
    SELECT DateDebutOccupation, DateFinOccupation
    INTO dateDebut, dateFin
    FROM SAE_Colouer
    WHERE IDLocataire = v_IDLocataire
      AND IDContrat = v_IDContrat;

    IF dateDebut < SYSDATE AND (dateFin IS NULL OR dateFin > SYSDATE) THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END;
/

CREATE OR REPLACE FUNCTION soldeDeToutCompte(
    v_IDContrat VARCHAR2
) RETURN NUMBER IS
    v_soldeTotal NUMBER;
BEGIN

    RETURN NULL;
END;
/


-- FONCTIONS
-- Protection Juridique
CREATE OR REPLACE FUNCTION Get_Previous_PJ(
    currentDate DATE
)
RETURN VARCHAR2 IS
    result VARCHAR2(50);
BEGIN
    SELECT IDProtectionJuridique
    INTO result
    FROM SAE_ProtectionJuridique
    WHERE DatePJ < currentDate
    ORDER BY DatePJ DESC
    FETCH FIRST 1 ROWS ONLY;

    RETURN result;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

-- SAE_Assurance
CREATE OR REPLACE FUNCTION Get_Previous_Assurance(
    p_IDBatiment VARCHAR2,
    currentDate DATE
)
RETURN VARCHAR2 IS
    result VARCHAR2(50);
BEGIN
    SELECT numContrat
    INTO result
    FROM SAE_Assurance
    WHERE IDBatiment = p_IDBatiment AND DateAssurance < currentDate
    ORDER BY DateAssurance DESC
    FETCH FIRST 1 ROWS ONLY;

    RETURN result;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/


-- Compteur Eau SAE_Batiment
CREATE OR REPLACE FUNCTION Get_Previous_NumCompteur(
    p_IDBatiment VARCHAR2,
    p_CurrentDate DATE
)
RETURN VARCHAR2 IS
    result VARCHAR2(50);
BEGIN
    SELECT NumCompteur
    INTO result
    FROM SAE_CompteurEauBatiment ceb
    JOIN SAE_ChargeBatiment cb ON ceb.IDChargeBatiment = cb.IDChargeBatiment
    WHERE cb.IDBatiment = p_IDBatiment AND ceb.DateChargeEau < p_CurrentDate
    ORDER BY ceb.DateChargeEau DESC
    FETCH FIRST 1 ROWS ONLY; 

    RETURN result;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

-- Charge SAE_Location
CREATE OR REPLACE FUNCTION Get_Previous_Indice(
    p_IDContrat VARCHAR2,
    p_CurrentDate DATE
)
RETURN NUMBER IS
    result NUMBER;
BEGIN
    BEGIN
        SELECT NouvelIndice
        INTO result
        FROM SAE_ChargeLocation
        WHERE IDContrat = p_IDContrat 
          AND dateCharge < p_CurrentDate
          AND NouvelIndice IS NOT NULL
        ORDER BY dateCharge DESC
        FETCH FIRST 1 ROWS ONLY;

        RETURN result;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END;

    -- Si pas de NouvelIndice, retourne l'IndiceInitial du bail
    BEGIN
        SELECT IndiceInitial
        INTO result
        FROM SAE_Bail
        WHERE IDContrat = p_IDContrat;

        RETURN result;
    END;
END;
/


-- SAE_Colouer
CREATE OR REPLACE FUNCTION Get_Default_QuotiteProvisions(
    p_IDContrat VARCHAR2
)
RETURN NUMBER IS
    result NUMBER;
BEGIN
    SELECT AVG(QuotiteProvisions)
    INTO result
    FROM SAE_Colouer
    WHERE IDContrat = p_IDContrat;

    RETURN result;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 1; 
END;
/

CREATE OR REPLACE PROCEDURE desactiverChargesLocation(
    v_IDChargeLocation VARCHAR2,
    v_IDContrat VARCHAR2
) IS
    v_IDChargeBatiment SAE_ChargeBatiment.IDChargeBatiment%TYPE;
BEGIN
    UPDATE SAE_ChargeLocation
    SET CLActifON = 'N'
    WHERE IDChargeLocation = v_IDChargeLocation;

    -- Desactive la SAE_Provision associee au bail
    UPDATE SAE_Provision
    SET ProvisionActifON = 'N'
    WHERE IDContrat = v_IDContrat
    AND ProvisionActifON = 'O';
    
    -- Desactive la SAE_ChargeBatiment associée à la ChargeLocation
    SELECT IDChargeBatiment
    INTO v_IDChargeBatiment
    FROM SAE_ChargeLocation CL
    WHERE IDChargeLocation = v_IDChargeLocation
    FETCH FIRST 1 ROWS ONLY;
    
    UPDATE SAE_ChargeBatiment
    SET CBActifON = 'N'
    WHERE IDChargeBatiment = v_IDChargeBatiment;
END;
/

CREATE OR REPLACE FUNCTION mettreFinABail(
   v_IDContrat VARCHAR2,
   v_IDChargeLocation VARCHAR2,
   v_resteACharge NUMBER,
   v_PaiementsAEffectuer NUMBER
) RETURN NUMBER IS
BEGIN
    UPDATE SAE_Bail
    SET BailActifON = 'N'
    WHERE IDContrat = v_IDContrat;

    desactiverChargesLocation(v_IDChargeLocation, v_IDContrat);

    -- Renvoie l'argent dû par le locataire
    RETURN v_resteACharge + v_PaiementsAEffectuer;
END;
/
 

CREATE OR REPLACE FUNCTION revenusMensuels
RETURN NUMBER IS
    revenus NUMBER;
BEGIN
    -- Requête pour calculer les revenus mensuels
    SELECT COALESCE(SUM(LoyerTTC), 0)
    INTO revenus
    FROM SAE_Bail b
    WHERE b.BailActifON = 'O';

    RETURN revenus;
EXCEPTION
    WHEN OTHERS THEN
        -- Gère les exceptions générales et retourne 0 en cas d'erreur
        RETURN 0;
END;
/ 

CREATE OR REPLACE PROCEDURE creerChargeLocation(
    v_IDChargeLocation VARCHAR2,
    v_IDContrat VARCHAR2,
    v_dateCharge DATE

) IS BEGIN
    INSERT INTO SAE_ChargeLocation
    (IDChargeLocation, NouvelIndice, AncienIndice, IDContrat, CLActifON, dateCharge)
    VALUES(
        v_IDChargeLocation,
        Get_Previous_Indice(v_IDContrat, SYSDATE),
        Get_Previous_Indice(v_IDContrat, SYSDATE),
        v_IDContrat,
        'O',
        v_dateCharge
    );
END;
/

CREATE OR REPLACE FUNCTION RegularisationChargesLocAnnuel(
    v_IDContrat VARCHAR2,
    v_IDChargeLocation VARCHAR2,
    v_dateCharge DATE,
    v_nvProvision NUMBER,
    v_resteACharge NUMBER,
    v_IDNewProvision VARCHAR2,
    v_IDNewChargeLocation VARCHAR2
) RETURN NUMBER IS 
    v_dateFinContrat DATE;
BEGIN
    SELECT DateFinBail
    INTO v_dateFinContrat
    FROM SAE_Location
    WHERE IDContrat = v_IDContrat;

    IF v_dateFinContrat < ADD_MONTHS(v_dateCharge, 24) THEN
        v_dateFinContrat := ADD_MONTHS(v_dateCharge, 24);
    END IF;

    desactiverChargesLocation(v_IDChargeLocation, v_IDContrat);

    -- Insertion automatique de la nouvelle SAE_Provision quand le calcul des charges est terminer 
    IF v_nvProvision IS NOT NULL THEN
        INSERT INTO SAE_Provision (IDProvision, ValeurProvision, DebutProvision, FinProvision, ProvisionActifON, IDContrat)
        VALUES (
            v_IDNewProvision,
            v_nvProvision,
            ADD_MONTHS(v_dateCharge, 12),
            v_dateFinContrat,
            'O',
            v_IDContrat
        );
    END IF;
    
    creerChargeLocation(v_IDNewChargeLocation, v_IDContrat, ADD_MONTHS(v_dateCharge, 12));
    
    RETURN v_resteACharge;
END;
/

CREATE OR REPLACE FUNCTION Total_Loyers_Perçus RETURN NUMBER IS
   total_loyers NUMBER; -- Variable pour stocker le total des loyers
BEGIN
   -- On récupère la somme des loyers TTC pour les baux actifs
   SELECT SUM(LoyerTTC)
   INTO total_loyers
   FROM SAE_Bail
   WHERE BailActifON = 'O';
   
   RETURN total_loyers;
END Total_Loyers_Perçus;
/

CREATE OR REPLACE FUNCTION Rentabilite_Brute RETURN NUMBER IS
   total_loyers NUMBER;  -- Variable pour stocker le total des loyers perçus
   total_charges NUMBER; -- Variable pour stocker le total des charges des bâtiments
   rentabilite NUMBER;   -- Variable pour stocker la rentabilité calculée
BEGIN
   -- Récupérer le total des loyers perçus (baux actifs uniquement)
   SELECT SUM(LoyerTTC)
   INTO total_loyers
   FROM SAE_Bail
   WHERE BailActifON = 'O';

   -- Calculer la rentabilité brute (éviter la division par zéro)
   IF total_loyers > 0 THEN
      rentabilite := (total_loyers - Total_Charges_Batiments()) / total_loyers;
   ELSE
      rentabilite := 0;
   END IF;

   RETURN ROUND(rentabilite, 2);
END Rentabilite_Brute;
/

CREATE OR REPLACE FUNCTION Total_Charges_Batiments RETURN NUMBER IS
    total_charges NUMBER; -- Variable pour stocker le total des charges
BEGIN
    -- Récupérer la somme des charges (électricité, entretien et eau)
    SELECT SUM(electricite + entretien + eauTotalFacture)
    INTO total_charges
    FROM SAE_ChargeBatiment
    WHERE CBActifON = 'O';
   
    IF total_charges IS NOT NULL THEN
        RETURN ROUND(total_charges, 2);
    ELSE
        RETURN 0;
    END IF;
END Total_Charges_Batiments;
/

CREATE OR REPLACE FUNCTION Charges_Non_Recuperees RETURN NUMBER IS
   total_non_recuperees NUMBER;
BEGIN
   -- Récupérer la somme des "reste à charge" pour les charges actives des locations
   SELECT SUM(resteACharge)
   INTO total_non_recuperees
   FROM SAE_ChargeLocation
   WHERE CLActifON = 'O';
   
   IF total_non_recuperees IS NOT NULL THEN
   -- Retourner le total des charges non récupérées
      RETURN total_non_recuperees;
   ELSE
      RETURN 0;
   END IF;   
END Charges_Non_Recuperees;
/

CREATE OR REPLACE FUNCTION Total_A_Declarer RETURN NUMBER IS
   total_declarer NUMBER;
BEGIN
   -- Récupérer la somme des montants à déclarer pour les bâtiments actifs
   SELECT SUM(aDeclarer)
   INTO total_declarer
   FROM SAE_ChargeBatiment
   WHERE CBActifON = 'O';
   
   IF total_declarer IS NOT NULL THEN
   -- Retourner le montant total à déclarer
      RETURN total_declarer;
   ELSE
      RETURN 0;
   END IF; 
END Total_A_Declarer;
/

CREATE OR REPLACE FUNCTION Total_Travaux_Declarés RETURN NUMBER IS
   total_travaux NUMBER;
BEGIN
   -- Récupérer la somme des montants déclarables pour les travaux actifs
   SELECT SUM(montantADeclarer)
   INTO total_travaux
   FROM SAE_FactureTravaux
   WHERE TravauxActifON = 'O';
   
   IF total_travaux IS NOT NULL THEN
      RETURN total_travaux;
   ELSE
      RETURN 0;
   END IF; 
END Total_Travaux_Declarés;
/

CREATE OR REPLACE FUNCTION Taux_Occupation RETURN NUMBER IS
   total_biens NUMBER;   -- Nombre total de biens
   biens_loues NUMBER;   -- Nombre de biens actuellement loués
   taux NUMBER;          -- Taux d'occupation calculé
BEGIN
   -- Récupérer le nombre total de biens
   SELECT COUNT(*)
   INTO total_biens
   FROM SAE_Bien;

   -- Récupérer le nombre de biens loués (baux actifs)
   SELECT COUNT(*)
   INTO biens_loues
   FROM SAE_Bien
   WHERE IDBien IN (SELECT IDBien FROM SAE_Bail WHERE BailActifON = 'O');
   
   -- Calculer le taux d'occupation (éviter la division par zéro)
   IF total_biens > 0 THEN
      taux := (biens_loues / total_biens) * 100;
   ELSE
      taux := 0;
   END IF;
   RETURN taux;
END Taux_Occupation;
/

CREATE OR REPLACE FUNCTION Total_Primes_Assurance RETURN NUMBER IS
   total_primes NUMBER;
BEGIN
   -- Récupérer la somme des primes pour les contrats actifs
   SELECT SUM(Prime)
   INTO total_primes
   FROM SAE_Assurance
   WHERE AssuranceActifON = 'O';

   RETURN total_primes;
END;
/


commit;