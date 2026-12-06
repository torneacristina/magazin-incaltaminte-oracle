-- =====================================================================
--  03_cerinte_sql.sql
--  Cerințe SQL: interogări, funcții, joncțiuni, grupări, subcereri,
--  operatori pe mulțimi, funcții analitice, interogări ierarhice,
--  DDL (vederi, indecși, ALTER), DML și tranzacții.
-- =====================================================================


-- =====================================================================
--  PARTEA I – Interogări simple și funcții single-row
-- =====================================================================

-- Cerința 1: Afișați produsele cu prețul între 300 și 600 de lei,
-- ordonate descrescător după preț, apoi alfabetic după denumire.
SELECT denumire, brand, pret
FROM produse
WHERE pret BETWEEN 300 AND 600
ORDER BY pret DESC, denumire;

-- Cerința 2: Afișați clienții al căror nume începe cu litera „P”
-- sau care locuiesc în București ori Cluj-Napoca.
SELECT nume, prenume, oras
FROM clienti
WHERE nume LIKE 'P%'
   OR oras IN ('Bucuresti', 'Cluj-Napoca')
ORDER BY oras, nume;

-- Cerința 3: Afișați toți clienții; dacă un client nu are telefon,
-- afișați textul „Nespecificat”. Numărați separat clienții fără telefon.
SELECT nume || ' ' || prenume AS client,
       NVL(telefon, 'Nespecificat') AS telefon
FROM clienti;

SELECT COUNT(*) AS clienti_fara_telefon
FROM clienti
WHERE telefon IS NULL;

-- Cerința 4: Pentru fiecare angajat afișați numele complet cu majuscule,
-- data angajării în formatul „DD Month YYYY” și vechimea în ani întregi.
SELECT UPPER(nume) || ' ' || INITCAP(prenume)          AS angajat,
       TO_CHAR(data_angajare, 'DD Month YYYY')          AS data_angajare,
       TRUNC(MONTHS_BETWEEN(SYSDATE, data_angajare) / 12) AS vechime_ani
FROM angajati
ORDER BY vechime_ani DESC;

-- Cerința 5: Încadrați produsele în segmente de preț (Buget < 300,
-- Mediu 300–700, Premium > 700) și afișați genul în clar.
SELECT denumire,
       pret,
       CASE
           WHEN pret < 300 THEN 'Buget'
           WHEN pret <= 700 THEN 'Mediu'
           ELSE 'Premium'
       END AS segment,
       DECODE(gen, 'M', 'Barbati', 'F', 'Femei', 'U', 'Unisex') AS gen
FROM produse
ORDER BY pret;

-- Cerința 6: Afișați produsele adăugate în ultimele 6 luni și câte zile
-- au trecut de la adăugare.
SELECT denumire,
       TO_CHAR(data_adaugare, 'DD.MM.YYYY') AS adaugat_la,
       TRUNC(SYSDATE - data_adaugare)       AS zile_de_la_adaugare
FROM produse
WHERE data_adaugare >= ADD_MONTHS(SYSDATE, -6)
ORDER BY data_adaugare DESC;


-- =====================================================================
--  PARTEA II – Joncțiuni
-- =====================================================================

-- Cerința 7: Afișați comenzile cu numele clientului și al angajatului
-- care a procesat comanda (joncțiune între 3 tabele).
SELECT co.id_comanda,
       TO_CHAR(co.data_comanda, 'DD.MM.YYYY') AS data_comanda,
       cl.nume || ' ' || cl.prenume           AS client,
       an.nume || ' ' || an.prenume           AS angajat,
       co.status,
       co.total
FROM comenzi co
JOIN clienti  cl ON cl.id_client  = co.id_client
JOIN angajati an ON an.id_angajat = co.id_angajat
ORDER BY co.data_comanda;

-- Cerința 8: Afișați toate categoriile și numărul de produse din fiecare,
-- inclusiv categoriile care nu au niciun produs (LEFT OUTER JOIN).
SELECT ca.denumire, COUNT(p.id_produs) AS nr_produse
FROM categorii ca
LEFT JOIN produse p ON p.id_categorie = ca.id_categorie
GROUP BY ca.denumire
ORDER BY nr_produse DESC;

