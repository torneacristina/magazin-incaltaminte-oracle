-- =====================================================================
--  04_cerinte_plsql.sql
--  Cerințe PL/SQL: blocuri anonime, structuri de control, cursori,
--  colecții, excepții, funcții, proceduri, triggeri și pachete.
--  Se rulează după 01, 02 și 03 (folosește coloana DISCOUNT din cerința 26).
-- =====================================================================

SET SERVEROUTPUT ON


-- =====================================================================
--  PARTEA I – Blocuri anonime, variabile și structuri de control
-- =====================================================================

-- Cerința 1: Citiți într-un bloc anonim denumirea, prețul și discountul
-- produsului 14 (variabile %TYPE) și afișați prețul final după reducere.
DECLARE
    v_denumire   produse.denumire%TYPE;
    v_pret       produse.pret%TYPE;
    v_discount   produse.discount%TYPE;
    v_pret_final NUMBER(8, 2);
BEGIN
    SELECT denumire, pret, discount
    INTO v_denumire, v_pret, v_discount
    FROM produse
    WHERE id_produs = 14;

    v_pret_final := v_pret * (1 - v_discount / 100);

    DBMS_OUTPUT.PUT_LINE('Produs: ' || v_denumire);
    DBMS_OUTPUT.PUT_LINE('Pret initial: ' || v_pret || ' lei, discount: ' || v_discount || '%');
    DBMS_OUTPUT.PUT_LINE('Pret final: ' || TO_CHAR(v_pret_final, 'FM99990.00') || ' lei');
END;
/

-- Cerința 2: Încărcați datele clientului 1 într-o variabilă %ROWTYPE și
-- încadrați-l într-o categorie după valoarea comenzilor (IF – ELSIF – ELSE):
-- VIP (>= 2500 lei), Fidel (>= 1000 lei), Ocazional (are comenzi), Nou.
DECLARE
    r_client     clienti%ROWTYPE;
    v_nr_comenzi NUMBER;
    v_valoare    NUMBER;
    v_categorie  VARCHAR2(20);
BEGIN
    SELECT * INTO r_client FROM clienti WHERE id_client = 1;

    SELECT COUNT(*), NVL(SUM(total), 0)
    INTO v_nr_comenzi, v_valoare
    FROM comenzi
    WHERE id_client = r_client.id_client
      AND status <> 'ANULATA';

    IF v_valoare >= 2500 THEN
        v_categorie := 'VIP';
    ELSIF v_valoare >= 1000 THEN
        v_categorie := 'Fidel';
    ELSIF v_nr_comenzi > 0 THEN
        v_categorie := 'Ocazional';
    ELSE
        v_categorie := 'Nou';
    END IF;

    DBMS_OUTPUT.PUT_LINE('Client: ' || r_client.nume || ' ' || r_client.prenume || ' (' || r_client.oras || ')');
    DBMS_OUTPUT.PUT_LINE('Comenzi: ' || v_nr_comenzi || ', valoare: ' || v_valoare || ' lei');
    DBMS_OUTPUT.PUT_LINE('Categorie: ' || v_categorie);
END;
/

-- Cerința 3: Folosiți cele trei tipuri de bucle:
--   a) FOR – afișați stocul produsului 1 pentru mărimile 39–45;
--   b) WHILE – câte perechi din produsul 11 se pot cumpăra cu 1000 de lei;
--   c) LOOP cu EXIT WHEN – în câte luni se epuizează stocul produsului 11,
--      dacă se vând 8 perechi pe lună.
DECLARE
    v_stoc           stocuri.cantitate%TYPE;
    v_pret           produse.pret%TYPE;
    v_buget          NUMBER := 1000;
    v_perechi        PLS_INTEGER := 0;
    v_stoc_ramas     NUMBER;
    v_luni           PLS_INTEGER := 0;
    c_vanzari_lunare CONSTANT PLS_INTEGER := 8;
