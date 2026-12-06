-- =====================================================================
--  02_inserare_date.sql
--  Date de test. Datele calendaristice sunt relative la SYSDATE,
--  ca cerințele de tip „ultimele 30 de zile” să dea rezultate oricând.
-- =====================================================================

-- CATEGORII (INSERT ALL: mai multe rânduri într-o singură instrucțiune)
INSERT ALL
    INTO categorii VALUES (1, 'Sport')
    INTO categorii VALUES (2, 'Ghete')
    INTO categorii VALUES (3, 'Pantofi eleganti')
    INTO categorii VALUES (4, 'Sandale')
    INTO categorii VALUES (5, 'Cizme')
    INTO categorii VALUES (6, 'Papuci de casa')   -- categorie fără produse
SELECT * FROM dual;

-- FURNIZORI
INSERT INTO furnizori VALUES (1, 'Sport Distribution SRL', '0213001001', 'contact@sportdistribution.ro', 'Bucuresti');
INSERT INTO furnizori VALUES (2, 'Leather Craft SRL',      '0264002002', 'office@leathercraft.ro',       'Cluj-Napoca');
INSERT INTO furnizori VALUES (3, 'Euro Shoes Import SRL',  '0256003003', 'sales@euroshoes.ro',           'Timisoara');
INSERT INTO furnizori VALUES (4, 'Comfort Step SRL',       '0232004004', NULL,                           'Iasi');

-- PRODUSE (id, denumire, brand, gen, pret, categorie, furnizor, data_adaugare)
INSERT INTO produse VALUES (1,  'Air Run 270',            'Nike',        'U', 549.99, 1, 1, SYSDATE - 400);
INSERT INTO produse VALUES (2,  'Ultraboost Light',       'Adidas',      'U', 799.00, 1, 1, SYSDATE - 380);
INSERT INTO produse VALUES (3,  'Suede Classic',          'Puma',        'U', 349.90, 1, 1, SYSDATE - 360);
INSERT INTO produse VALUES (4,  'Go Walk 7',              'Skechers',    'F', 299.00, 1, 3, SYSDATE - 300);
INSERT INTO produse VALUES (5,  'Premium 6 Inch Boot',    'Timberland',  'M', 999.00, 2, 3, SYSDATE - 350);
INSERT INTO produse VALUES (6,  'Ghete piele Montana',    'Montana',     'M', 459.00, 2, 2, SYSDATE - 330);
INSERT INTO produse VALUES (7,  'Desert Boot',            'Clarks',      'M', 649.00, 2, 3, SYSDATE - 200);
INSERT INTO produse VALUES (8,  'Oxford Classic',         'Montana',     'M', 529.00, 3, 2, SYSDATE - 310);
INSERT INTO produse VALUES (9,  'Pantofi stiletto Aria',  'Aria',        'F', 389.00, 3, 2, SYSDATE - 290);
INSERT INTO produse VALUES (10, 'Derby Nero',             'Geox',        'M', 579.00, 3, 3, SYSDATE - 250);
INSERT INTO produse VALUES (11, 'Sandale Vara',           'Aria',        'F', 159.90, 4, 2, SYSDATE - 270);
INSERT INTO produse VALUES (12, 'Cozmo Sandal',           'Ecco',        'F', 429.00, 4, 3, SYSDATE - 150);
INSERT INTO produse VALUES (13, 'Cizme Elegance',         'Aria',        'F', 689.00, 5, 2, SYSDATE - 280);
INSERT INTO produse VALUES (14, 'Cizme Winter Pro',       'Ecco',        'F', 899.00, 5, 3, SYSDATE - 120);
INSERT INTO produse VALUES (15, 'Slip-On Comfort',        'Skechers',    'U', 249.00, 1, 4, SYSDATE - 30);