-- Cerința 9: Afișați fiecare angajat împreună cu managerul său
-- (self join); directorul apare cu „-” la manager.
SELECT a.nume || ' ' || a.prenume                  AS angajat,
       a.functie,
       NVL(m.nume || ' ' || m.prenume, '-')        AS manager
FROM angajati a
LEFT JOIN angajati m ON m.id_angajat = a.id_manager
ORDER BY a.id_angajat;

-- Cerința 10: Afișați conținutul comenzii 10: produs, brand, mărime,
-- cantitate și valoarea fiecărei linii (JOIN ... USING).
SELECT p.denumire, p.brand, d.marime, d.cantitate,
       d.cantitate * d.pret_unitar AS valoare
FROM detalii_comanda d
JOIN produse p USING (id_produs)
WHERE d.id_comanda = 10;


-- =====================================================================
--  PARTEA III – Funcții de grup
-- =====================================================================

-- Cerința 11: Calculați valoarea vânzărilor pe fiecare categorie, fără
-- comenzile anulate. Afișați doar categoriile cu vânzări peste 1000 lei.
SELECT ca.denumire,
       SUM(d.cantitate * d.pret_unitar) AS valoare_vanzari,
       SUM(d.cantitate)                 AS perechi_vandute
FROM detalii_comanda d
JOIN comenzi   co ON co.id_comanda   = d.id_comanda
JOIN produse   p  ON p.id_produs     = d.id_produs
JOIN categorii ca ON ca.id_categorie = p.id_categorie
WHERE co.status <> 'ANULATA'
GROUP BY ca.denumire
HAVING SUM(d.cantitate * d.pret_unitar) > 1000
ORDER BY valoare_vanzari DESC;

-- Cerința 12: Pentru fiecare oraș afișați numărul de clienți și datele
-- primei și ultimei înregistrări.
SELECT oras,
       COUNT(*)                                     AS nr_clienti,
       TO_CHAR(MIN(data_inregistrare), 'DD.MM.YYYY') AS prima_inregistrare,
       TO_CHAR(MAX(data_inregistrare), 'DD.MM.YYYY') AS ultima_inregistrare
FROM clienti
GROUP BY oras
ORDER BY nr_clienti DESC, oras;

-- Cerința 13: Afișați stocul total pe brand și pe categorie, cu subtotaluri
-- pe brand și un total general (GROUP BY ROLLUP).
SELECT NVL(p.brand, 'TOTAL GENERAL')  AS brand,
       NVL(ca.denumire, 'Subtotal')   AS categorie,
       SUM(s.cantitate)               AS perechi_in_stoc
FROM stocuri s
JOIN produse   p  ON p.id_produs     = s.id_produs
JOIN categorii ca ON ca.id_categorie = p.id_categorie
GROUP BY ROLLUP (p.brand, ca.denumire)
ORDER BY p.brand, ca.denumire;


-- =====================================================================
--  PARTEA IV – Subcereri
-- =====================================================================

-- Cerința 14: Afișați produsele mai scumpe decât prețul mediu al tuturor
-- produselor (subcerere single-row).
SELECT denumire, pret,
       (SELECT ROUND(AVG(pret), 2) FROM produse) AS pret_mediu
FROM produse
WHERE pret > (SELECT AVG(pret) FROM produse)
ORDER BY pret DESC;

-- Cerința 15: Afișați clienții care nu au plasat nicio comandă (NOT EXISTS).
SELECT cl.nume, cl.prenume, cl.email
FROM clienti cl
WHERE NOT EXISTS (SELECT 1
                  FROM comenzi co
                  WHERE co.id_client = cl.id_client);

-- Cerința 16: Afișați produsele care nu au fost vândute niciodată (NOT IN).
SELECT id_produs, denumire, brand
FROM produse
WHERE id_produs NOT IN (SELECT id_produs FROM detalii_comanda);