BEGIN
    DBMS_OUTPUT.PUT_LINE('a) Stoc Air Run 270 pe marimi:');
    FOR m IN 39 .. 45 LOOP
        BEGIN
            SELECT cantitate INTO v_stoc
            FROM stocuri
            WHERE id_produs = 1 AND marime = m;
            DBMS_OUTPUT.PUT_LINE('   marimea ' || m || ': ' || v_stoc || ' perechi');
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                DBMS_OUTPUT.PUT_LINE('   marimea ' || m || ': nu se produce');
        END;
    END LOOP;

    SELECT pret INTO v_pret FROM produse WHERE id_produs = 11;
    WHILE v_buget >= v_pret LOOP
        v_buget   := v_buget - v_pret;
        v_perechi := v_perechi + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('b) Cu 1000 lei se pot cumpara ' || v_perechi
        || ' perechi (raman ' || v_buget || ' lei)');

    SELECT SUM(cantitate) INTO v_stoc_ramas FROM stocuri WHERE id_produs = 11;
    LOOP
        EXIT WHEN v_stoc_ramas <= 0;
        v_stoc_ramas := v_stoc_ramas - c_vanzari_lunare;
        v_luni := v_luni + 1;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('c) Stocul produsului 11 se epuizeaza in ' || v_luni || ' luni');
END;
/

-- Cerința 4: Măriți salariile în funcție de funcție (Vanzator +10%,
-- Gestionar +8%, Director 0%, restul +5%) folosind CASE. Afișați câți
-- angajați au fost modificați (SQL%ROWCOUNT), apoi anulați modificările.
DECLARE
    v_procent NUMBER;
BEGIN
    FOR r IN (SELECT DISTINCT functie FROM angajati ORDER BY functie) LOOP
        v_procent := CASE r.functie
                         WHEN 'Vanzator'  THEN 10
                         WHEN 'Gestionar' THEN 8
                         WHEN 'Director'  THEN 0
                         ELSE 5
                     END;

        UPDATE angajati
        SET salariu = salariu * (1 + v_procent / 100)
        WHERE functie = r.functie;

        DBMS_OUTPUT.PUT_LINE(RPAD(r.functie, 18) || '+' || v_procent || '%  ('
            || SQL%ROWCOUNT || ' angajati)');
    END LOOP;

    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('Simulare: modificarile au fost anulate cu ROLLBACK.');
END;
/


-- =====================================================================
--  PARTEA II – Cursori
-- =====================================================================

-- Cerința 5: Afișați top 5 cele mai vândute produse folosind un cursor
-- explicit (OPEN, FETCH, CLOSE, %NOTFOUND, %ROWCOUNT).
DECLARE
    CURSOR c_top IS
        SELECT p.denumire, p.brand, SUM(d.cantitate) AS perechi
        FROM detalii_comanda d
        JOIN produse p  ON p.id_produs  = d.id_produs
        JOIN comenzi co ON co.id_comanda = d.id_comanda
        WHERE co.status <> 'ANULATA'
        GROUP BY p.denumire, p.brand
        ORDER BY perechi DESC, p.denumire;
    r_top c_top%ROWTYPE;
BEGIN
    OPEN c_top;
    LOOP
        FETCH c_top INTO r_top;
        EXIT WHEN c_top%NOTFOUND OR c_top%ROWCOUNT > 5;
        DBMS_OUTPUT.PUT_LINE(c_top%ROWCOUNT || '. ' || r_top.denumire
            || ' (' || r_top.brand || ') - ' || r_top.perechi || ' perechi');
    END LOOP;
    CLOSE c_top;
END;
/

-- Cerința 6: Pentru fiecare categorie afișați produsele sale, de la cel mai
-- scump la cel mai ieftin (cursor cu parametru în interiorul unui cursor FOR).
DECLARE
    CURSOR c_categorii IS
        SELECT id_categorie, denumire FROM categorii ORDER BY denumire;

    CURSOR c_produse (p_id_categorie categorii.id_categorie%TYPE) IS
        SELECT denumire, pret
        FROM produse
        WHERE id_categorie = p_id_categorie
        ORDER BY pret DESC;

    v_are_produse BOOLEAN;
BEGIN
    FOR cat IN c_categorii LOOP
        DBMS_OUTPUT.PUT_LINE('== ' || UPPER(cat.denumire));
        v_are_produse := FALSE;
        FOR prod IN c_produse(cat.id_categorie) LOOP
            v_are_produse := TRUE;
            DBMS_OUTPUT.PUT_LINE('   - ' || prod.denumire || ' (' || prod.pret || ' lei)');
        END LOOP;
        IF NOT v_are_produse THEN
            DBMS_OUTPUT.PUT_LINE('   (nu exista produse)');
        END IF;
    END LOOP;
END;
/