-- STOCURI (id_produs, marime, cantitate)
INSERT INTO stocuri VALUES (1, 40, 5);
INSERT INTO stocuri VALUES (1, 41, 8);
INSERT INTO stocuri VALUES (1, 42, 10);
INSERT INTO stocuri VALUES (1, 43, 6);
INSERT INTO stocuri VALUES (1, 44, 2);
INSERT INTO stocuri VALUES (2, 39, 3);
INSERT INTO stocuri VALUES (2, 40, 4);
INSERT INTO stocuri VALUES (2, 41, 0);
INSERT INTO stocuri VALUES (2, 42, 7);
INSERT INTO stocuri VALUES (3, 38, 6);
INSERT INTO stocuri VALUES (3, 39, 6);
INSERT INTO stocuri VALUES (3, 40, 5);
INSERT INTO stocuri VALUES (3, 41, 4);
INSERT INTO stocuri VALUES (4, 36, 4);
INSERT INTO stocuri VALUES (4, 37, 9);
INSERT INTO stocuri VALUES (4, 38, 7);
INSERT INTO stocuri VALUES (4, 39, 3);
INSERT INTO stocuri VALUES (5, 42, 2);
INSERT INTO stocuri VALUES (5, 43, 3);
INSERT INTO stocuri VALUES (5, 44, 1);
INSERT INTO stocuri VALUES (6, 41, 5);
INSERT INTO stocuri VALUES (6, 42, 4);
INSERT INTO stocuri VALUES (6, 43, 3);
INSERT INTO stocuri VALUES (7, 41, 2);
INSERT INTO stocuri VALUES (7, 42, 3);
INSERT INTO stocuri VALUES (7, 43, 0);
INSERT INTO stocuri VALUES (8, 41, 4);
INSERT INTO stocuri VALUES (8, 42, 5);
INSERT INTO stocuri VALUES (8, 43, 2);
INSERT INTO stocuri VALUES (9, 36, 3);
INSERT INTO stocuri VALUES (9, 37, 5);
INSERT INTO stocuri VALUES (9, 38, 4);
INSERT INTO stocuri VALUES (10, 42, 3);
INSERT INTO stocuri VALUES (10, 43, 4);
INSERT INTO stocuri VALUES (10, 44, 2);
INSERT INTO stocuri VALUES (11, 36, 10);
INSERT INTO stocuri VALUES (11, 37, 12);
INSERT INTO stocuri VALUES (11, 38, 8);
INSERT INTO stocuri VALUES (11, 39, 5);
INSERT INTO stocuri VALUES (12, 37, 4);
INSERT INTO stocuri VALUES (12, 38, 3);
INSERT INTO stocuri VALUES (13, 37, 2);
INSERT INTO stocuri VALUES (13, 38, 3);
INSERT INTO stocuri VALUES (13, 39, 1);
INSERT INTO stocuri VALUES (14, 37, 1);
INSERT INTO stocuri VALUES (14, 38, 2);
INSERT INTO stocuri VALUES (15, 40, 0);
INSERT INTO stocuri VALUES (15, 41, 0);
INSERT INTO stocuri VALUES (15, 42, 0);

-- ANGAJATI (id, nume, prenume, functie, salariu, data_angajare, id_manager)
INSERT INTO angajati VALUES (1, 'Popescu',    'Andrei', 'Director',         9500, SYSDATE - 2500, NULL);
INSERT INTO angajati VALUES (2, 'Ionescu',    'Maria',  'Manager vanzari',  7200, SYSDATE - 1800, 1);
INSERT INTO angajati VALUES (3, 'Dumitrescu', 'Radu',   'Manager depozit',  6800, SYSDATE - 1700, 1);
INSERT INTO angajati VALUES (4, 'Stan',       'Elena',  'Vanzator',         4200, SYSDATE - 900,  2);
INSERT INTO angajati VALUES (5, 'Georgescu',  'Mihai',  'Vanzator',         4100, SYSDATE - 600,  2);
INSERT INTO angajati VALUES (6, 'Marin',      'Ioana',  'Vanzator',         3900, SYSDATE - 200,  2);
INSERT INTO angajati VALUES (7, 'Constantin', 'Vlad',   'Gestionar',        4300, SYSDATE - 1000, 3);
INSERT INTO angajati VALUES (8, 'Tudor',      'Ana',    'Gestionar',        3800, SYSDATE - 150,  3);

-- CLIENTI (id, nume, prenume, email, telefon, oras, data_inregistrare)
INSERT INTO clienti VALUES (1,  'Vasile',  'Ioana',    'ioana.vasile@email.com',    '0722111001', 'Bucuresti',   SYSDATE - 700);
INSERT INTO clienti VALUES (2,  'Matei',   'Andrei',   'andrei.matei@email.com',    '0722111002', 'Cluj-Napoca', SYSDATE - 650);
INSERT INTO clienti VALUES (3,  'Popa',    'Elena',    'elena.popa@email.com',      NULL,         'Iasi',        SYSDATE - 600);
INSERT INTO clienti VALUES (4,  'Radu',    'Cristian', 'cristian.radu@email.com',   '0722111004', 'Bucuresti',   SYSDATE - 500);
INSERT INTO clienti VALUES (5,  'Nistor',  'Alina',    'alina.nistor@email.com',    '0722111005', 'Timisoara',   SYSDATE - 420);
INSERT INTO clienti VALUES (6,  'Lungu',   'Mihai',    'mihai.lungu@email.com',     '0722111006', 'Brasov',      SYSDATE - 300);
INSERT INTO clienti VALUES (7,  'Enache',  'Diana',    'diana.enache@email.com',    NULL,         'Constanta',   SYSDATE - 250);
INSERT INTO clienti VALUES (8,  'Barbu',   'Paul',     'paul.barbu@email.com',      '0722111008', 'Bucuresti',   SYSDATE - 180);
INSERT INTO clienti VALUES (9,  'Dobre',   'Laura',    'laura.dobre@email.com',     '0722111009', 'Cluj-Napoca', SYSDATE - 90);
-- Clientul 10 nu are comenzi (folosit în cerința 15)
INSERT INTO clienti VALUES (10, 'Florea',  'Sorin',    'sorin.florea@email.com',    '0722111010', 'Iasi',        SYSDATE - 20);

