-- =====================================================================
--  01_creare_tabele.sql
--  Baza de date pentru gestiunea unui magazin de încălțăminte
--  Scriptul poate fi rulat de mai multe ori: întâi șterge obiectele vechi.
-- =====================================================================

-- Ștergerea obiectelor existente (ignoră eroarea dacă obiectul nu există)
BEGIN
    FOR obj IN (
        SELECT object_name, object_type
        FROM user_objects
        WHERE object_type IN ('TABLE', 'SEQUENCE', 'VIEW', 'PACKAGE', 'PROCEDURE', 'FUNCTION')
          AND object_name NOT LIKE 'BIN$%'
    ) LOOP
        BEGIN
            IF obj.object_type = 'TABLE' THEN
                EXECUTE IMMEDIATE 'DROP TABLE ' || obj.object_name || ' CASCADE CONSTRAINTS PURGE';
            ELSE
                EXECUTE IMMEDIATE 'DROP ' || obj.object_type || ' ' || obj.object_name;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN NULL;  -- obiectul a fost deja șters (ex. tabel șters în cascadă)
        END;
    END LOOP;
END;
/

-- ---------------------------------------------------------------------
-- CATEGORII: tipuri de încălțăminte (sport, ghete, sandale etc.)
-- ---------------------------------------------------------------------
CREATE TABLE categorii (
    id_categorie  NUMBER(4)     CONSTRAINT pk_categorii PRIMARY KEY,
    denumire      VARCHAR2(50)  CONSTRAINT nn_categorii_den NOT NULL
                                CONSTRAINT uq_categorii_den UNIQUE
);

-- ---------------------------------------------------------------------
-- FURNIZORI
-- ---------------------------------------------------------------------
CREATE TABLE furnizori (
    id_furnizor   NUMBER(4)     CONSTRAINT pk_furnizori PRIMARY KEY,
    nume          VARCHAR2(100) CONSTRAINT nn_furnizori_nume NOT NULL,
    telefon       VARCHAR2(15),
    email         VARCHAR2(100) CONSTRAINT uq_furnizori_email UNIQUE,
    oras          VARCHAR2(50)
);

-- ---------------------------------------------------------------------
-- PRODUSE: un model de încălțăminte (mărimile sunt în STOCURI)
-- ---------------------------------------------------------------------
CREATE TABLE produse (
    id_produs     NUMBER(6)     CONSTRAINT pk_produse PRIMARY KEY,
    denumire      VARCHAR2(100) CONSTRAINT nn_produse_den NOT NULL,
    brand         VARCHAR2(50)  CONSTRAINT nn_produse_brand NOT NULL,
    gen           CHAR(1)       CONSTRAINT ck_produse_gen CHECK (gen IN ('M', 'F', 'U')),
    pret          NUMBER(8, 2)  CONSTRAINT nn_produse_pret NOT NULL
                                CONSTRAINT ck_produse_pret CHECK (pret > 0),
    id_categorie  NUMBER(4)     CONSTRAINT fk_produse_categorii REFERENCES categorii (id_categorie),
    id_furnizor   NUMBER(4)     CONSTRAINT fk_produse_furnizori REFERENCES furnizori (id_furnizor),
    data_adaugare DATE          DEFAULT SYSDATE
);

-- ---------------------------------------------------------------------
-- STOCURI: câte perechi există din fiecare produs, pe fiecare mărime
-- ---------------------------------------------------------------------
CREATE TABLE stocuri (
    id_produs     NUMBER(6)     CONSTRAINT fk_stocuri_produse REFERENCES produse (id_produs) ON DELETE CASCADE,
    marime        NUMBER(3, 1)  CONSTRAINT ck_stocuri_marime CHECK (marime BETWEEN 30 AND 50),
    cantitate     NUMBER(5)     DEFAULT 0
                                CONSTRAINT ck_stocuri_cant CHECK (cantitate >= 0),
    CONSTRAINT pk_stocuri PRIMARY KEY (id_produs, marime)
);

-- ---------------------------------------------------------------------
-- ANGAJATI: auto-referință (id_manager) pentru ierarhie
-- ---------------------------------------------------------------------
CREATE TABLE angajati (
    id_angajat    NUMBER(4)     CONSTRAINT pk_angajati PRIMARY KEY,
    nume          VARCHAR2(50)  CONSTRAINT nn_angajati_nume NOT NULL,
    prenume       VARCHAR2(50)  CONSTRAINT nn_angajati_prenume NOT NULL,
    functie       VARCHAR2(50),
    salariu       NUMBER(8, 2)  CONSTRAINT ck_angajati_sal CHECK (salariu > 0),
    data_angajare DATE          DEFAULT SYSDATE,
    id_manager    NUMBER(4)     CONSTRAINT fk_angajati_manager REFERENCES angajati (id_angajat)
);

-- ---------------------------------------------------------------------
-- CLIENTI
-- ---------------------------------------------------------------------
CREATE TABLE clienti (
    id_client          NUMBER(6)     CONSTRAINT pk_clienti PRIMARY KEY,
    nume               VARCHAR2(50)  CONSTRAINT nn_clienti_nume NOT NULL,
    prenume            VARCHAR2(50)  CONSTRAINT nn_clienti_prenume NOT NULL,
    email              VARCHAR2(100) CONSTRAINT uq_clienti_email UNIQUE,
    telefon            VARCHAR2(15),
    oras               VARCHAR2(50),
    data_inregistrare  DATE          DEFAULT SYSDATE
);

-- ---------------------------------------------------------------------
-- COMENZI
-- ---------------------------------------------------------------------
CREATE TABLE comenzi (
    id_comanda    NUMBER(8)     CONSTRAINT pk_comenzi PRIMARY KEY,
    id_client     NUMBER(6)     CONSTRAINT nn_comenzi_client NOT NULL
                                CONSTRAINT fk_comenzi_clienti REFERENCES clienti (id_client),
    id_angajat    NUMBER(4)     CONSTRAINT fk_comenzi_angajati REFERENCES angajati (id_angajat),
    data_comanda  DATE          DEFAULT SYSDATE CONSTRAINT nn_comenzi_data NOT NULL,
    status        VARCHAR2(20)  DEFAULT 'NOUA'
                                CONSTRAINT ck_comenzi_status
                                CHECK (status IN ('NOUA', 'EXPEDIATA', 'LIVRATA', 'ANULATA')),
    total         NUMBER(10, 2) DEFAULT 0
);

-- ---------------------------------------------------------------------
-- DETALII_COMANDA: produsele (și mărimile) dintr-o comandă
-- ---------------------------------------------------------------------
CREATE TABLE detalii_comanda (
    id_comanda    NUMBER(8)     CONSTRAINT fk_detalii_comenzi REFERENCES comenzi (id_comanda) ON DELETE CASCADE,
    id_produs     NUMBER(6),
    marime        NUMBER(3, 1),
    cantitate     NUMBER(3)     CONSTRAINT ck_detalii_cant CHECK (cantitate > 0),
    pret_unitar   NUMBER(8, 2)  CONSTRAINT nn_detalii_pret NOT NULL,
    CONSTRAINT pk_detalii_comanda PRIMARY KEY (id_comanda, id_produs, marime),
    CONSTRAINT fk_detalii_stocuri FOREIGN KEY (id_produs, marime) REFERENCES stocuri (id_produs, marime)
);

-- Secvență pentru comenzile noi (folosită în procedurile PL/SQL)
CREATE SEQUENCE seq_comenzi START WITH 1000 INCREMENT BY 1 NOCACHE;