-- Cerința 7: Acordați un discount de 10% produselor care au peste 20 de
-- perechi în stoc și nu au deja discount (cursor FOR UPDATE + WHERE CURRENT OF).
DECLARE
    CURSOR c_stoc_mare IS
        SELECT p.id_produs, p.denumire
        FROM produse p
        WHERE p.discount = 0
          AND (SELECT NVL(SUM(s.cantitate), 0)
               FROM stocuri s
               WHERE s.id_produs = p.id_produs) > 20
        FOR UPDATE OF p.discount;
BEGIN
    FOR r IN c_stoc_mare LOOP
        UPDATE produse SET discount = 10 WHERE CURRENT OF c_stoc_mare;
        DBMS_OUTPUT.PUT_LINE('Discount 10% acordat: ' || r.denumire);
    END LOOP;
    COMMIT;
END;
/


-- =====================================================================
--  PARTEA III – Colecții
-- =====================================================================

-- Cerința 8: Calculați valoarea vânzărilor pe fiecare oraș într-un tablou
-- asociativ indexat după numele orașului (INDEX BY VARCHAR2) și parcurgeți-l
-- cu FIRST / NEXT.
DECLARE
    TYPE t_vanzari_oras IS TABLE OF NUMBER INDEX BY VARCHAR2(50);
    v_vanzari t_vanzari_oras;
    v_oras    VARCHAR2(50);
BEGIN
    FOR r IN (SELECT cl.oras, co.total
              FROM comenzi co
              JOIN clienti cl ON cl.id_client = co.id_client
              WHERE co.status <> 'ANULATA') LOOP
        IF v_vanzari.EXISTS(r.oras) THEN
            v_vanzari(r.oras) := v_vanzari(r.oras) + r.total;
        ELSE
            v_vanzari(r.oras) := r.total;
        END IF;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Vanzari in ' || v_vanzari.COUNT || ' orase:');
    v_oras := v_vanzari.FIRST;
    WHILE v_oras IS NOT NULL LOOP
        DBMS_OUTPUT.PUT_LINE('   ' || RPAD(v_oras, 14) || TO_CHAR(v_vanzari(v_oras), '99990.00') || ' lei');
        v_oras := v_vanzari.NEXT(v_oras);
    END LOOP;
END;
/

-- Cerința 9: Încărcați produsele brandului „Aria” în tablouri imbricate
-- (BULK COLLECT) și scumpiți-le cu 5% printr-o singură operație FORALL.
-- Afișați prețurile vechi și noi, apoi anulați modificarea.
DECLARE
    TYPE t_id_lista   IS TABLE OF produse.id_produs%TYPE;
    TYPE t_pret_lista IS TABLE OF produse.pret%TYPE;
    v_id   t_id_lista;
    v_pret t_pret_lista;
BEGIN
    SELECT id_produs, pret
    BULK COLLECT INTO v_id, v_pret
    FROM produse
    WHERE brand = 'Aria'
    ORDER BY id_produs;

    FORALL i IN v_id.FIRST .. v_id.LAST
        UPDATE produse SET pret = ROUND(pret * 1.05, 2) WHERE id_produs = v_id(i);

    DBMS_OUTPUT.PUT_LINE('Produse Aria actualizate: ' || SQL%ROWCOUNT);
    FOR i IN 1 .. v_id.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('   produsul ' || v_id(i) || ': ' || v_pret(i)
            || ' -> ' || ROUND(v_pret(i) * 1.05, 2) || ' lei');
    END LOOP;

    ROLLBACK;
END;
/

-- Cerința 10: Folosind un VARRAY cu mărimile standard 38–45, afișați
-- mărimile în care produsul 1 nu este disponibil.
DECLARE
    TYPE t_marimi IS VARRAY(10) OF NUMBER(3, 1);
    v_marimi_standard t_marimi := t_marimi(38, 39, 40, 41, 42, 43, 44, 45);
    v_exista NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Marimi indisponibile pentru Air Run 270:');
    FOR i IN 1 .. v_marimi_standard.COUNT LOOP
        SELECT COUNT(*) INTO v_exista
        FROM stocuri
        WHERE id_produs = 1 AND marime = v_marimi_standard(i);

        IF v_exista = 0 THEN
            DBMS_OUTPUT.PUT_LINE('   - ' || v_marimi_standard(i));
        END IF;
    END LOOP;
END;
/


-- =====================================================================
--  PARTEA IV – Tratarea excepțiilor
-- =====================================================================

-- Cerința 11: Tratați excepțiile predefinite NO_DATA_FOUND, TOO_MANY_ROWS,
-- ZERO_DIVIDE și DUP_VAL_ON_INDEX, fiecare în propriul subbloc.
DECLARE
    v_nume clienti.nume%TYPE;
    v_zero NUMBER := 0;
    v_rez  NUMBER;
