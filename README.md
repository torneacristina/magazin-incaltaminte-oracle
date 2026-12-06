# Bază de date pentru gestiunea unui magazin de încălțăminte

![Oracle CI](https://github.com/USERUL_TAU/magazin-incaltaminte-oracle/actions/workflows/ci.yml/badge.svg)

Proiect de baze de date în **Oracle SQL și PL/SQL**: o schemă relațională pentru un magazin de încălțăminte și **55 de cerințe** rezolvate. Cerințele acoperă interogări, joncțiuni, subcereri, funcții analitice și ierarhice, DDL/DML, cursori, colecții, excepții, funcții, proceduri, triggeri și pachete.

**Tehnologii:** Oracle Database 23ai Free · SQL · PL/SQL · Docker · VS Code (Oracle SQL Developer Extension) · GitHub Actions

## Structura proiectului

```
magazin-incaltaminte-oracle/
├── sql/
│   ├── 01_creare_tabele.sql     # tabele, constrângeri, secvență
│   ├── 02_inserare_date.sql     # date de test
│   ├── 03_cerinte_sql.sql       # 30 de cerințe SQL
│   └── 04_cerinte_plsql.sql     # 25 de cerințe PL/SQL
├── docker-compose.yml           # Oracle Database în Docker
└── .github/workflows/ci.yml     # rulează automat toate scripturile la fiecare push
```

## Schema bazei de date

```
CATEGORII ──< PRODUSE >── FURNIZORI
                 │
                 └──< STOCURI ──< DETALII_COMANDA >── COMENZI >── CLIENTI
                                                         │
                                          ANGAJATI ──<───┘
                                          (id_manager → ANGAJATI)

A ──< B  =  un rând din A are mai multe rânduri în B
```

| Tabelă | Descriere |
|---|---|
| `CATEGORII` | Tipuri de încălțăminte: sport, ghete, sandale etc. |
| `FURNIZORI` | Firmele de la care se aprovizionează magazinul |
| `PRODUSE` | Modele de încălțăminte: brand, gen, preț, discount |
| `STOCURI` | Numărul de perechi pe fiecare mărime (cheie primară compusă) |
| `ANGAJATI` | Personalul, cu auto-referință pentru manager |
| `CLIENTI` | Clienții magazinului |
| `COMENZI` | Comenzile, cu status: NOUA, EXPEDIATA, LIVRATA, ANULATA |
| `DETALII_COMANDA` | Produsele și mărimile din fiecare comandă |

Constrângeri folosite: `PRIMARY KEY` (simple și compuse), `FOREIGN KEY` (inclusiv compuse și `ON DELETE CASCADE`), `UNIQUE`, `NOT NULL`, `CHECK`, `DEFAULT`.

## Ce acoperă cerințele

| Script | Concepte |
|---|---|
| **03 – SQL** | `WHERE`, `LIKE`, `BETWEEN`, `IN`, funcții single-row (`NVL`, `DECODE`, `CASE`, `TO_CHAR`, `MONTHS_BETWEEN`, `ADD_MONTHS`), `INNER` / `LEFT` / self join, `JOIN ... USING`, `GROUP BY`, `HAVING`, `ROLLUP`, subcereri (single-row, corelate, `EXISTS`, `NOT IN`, `ALL`), `WITH`, `FETCH FIRST`, `UNION` / `INTERSECT` / `MINUS`, `RANK`, `SUM OVER`, `LAG`, `CONNECT BY PRIOR`, vederi, indecși, `ALTER TABLE`, `INSERT ... SELECT`, `UPDATE`, `MERGE`, `DELETE`, `SAVEPOINT`, `ROLLBACK` |
| **04 – PL/SQL** | `%TYPE`, `%ROWTYPE`, `IF`/`ELSIF`, `CASE`, buclele `LOOP` / `WHILE` / `FOR`, cursori impliciți (`SQL%ROWCOUNT`) și expliciți, cursori cu parametri, `FOR UPDATE` / `WHERE CURRENT OF`, tablouri asociative, tablouri imbricate, `VARRAY`, `BULK COLLECT`, `FORALL`, excepții predefinite și proprii, `PRAGMA EXCEPTION_INIT`, `RAISE_APPLICATION_ERROR`, funcții, proceduri cu parametri `IN`/`OUT`/`DEFAULT`, triggeri la nivel de rând și de instrucțiune (`:OLD`/`:NEW`, `WHEN`, `INSERTING`/`UPDATING`/`DELETING`), pachet cu subprograme supraîncărcate și private |

Exemplu de logică de business: când se adaugă un produs într-o comandă, un trigger verifică stocul mărimii, completează prețul după discount, scade stocul și actualizează totalul comenzii. Dacă stocul nu ajunge, operația este respinsă cu eroarea `ORA-20001`, tratată în pachetul `PKG_MAGAZIN`.

## Rulare locală

**Ai nevoie de:** Docker Desktop, VS Code cu extensia **Oracle SQL Developer Extension for VS Code**.

1. Pornește baza de date (prima pornire descarcă imaginea, ~1 GB):
   ```bash
   docker compose up -d
   ```
   Așteaptă până când `docker ps` arată containerul `oracle_db` ca `(healthy)`.

2. În VS Code, deschide extensia SQL Developer din bara laterală și creează o conexiune nouă:

   | Câmp | Valoare |
   |---|---|
   | Username | `magazin` |
   | Password | `magazin123` |
   | Hostname | `localhost` |
   | Port | `1521` |
   | Type | Service Name |
   | Service name | `FREEPDB1` |

3. Deschide scripturile din folderul `sql/`, **în ordine (01 → 04)**, și rulează fiecare cu **Run Script** (`F5`). Scriptul 01 șterge și recreează toate obiectele, așa că proiectul poate fi reluat oricând de la zero.

Alternativ, fără extensie, din PowerShell:
```powershell
Get-Content sql\01_creare_tabele.sql | docker exec -i oracle_db sqlplus -s magazin/magazin123@FREEPDB1
```
(la fel pentru 02, 03 și 04)

## Integrare continuă

La fiecare `push`, GitHub Actions pornește un Oracle Database curat și rulează cele 4 scripturi în ordine. Orice eroare SQL oprește pipeline-ul. La final, verifică în dicționarul de date (`USER_OBJECTS`) că toate funcțiile, procedurile, triggerii și pachetele sunt `VALID`.