-- COMENZI (id, client, angajat, data_comanda, status, total = calculat mai jos)
INSERT INTO comenzi VALUES (1,  1, 4, SYSDATE - 320, 'LIVRATA',   0);
INSERT INTO comenzi VALUES (2,  2, 5, SYSDATE - 290, 'LIVRATA',   0);
INSERT INTO comenzi VALUES (3,  1, 4, SYSDATE - 250, 'LIVRATA',   0);
INSERT INTO comenzi VALUES (4,  3, 6, SYSDATE - 200, 'ANULATA',   0);
INSERT INTO comenzi VALUES (5,  4, 4, SYSDATE - 180, 'LIVRATA',   0);
INSERT INTO comenzi VALUES (6,  5, 5, SYSDATE - 150, 'LIVRATA',   0);
INSERT INTO comenzi VALUES (7,  2, 4, SYSDATE - 120, 'LIVRATA',   0);
INSERT INTO comenzi VALUES (8,  6, 6, SYSDATE - 95,  'LIVRATA',   0);
INSERT INTO comenzi VALUES (9,  7, 5, SYSDATE - 70,  'LIVRATA',   0);
INSERT INTO comenzi VALUES (10, 1, 6, SYSDATE - 45,  'EXPEDIATA', 0);
INSERT INTO comenzi VALUES (11, 8, 4, SYSDATE - 30,  'LIVRATA',   0);
INSERT INTO comenzi VALUES (12, 4, 5, SYSDATE - 20,  'EXPEDIATA', 0);
INSERT INTO comenzi VALUES (13, 9, 6, SYSDATE - 10,  'NOUA',      0);
INSERT INTO comenzi VALUES (14, 5, 4, SYSDATE - 5,   'NOUA',      0);
INSERT INTO comenzi VALUES (15, 2, 5, SYSDATE - 2,   'NOUA',      0);

-- DETALII_COMANDA (id_comanda, id_produs, marime, cantitate, pret_unitar)
INSERT INTO detalii_comanda VALUES (1,  1,  42, 1, 549.99);
INSERT INTO detalii_comanda VALUES (1,  11, 37, 1, 159.90);
INSERT INTO detalii_comanda VALUES (2,  5,  43, 1, 999.00);
INSERT INTO detalii_comanda VALUES (3,  9,  37, 1, 389.00);
INSERT INTO detalii_comanda VALUES (3,  13, 38, 1, 689.00);
INSERT INTO detalii_comanda VALUES (4,  2,  40, 1, 799.00);
INSERT INTO detalii_comanda VALUES (5,  8,  42, 1, 529.00);
INSERT INTO detalii_comanda VALUES (5,  10, 43, 1, 579.00);
INSERT INTO detalii_comanda VALUES (6,  4,  37, 2, 299.00);
INSERT INTO detalii_comanda VALUES (7,  3,  40, 1, 349.90);
INSERT INTO detalii_comanda VALUES (7,  6,  42, 1, 459.00);
INSERT INTO detalii_comanda VALUES (8,  14, 38, 1, 899.00);
INSERT INTO detalii_comanda VALUES (9,  11, 38, 2, 159.90);
INSERT INTO detalii_comanda VALUES (9,  12, 37, 1, 429.00);
INSERT INTO detalii_comanda VALUES (10, 2,  42, 1, 799.00);
INSERT INTO detalii_comanda VALUES (10, 1,  41, 1, 549.99);
INSERT INTO detalii_comanda VALUES (11, 7,  42, 1, 649.00);
INSERT INTO detalii_comanda VALUES (12, 5,  44, 1, 999.00);
INSERT INTO detalii_comanda VALUES (12, 3,  41, 1, 349.90);
INSERT INTO detalii_comanda VALUES (13, 4,  38, 1, 299.00);
INSERT INTO detalii_comanda VALUES (14, 9,  36, 1, 389.00);
INSERT INTO detalii_comanda VALUES (14, 11, 36, 1, 159.90);
INSERT INTO detalii_comanda VALUES (15, 1,  43, 2, 549.99);

-- Totalul fiecărei comenzi = suma (cantitate * preț) din detalii (UPDATE cu subcerere corelată)
UPDATE comenzi c
SET total = (SELECT SUM(d.cantitate * d.pret_unitar)
             FROM detalii_comanda d
             WHERE d.id_comanda = c.id_comanda);

COMMIT;