BEGIN
    BEGIN
        SELECT nume INTO v_nume FROM clienti WHERE id_client = 999;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('NO_DATA_FOUND: nu exista clientul cu ID 999');
    END;

    BEGIN
        SELECT nume INTO v_nume FROM clienti WHERE oras = 'Bucuresti';
    EXCEPTION
        WHEN TOO_MANY_ROWS THEN
            DBMS_OUTPUT.PUT_LINE('TOO_MANY_ROWS: exista mai multi clienti in Bucuresti');
    END;

    BEGIN
        v_rez := 100 / v_zero;
    EXCEPTION
        WHEN ZERO_DIVIDE THEN
            DBMS_OUTPUT.PUT_LINE('ZERO_DIVIDE: impartire la zero');
    END;

    BEGIN
        INSERT INTO categorii VALUES (1, 'Categorie duplicat');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('DUP_VAL_ON_INDEX: exista deja o categorie cu ID 1');
    END;
END;
/

-- Cerința 12: a) Asociați eroarea ORA-02292 (înregistrare copil existentă)
-- unei excepții cu nume (PRAGMA EXCEPTION_INIT) și tratați ștergerea unei
-- categorii care are produse; b) definiți și ridicați o excepție proprie;
-- c) ridicați o eroare cu RAISE_APPLICATION_ERROR și afișați SQLCODE/SQLERRM.
DECLARE
    e_are_produse EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_are_produse, -2292);

    e_salariu_prea_mare EXCEPTION;
    v_salariu_nou  angajati.salariu%TYPE := 12000;
    v_sal_director angajati.salariu%TYPE;
BEGIN
    BEGIN
        DELETE FROM categorii WHERE denumire = 'Sport';
    EXCEPTION
        WHEN e_are_produse THEN
            DBMS_OUTPUT.PUT_LINE('a) Categoria Sport nu poate fi stearsa: are produse asociate.');
    END;

    BEGIN
        SELECT salariu INTO v_sal_director FROM angajati WHERE id_manager IS NULL;
        IF v_salariu_nou > v_sal_director THEN
            RAISE e_salariu_prea_mare;
        END IF;
    EXCEPTION
        WHEN e_salariu_prea_mare THEN
            DBMS_OUTPUT.PUT_LINE('b) Salariul ' || v_salariu_nou
                || ' depaseste salariul directorului (' || v_sal_director || ').');
    END;

    BEGIN
        RAISE_APPLICATION_ERROR(-20100, 'Eroare de business personalizata');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('c) Cod: ' || SQLCODE || ', mesaj: ' || SQLERRM);
    END;
END;
/


-- =====================================================================
--  PARTEA V – Funcții și proceduri stocate
-- =====================================================================

-- Cerința 13: Creați funcția F_PRET_FINAL care returnează prețul unui produs
-- după aplicarea discountului. Dacă produsul nu există, ridicați o eroare.
-- Folosiți funcția într-o interogare SQL.
CREATE OR REPLACE FUNCTION f_pret_final (
    p_id_produs IN produse.id_produs%TYPE
) RETURN NUMBER
IS
    v_pret     produse.pret%TYPE;
    v_discount produse.discount%TYPE;
BEGIN
    SELECT pret, NVL(discount, 0)
    INTO v_pret, v_discount
    FROM produse
    WHERE id_produs = p_id_produs;

    RETURN ROUND(v_pret * (1 - v_discount / 100), 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20010, 'Produsul ' || p_id_produs || ' nu exista');
END f_pret_final;
/

SELECT denumire, pret, discount, f_pret_final(id_produs) AS pret_final
FROM produse
WHERE discount > 0
ORDER BY pret_final DESC;

-- Cerința 14: Creați funcția F_VALOARE_CLIENT care returnează valoarea
-- comenzilor unui client cu un anumit status (implicit 'LIVRATA').
-- Apelați-o cu și fără al doilea parametru.
CREATE OR REPLACE FUNCTION f_valoare_client (
    p_id_client IN clienti.id_client%TYPE,
    p_status    IN comenzi.status%TYPE DEFAULT 'LIVRATA'
) RETURN NUMBER
IS
    v_valoare NUMBER;
BEGIN
    SELECT NVL(SUM(total), 0)
    INTO v_valoare
    FROM comenzi
    WHERE id_client = p_id_client
      AND status = p_status;

    RETURN v_valoare;