-- Cerința 17: Afișați cel mai scump produs din fiecare categorie
-- (subcerere corelată).
SELECT ca.denumire AS categorie, p.denumire AS produs, p.pret
FROM produse p
JOIN categorii ca ON ca.id_categorie = p.id_categorie
WHERE p.pret = (SELECT MAX(p2.pret)
                FROM produse p2
                WHERE p2.id_categorie = p.id_categorie)
ORDER BY p.pret DESC;

-- Cerința 18: Afișați angajații care au salariul mai mare decât salariul
-- oricărui vânzător (operatorul ALL).
SELECT nume, prenume, functie, salariu
FROM angajati
WHERE salariu > ALL (SELECT salariu FROM angajati WHERE functie = 'Vanzator')
ORDER BY salariu DESC;

-- Cerința 19: Afișați top 3 clienți după valoarea totală a comenzilor
-- livrate (subcerere factorizată WITH + FETCH FIRST).
WITH valoare_clienti AS (
    SELECT id_client, SUM(total) AS valoare, COUNT(*) AS nr_comenzi
    FROM comenzi
    WHERE status = 'LIVRATA'
    GROUP BY id_client
)
SELECT cl.nume || ' ' || cl.prenume AS client, v.nr_comenzi, v.valoare
FROM valoare_clienti v
JOIN clienti cl ON cl.id_client = v.id_client
ORDER BY v.valoare DESC
FETCH FIRST 3 ROWS ONLY;


-- =====================================================================
--  PARTEA V – Operatori pe mulțimi
-- =====================================================================

-- Cerința 20: a) toate orașele în care magazinul are clienți sau furnizori (UNION);
--             b) orașele în care există atât clienți, cât și furnizori (INTERSECT);
--             c) orașele cu clienți, dar fără furnizori (MINUS).
SELECT oras FROM clienti
UNION
SELECT oras FROM furnizori;

SELECT oras FROM clienti
INTERSECT
SELECT oras FROM furnizori;

SELECT oras FROM clienti
MINUS
SELECT oras FROM furnizori;


-- =====================================================================
--  PARTEA VI – Funcții analitice și interogări ierarhice
-- =====================================================================

-- Cerința 21: Realizați clasamentul produselor în funcție de valoarea
-- vânzărilor, separat pentru fiecare categorie (RANK ... OVER PARTITION BY).
SELECT categorie, produs, valoare,
       RANK() OVER (PARTITION BY categorie ORDER BY valoare DESC) AS loc_in_categorie
FROM (
    SELECT ca.denumire AS categorie, p.denumire AS produs,
           SUM(d.cantitate * d.pret_unitar) AS valoare
    FROM detalii_comanda d
    JOIN produse   p  ON p.id_produs     = d.id_produs
    JOIN categorii ca ON ca.id_categorie = p.id_categorie
    GROUP BY ca.denumire, p.denumire
)
ORDER BY categorie, loc_in_categorie;

-- Cerința 22: Pentru fiecare comandă afișați totalul cumulat al clientului
-- până la acea comandă și valoarea comenzii sale anterioare (SUM OVER, LAG).
SELECT id_client, id_comanda,
       TO_CHAR(data_comanda, 'DD.MM.YYYY') AS data_comanda,
       total,
       SUM(total) OVER (PARTITION BY id_client ORDER BY data_comanda) AS total_cumulat,
       LAG(total) OVER (PARTITION BY id_client ORDER BY data_comanda) AS comanda_anterioara
FROM comenzi
ORDER BY id_client, data_comanda;

-- Cerința 23: Afișați organigrama magazinului, pornind de la director
-- (CONNECT BY PRIOR, LEVEL, SYS_CONNECT_BY_PATH).
SELECT LPAD(' ', (LEVEL - 1) * 4) || nume || ' ' || prenume AS organigrama,
       functie,
       LEVEL AS nivel,
       SYS_CONNECT_BY_PATH(nume, ' > ') AS cale