END f_valoare_client;
/

SELECT nume || ' ' || prenume               AS client,
       f_valoare_client(id_client)          AS valoare_livrata,
       f_valoare_client(id_client, 'NOUA')  AS valoare_in_asteptare
FROM clienti
ORDER BY valoare_livrata DESC;

-- Cerința 15: Creați procedura P_MAJORARE_PRET care modifică prețurile unui
-- brand cu un procent dat (parametri IN) și întoarce numărul de produse
-- modificate (parametru OUT). Procentul trebuie să fie între -50 și 50.
CREATE OR REPLACE PROCEDURE p_majorare_pret (
    p_brand         IN  produse.brand%TYPE,
    p_procent       IN  NUMBER,
    p_nr_modificate OUT NUMBER
)
IS
BEGIN
    IF p_procent NOT BETWEEN -50 AND 50 THEN
        RAISE_APPLICATION_ERROR(-20020, 'Procent invalid: ' || p_procent || '%');
    END IF;

    UPDATE produse
    SET pret = ROUND(pret * (1 + p_procent / 100), 2)
    WHERE UPPER(brand) = UPPER(p_brand);

    p_nr_modificate := SQL%ROWCOUNT;
END p_majorare_pret;
/

DECLARE
    v_nr NUMBER;
BEGIN
    p_majorare_pret('ecco', 10, v_nr);
    DBMS_OUTPUT.PUT_LINE('Produse Ecco scumpite cu 10%: ' || v_nr);
    ROLLBACK;

    BEGIN
        p_majorare_pret('Nike', 80, v_nr);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Apel respins: ' || SQLERRM);
    END;
END;
/

-- Cerința 16: Creați procedura P_RAPORT_STOC care afișează mărimile cu stocul
-- sub un prag dat (implicit 3 perechi) și le marchează pe cele epuizate.
CREATE OR REPLACE PROCEDURE p_raport_stoc (
    p_prag IN NUMBER DEFAULT 3
)
IS
    CURSOR c_stoc_mic IS
        SELECT p.denumire, s.marime, s.cantitate
        FROM stocuri s
        JOIN produse p ON p.id_produs = s.id_produs
        WHERE s.cantitate < p_prag
        ORDER BY s.cantitate, p.denumire, s.marime;
    v_nr PLS_INTEGER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Marimi cu stoc sub ' || p_prag || ' perechi:');
    FOR r IN c_stoc_mic LOOP
        v_nr := v_nr + 1;
        DBMS_OUTPUT.PUT_LINE('   ' || RPAD(r.denumire, 25) || ' marimea ' || r.marime
            || ': ' || r.cantitate
            || CASE WHEN r.cantitate = 0 THEN '  [EPUIZAT]' END);
    END LOOP;

    IF v_nr = 0 THEN
        DBMS_OUTPUT.PUT_LINE('   Nicio alerta de stoc.');
    END IF;
END p_raport_stoc;
/

BEGIN
    p_raport_stoc(2);
END;
/


-- =====================================================================
--  PARTEA VI – Triggeri
-- =====================================================================

-- Tabele folosite de triggeri pentru istoric și jurnalizare
CREATE TABLE istoric_preturi (
    id_istoric     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_produs      NUMBER(6),
    pret_vechi     NUMBER(8, 2),
    pret_nou       NUMBER(8, 2),
    utilizator     VARCHAR2(128) DEFAULT USER,
    data_modificare DATE DEFAULT SYSDATE
);

CREATE TABLE log_operatii (
    id_log     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tabela     VARCHAR2(30),
    operatie   VARCHAR2(10),
    utilizator VARCHAR2(128) DEFAULT USER,
    data_op    TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- Cerința 17: Creați un trigger la nivel de rând care, înainte de adăugarea
-- unui produs într-o comandă, verifică stocul mărimii respective, completează
-- prețul (dacă lipsește) cu prețul final și scade cantitatea din stoc.
CREATE OR REPLACE TRIGGER trg_detalii_stoc
BEFORE INSERT ON detalii_comanda
FOR EACH ROW
DECLARE
    v_stoc stocuri.cantitate%TYPE;
BEGIN
    SELECT cantitate INTO v_stoc
    FROM stocuri
    WHERE id_produs = :NEW.id_produs
      AND marime = :NEW.marime
    FOR UPDATE;

    IF v_stoc < :NEW.cantitate THEN
        RAISE_APPLICATION_ERROR(-20001, 'Stoc insuficient pentru produsul ' || :NEW.id_produs
            || ', marimea ' || :NEW.marime || ' (disponibil: ' || v_stoc || ')');
    END IF;

    IF :NEW.pret_unitar IS NULL THEN
        :NEW.pret_unitar := f_pret_final(:NEW.id_produs);
    END IF;

    UPDATE stocuri
    SET cantitate = cantitate - :NEW.cantitate
    WHERE id_produs = :NEW.id_produs
      AND marime = :NEW.marime;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Produsul ' || :NEW.id_produs
            || ' nu exista in marimea ' || :NEW.marime);
END trg_detalii_stoc;
/

-- Cerința 18: Creați un trigger care, după adăugarea unei linii în comandă,
-- actualizează automat totalul comenzii.
CREATE OR REPLACE TRIGGER trg_detalii_total
AFTER INSERT ON detalii_comanda
FOR EACH ROW
BEGIN
    UPDATE comenzi
    SET total = NVL(total, 0) + :NEW.cantitate * :NEW.pret_unitar
    WHERE id_comanda = :NEW.id_comanda;
END trg_detalii_total;
/

-- Cerința 19: Creați un trigger care păstrează istoricul modificărilor de preț
-- (:OLD și :NEW, clauza WHEN – doar dacă prețul chiar se schimbă).
CREATE OR REPLACE TRIGGER trg_istoric_preturi
AFTER UPDATE OF pret ON produse
FOR EACH ROW
WHEN (NEW.pret <> OLD.pret)
BEGIN
    INSERT INTO istoric_preturi (id_produs, pret_vechi, pret_nou)
    VALUES (:OLD.id_produs, :OLD.pret, :NEW.pret);
END trg_istoric_preturi;
/

-- Cerința 20: Creați un trigger la nivel de instrucțiune care jurnalizează
-- tipul fiecărei operații pe tabela COMENZI (INSERTING / UPDATING / DELETING).
CREATE OR REPLACE TRIGGER trg_log_comenzi
AFTER INSERT OR UPDATE OR DELETE ON comenzi
DECLARE
    v_operatie VARCHAR2(10);
BEGIN
    IF INSERTING THEN
        v_operatie := 'INSERT';
    ELSIF UPDATING THEN
        v_operatie := 'UPDATE';
    ELSE
        v_operatie := 'DELETE';
    END IF;

    INSERT INTO log_operatii (tabela, operatie) VALUES ('COMENZI', v_operatie);
END trg_log_comenzi;
/


-- =====================================================================
--  PARTEA VII – Pachete
-- =====================================================================

-- Cerința 21: Creați pachetul PKG_MAGAZIN pentru gestiunea comenzilor:
--   - excepție publică asociată erorii de stoc insuficient (-20001);
--   - funcția STOC_DISPONIBIL supraîncărcată (pe o mărime / pe toate mărimile);
--   - procedurile PLASEAZA_COMANDA, ADAUGA_PRODUS, ANULEAZA_COMANDA,
--     AFISEAZA_COMANDA;
--   - o funcție privată, vizibilă doar în corpul pachetului.
CREATE OR REPLACE PACKAGE pkg_magazin IS
    e_stoc_insuficient EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_stoc_insuficient, -20001);

    FUNCTION stoc_disponibil (p_id_produs IN NUMBER, p_marime IN NUMBER) RETURN NUMBER;
    FUNCTION stoc_disponibil (p_id_produs IN NUMBER) RETURN NUMBER;

    PROCEDURE plaseaza_comanda (
        p_id_client  IN  comenzi.id_client%TYPE,
        p_id_angajat IN  comenzi.id_angajat%TYPE,
        p_id_comanda OUT comenzi.id_comanda%TYPE
    );

    PROCEDURE adauga_produs (
        p_id_comanda IN NUMBER,
        p_id_produs  IN NUMBER,
        p_marime     IN NUMBER,
        p_cantitate  IN NUMBER DEFAULT 1
    );

    PROCEDURE anuleaza_comanda (p_id_comanda IN NUMBER);

    PROCEDURE afiseaza_comanda (p_id_comanda IN NUMBER);
END pkg_magazin;
/