FROM angajati
START WITH id_manager IS NULL
CONNECT BY PRIOR id_angajat = id_manager
ORDER SIBLINGS BY nume;


-- =====================================================================
--  PARTEA VII – DDL: vederi, indecși, modificarea structurii
-- =====================================================================

-- Cerința 24: Creați vederea V_PRODUSE_STOC care afișează fiecare produs
-- cu stocul total pe toate mărimile. Folosind vederea, afișați produsele
-- cu mai puțin de 5 perechi în stoc.
CREATE OR REPLACE VIEW v_produse_stoc AS
SELECT p.id_produs, p.denumire, p.brand, p.pret,
       NVL(SUM(s.cantitate), 0) AS stoc_total
FROM produse p
LEFT JOIN stocuri s ON s.id_produs = p.id_produs
GROUP BY p.id_produs, p.denumire, p.brand, p.pret;

SELECT denumire, brand, stoc_total
FROM v_produse_stoc
WHERE stoc_total < 5
ORDER BY stoc_total;

-- Cerința 25: Creați un index pentru căutarea rapidă a produselor după brand
-- și verificați-l în dicționarul de date.
CREATE INDEX idx_produse_brand ON produse (brand);

SELECT index_name, table_name, column_name
FROM user_ind_columns
WHERE index_name = 'IDX_PRODUSE_BRAND';

-- Cerința 26: Adăugați în tabela PRODUSE coloana DISCOUNT (procent),
-- cu valoarea implicită 0 și o constrângere care o limitează la 0–70.
ALTER TABLE produse ADD (
    discount NUMBER(2) DEFAULT 0
             CONSTRAINT ck_produse_discount CHECK (discount BETWEEN 0 AND 70)
);


-- =====================================================================
--  PARTEA VIII – DML și controlul tranzacțiilor
-- =====================================================================

-- Cerința 27: Adăugați un client nou; ID-ul se calculează ca maximul
-- existent + 1 (INSERT cu subcerere).
INSERT INTO clienti (id_client, nume, prenume, email, telefon, oras)
SELECT MAX(id_client) + 1, 'Moldovan', 'Bianca', 'bianca.moldovan@email.com', '0722111011', 'Brasov'
FROM clienti;

-- Cerința 28: Aplicați un discount de 15% tuturor produselor din
-- categoria „Cizme” (UPDATE cu subcerere în WHERE).
UPDATE produse
SET discount = 15
WHERE id_categorie = (SELECT id_categorie FROM categorii WHERE denumire = 'Cizme');

-- Cerința 29: S-a primit o livrare de la furnizor. Actualizați stocul
-- mărimilor existente și adăugați mărimile noi (MERGE).
MERGE INTO stocuri s
USING (
    SELECT 2 AS id_produs, 41 AS marime, 6 AS cantitate FROM dual UNION ALL  -- mărime existentă, stoc 0
    SELECT 2,              43,           3              FROM dual UNION ALL  -- mărime nouă
    SELECT 7,              43,           4              FROM dual            -- mărime existentă, stoc 0
) livrare
ON (s.id_produs = livrare.id_produs AND s.marime = livrare.marime)
WHEN MATCHED THEN
    UPDATE SET s.cantitate = s.cantitate + livrare.cantitate
WHEN NOT MATCHED THEN
    INSERT (id_produs, marime, cantitate)
    VALUES (livrare.id_produs, livrare.marime, livrare.cantitate);

COMMIT;

-- Cerința 30: Ștergeți comenzile anulate, verificați efectul, apoi
-- anulați ștergerea (DELETE, SAVEPOINT, ROLLBACK TO SAVEPOINT).
SAVEPOINT inainte_de_stergere;

-- Detaliile comenzilor se șterg automat (ON DELETE CASCADE)
DELETE FROM comenzi WHERE status = 'ANULATA';

SELECT COUNT(*) AS comenzi_dupa_stergere FROM comenzi;

ROLLBACK TO SAVEPOINT inainte_de_stergere;

SELECT COUNT(*) AS comenzi_dupa_rollback FROM comenzi;