CREATE OR REPLACE PACKAGE BODY pkg_magazin IS

    -- Funcție privată: nu apare în specificație, deci nu poate fi apelată din afară
    FUNCTION status_comanda (p_id_comanda IN NUMBER) RETURN VARCHAR2 IS
        v_status comenzi.status%TYPE;
    BEGIN
        SELECT status INTO v_status FROM comenzi WHERE id_comanda = p_id_comanda;
        RETURN v_status;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20030, 'Comanda ' || p_id_comanda || ' nu exista');
    END status_comanda;

    FUNCTION stoc_disponibil (p_id_produs IN NUMBER, p_marime IN NUMBER) RETURN NUMBER IS
        v_stoc NUMBER;
    BEGIN
        SELECT NVL(SUM(cantitate), 0) INTO v_stoc
        FROM stocuri
        WHERE id_produs = p_id_produs AND marime = p_marime;
        RETURN v_stoc;
    END stoc_disponibil;

    FUNCTION stoc_disponibil (p_id_produs IN NUMBER) RETURN NUMBER IS
        v_stoc NUMBER;
    BEGIN
        SELECT NVL(SUM(cantitate), 0) INTO v_stoc
        FROM stocuri
        WHERE id_produs = p_id_produs;
        RETURN v_stoc;
    END stoc_disponibil;

    PROCEDURE plaseaza_comanda (
        p_id_client  IN  comenzi.id_client%TYPE,
        p_id_angajat IN  comenzi.id_angajat%TYPE,
        p_id_comanda OUT comenzi.id_comanda%TYPE
    ) IS
        v_exista NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_exista FROM clienti WHERE id_client = p_id_client;
        IF v_exista = 0 THEN
            RAISE_APPLICATION_ERROR(-20031, 'Clientul ' || p_id_client || ' nu exista');
        END IF;

        INSERT INTO comenzi (id_comanda, id_client, id_angajat, data_comanda, status, total)
        VALUES (seq_comenzi.NEXTVAL, p_id_client, p_id_angajat, SYSDATE, 'NOUA', 0)
        RETURNING id_comanda INTO p_id_comanda;
    END plaseaza_comanda;

    PROCEDURE adauga_produs (
        p_id_comanda IN NUMBER,
        p_id_produs  IN NUMBER,
        p_marime     IN NUMBER,
        p_cantitate  IN NUMBER DEFAULT 1
    ) IS
    BEGIN
        IF status_comanda(p_id_comanda) <> 'NOUA' THEN
            RAISE_APPLICATION_ERROR(-20032, 'Se pot adauga produse doar in comenzile noi');
        END IF;

        -- Prețul este completat, iar stocul scăzut, de triggerul TRG_DETALII_STOC
        INSERT INTO detalii_comanda (id_comanda, id_produs, marime, cantitate, pret_unitar)
        VALUES (p_id_comanda, p_id_produs, p_marime, p_cantitate, NULL);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20033, 'Produsul este deja in comanda in aceasta marime');
    END adauga_produs;

    PROCEDURE anuleaza_comanda (p_id_comanda IN NUMBER) IS
    BEGIN
        IF status_comanda(p_id_comanda) NOT IN ('NOUA', 'EXPEDIATA') THEN
            RAISE_APPLICATION_ERROR(-20034, 'Comanda ' || p_id_comanda || ' nu mai poate fi anulata');
        END IF;

        -- Produsele se întorc în stoc
        FOR r IN (SELECT id_produs, marime, cantitate
                  FROM detalii_comanda
                  WHERE id_comanda = p_id_comanda) LOOP
            UPDATE stocuri
            SET cantitate = cantitate + r.cantitate
            WHERE id_produs = r.id_produs AND marime = r.marime;
        END LOOP;

        UPDATE comenzi SET status = 'ANULATA' WHERE id_comanda = p_id_comanda;
    END anuleaza_comanda;

    PROCEDURE afiseaza_comanda (p_id_comanda IN NUMBER) IS
        v_client VARCHAR2(110);
        r_cmd    comenzi%ROWTYPE;
    BEGIN
        SELECT * INTO r_cmd FROM comenzi WHERE id_comanda = p_id_comanda;
        SELECT nume || ' ' || prenume INTO v_client FROM clienti WHERE id_client = r_cmd.id_client;

        DBMS_OUTPUT.PUT_LINE('Comanda ' || r_cmd.id_comanda || ' | client: ' || v_client
            || ' | status: ' || r_cmd.status);
        FOR r IN (SELECT p.denumire, d.marime, d.cantitate, d.pret_unitar
                  FROM detalii_comanda d
                  JOIN produse p ON p.id_produs = d.id_produs
                  WHERE d.id_comanda = p_id_comanda
                  ORDER BY p.denumire) LOOP
            DBMS_OUTPUT.PUT_LINE('   ' || RPAD(r.denumire, 22) || ' marimea ' || r.marime
                || '  ' || r.cantitate || ' x ' || TO_CHAR(r.pret_unitar, 'FM99990.00') || ' lei');
        END LOOP;
        DBMS_OUTPUT.PUT_LINE('   TOTAL: ' || TO_CHAR(r_cmd.total, 'FM99990.00') || ' lei');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Comanda ' || p_id_comanda || ' nu exista');
    END afiseaza_comanda;

END pkg_magazin;
/


-- =====================================================================
--  PARTEA VIII – Testarea completă a logicii de business
-- =====================================================================

-- Cerința 22: Clientul 10 (care nu avea comenzi) plasează o comandă:
-- 2 perechi Air Run 270 mărimea 42 și o pereche Cizme Winter Pro mărimea 38.
-- Încercați apoi să adăugați 5 perechi dintr-o mărime cu stoc 1 și tratați
-- excepția pachetului. Afișați comanda și stocul înainte și după.
DECLARE
    v_id_comanda comenzi.id_comanda%TYPE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Stoc Air Run 270, marimea 42, inainte: ' || pkg_magazin.stoc_disponibil(1, 42));

    pkg_magazin.plaseaza_comanda(p_id_client => 10, p_id_angajat => 6, p_id_comanda => v_id_comanda);
    pkg_magazin.adauga_produs(v_id_comanda, 1, 42, 2);
    pkg_magazin.adauga_produs(v_id_comanda, 14, 38);

    BEGIN
        pkg_magazin.adauga_produs(v_id_comanda, 5, 44, 5);
    EXCEPTION
        WHEN pkg_magazin.e_stoc_insuficient THEN
            -- SQLERRM conține și stiva de apeluri; afișăm doar primul rând
            DBMS_OUTPUT.PUT_LINE('Eroare tratata: ' || REGEXP_SUBSTR(SQLERRM, '^[^' || CHR(10) || ']+'));
    END;

    pkg_magazin.afiseaza_comanda(v_id_comanda);
    DBMS_OUTPUT.PUT_LINE('Stoc Air Run 270, marimea 42, dupa: ' || pkg_magazin.stoc_disponibil(1, 42));
    DBMS_OUTPUT.PUT_LINE('Stoc total Air Run 270: ' || pkg_magazin.stoc_disponibil(1));
    COMMIT;
END;
/

-- Cerința 23: Anulați comanda creată mai sus și verificați că produsele
-- s-au întors în stoc.
DECLARE
    v_id_comanda comenzi.id_comanda%TYPE;
BEGIN
    SELECT MAX(id_comanda) INTO v_id_comanda FROM comenzi WHERE id_client = 10;

    pkg_magazin.anuleaza_comanda(v_id_comanda);
    pkg_magazin.afiseaza_comanda(v_id_comanda);
    DBMS_OUTPUT.PUT_LINE('Stoc Air Run 270, marimea 42, dupa anulare: ' || pkg_magazin.stoc_disponibil(1, 42));
    COMMIT;
END;
/

-- Cerința 24: Scumpiți produsele Aria cu 5% folosind procedura P_MAJORARE_PRET
-- și verificați istoricul de prețuri și jurnalul operațiilor completate de triggeri.
DECLARE
    v_nr NUMBER;
BEGIN
    p_majorare_pret('Aria', 5, v_nr);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Produse Aria modificate: ' || v_nr);
END;
/

SELECT i.id_produs, p.denumire, i.pret_vechi, i.pret_nou,
       TO_CHAR(i.data_modificare, 'DD.MM.YYYY HH24:MI') AS data_modificare
FROM istoric_preturi i
JOIN produse p ON p.id_produs = i.id_produs
ORDER BY i.id_istoric;

SELECT operatie, COUNT(*) AS nr_operatii
FROM log_operatii
WHERE tabela = 'COMENZI'
GROUP BY operatie
ORDER BY operatie;

-- Cerința 25: Afișați din dicționarul de date toate obiectele create în proiect
-- și starea lor (VALID / INVALID).
SELECT object_type, object_name, status
FROM user_objects
WHERE object_type IN ('TABLE', 'VIEW', 'INDEX', 'SEQUENCE', 'FUNCTION',
                      'PROCEDURE', 'PACKAGE', 'PACKAGE BODY', 'TRIGGER')
  AND object_name NOT LIKE 'SYS%'
  AND object_name NOT LIKE 'ISEQ$$%'
ORDER BY object_type, object_name;
