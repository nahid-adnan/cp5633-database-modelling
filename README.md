# CP5633 Database Modelling

**CP5633 — Database Modelling | JCU (James Cook University)**\
Student: B M Nahid Hasan Adnan

A portfolio of my CP5633 assessments: **Assessment 1**, the final database modelling assignment, and **Assessment 2**, Practicals 1–6. It runs from first ERDs and many-to-many bridges, through normalisation, to a 27-table schema whose business rules are enforced and tested in MySQL.

| Folder | Assessment |
|--------|------------|
| `assessment-1-twrn-wildlife-rescue/` | Assessment 1: DB Modelling Assignment (TWRN) |
| `assessment-2-practicals/` | Assessment 2: Practicals 1–6, one folder each |

![TWRN final ERD](assessment-1-twrn-wildlife-rescue/twrn_erd.png)

## Assessment 1 — Tropical Wildlife Rescue & Release Network (TWRN)

A wildlife rescue network runs several care centres. Members of the public report injured animals, rescue officers bring them in, and carers, vets and enclosures look after them until they are released, transferred or kept in permanent care. The network needs one database that answers questions like: which centre is this animal in today, which enclosure, who treated it with what, and where was it seen after release?

The model has 27 entities and 34 relationships in Crow's Foot notation. Rules that an ERD cannot show are added as `CHECK` constraints and triggers, then tested against invalid data.

| File | Description |
|------|-------------|
| `twrn_final_report.pdf` | Submitted report: how to read the ERD, scope decisions, hierarchies considered, the full ERD on A3 and seven enlarged parts, assumptions and business rules |
| `CP5633_TWRN_Final_Model.mwb` | MySQL Workbench model (schema `twrn`, diagrams "TWRN Final ERD" and "Assumptions and rules") |
| `sql/01_schema.sql` | Schema forward-engineered from the model: 27 tables, primary and foreign keys |
| `sql/02_constraints_and_triggers.sql` | 20 `CHECK` constraints, a `fn_centre_on()` function and 5 triggers for cross-table rules |
| `sql/03_test_data.sql` | 131 rows of fictional test data built around the sample reports in the brief |
| `erd/` | ERD exports as vector PDFs: whole diagram, diagram in parts, assumptions and rules |

### Design decisions

| Decision | Why |
|----------|-----|
| `RELEASED_EPISODE` as a subtype of `CARE_EPISODE` (shared key, 1 to 0..1) | Only released animals have a release location, an authorising employee and tracking devices |
| No employee subtypes (carer, vet, rescue officer) | A role is recorded per centre assignment and can change; an IS-A subtype is permanent |
| "Current centre", episode status and report totals are not stored | They are derived by query from dated records, so they can never go stale |
| `CENTRE_TRANSFER` uses role names `From_Centre_ID` / `To_Centre_ID` | It is the only table that references `CENTRE` twice |
| Cross-table rules as triggers, not `CHECK` | A MySQL `CHECK` can only read its own row. Placement overlap and "release requires a Released outcome" need other tables |
| `fn_centre_on(episode, date)` | Finds the centre holding an animal on any date from its transfer history, so placements can be checked against it |

### Reproduce it

Needs MySQL Server 8.0. `01_schema.sql` drops and recreates the `twrn` schema, so run it on a test server.

```
mysql -u root -p < assessment-1-twrn-wildlife-rescue/sql/01_schema.sql
mysql -u root -p < assessment-1-twrn-wildlife-rescue/sql/02_constraints_and_triggers.sql
mysql -u root -p < assessment-1-twrn-wildlife-rescue/sql/03_test_data.sql
```

The test data loads through the triggers, so every row already satisfies the rules. Invalid rows are rejected:

```
INSERT INTO RELEASED_EPISODE VALUES ('CE260043', 'Beach', 'E017', NULL);
-- ERROR 1644 (45000): R4: release details require Episode_Outcome = Released

INSERT INTO EQUIPMENT_ISSUE VALUES ('EQ0156', 'E042', '2026-03-20', NULL, NULL);
-- ERROR 1644 (45000): R10: equipment is still issued

INSERT INTO CENTRE_TRANSFER VALUES ('CE260045', '2026-08-25', 'C02', 'C02', 'x', NULL);
-- ERROR 3819 (HY000): Check constraint 'ck_transfer_two_centres' is violated.
```

## Assessment 2 — Practicals 1–6

Six practicals in `assessment-2-practicals/`, one folder each. Assessment 2 also included an SQL Practical Test, which is not part of this repo.

### Practical 1 — First ERDs in MySQL Workbench

Entities, attributes, primary keys and one-to-many relationships.

| File | Description |
|------|-------------|
| `prac1_company_erd.mwb` | Two diagrams: a company with divisions, departments, employees, dependants and employment history; and employees assigned to projects |

### Practical 2 — Creating ERDs

Modelling two scenarios from a written brief, with bridge entities for the many-to-many relationships.

| File | Description |
|------|-------------|
| `prac2_sport_and_invoicing.mwb` | Exercise 3, junior sport teams: players, coaches, emergency contacts and coaching assignments. Exercise 4, invoicing: sales reps across regions, customers, invoices, invoice lines, products and suppliers |

### Practical 3 — ERD Further Practice

Two more scenarios, with composite keys and optional relationships.

| File | Description |
|------|-------------|
| `prac3_fishing_and_airport.mwb` | Exercise 1, fishing festival: fishers, fish types and catches. Exercise 2, airport: airlines, plane types, planes, pilots and pilot qualifications |

### Practical 4 — Building a Database (MedClinic)

Forward engineering a model into a working MySQL database.

| File | Description |
|------|-------------|
| `prac4_medclinic.mwb` | Clinic patients and staff sharing one address table, with date-ranged address history (composite key includes `date_address_from`) |
| `prac4_medclinic_schema.sql` | Schema dump of the forward-engineered `nahid_db` database |

### Practical 5 — Building a Database (FACT Library)

Building the FACT library database and importing data from CSV files.

| File | Description |
|------|-------------|
| `prac5_fact_library.mwb` | Library model: authors, books, the `writes` bridge, patrons and checkouts |
| `prac5_fact_full_db.sql` | Full dump of the `fact` database, structure and data (178 rows) |

### Practical 6 — Normalisation

Taking a single student table from 1NF to 3NF.

| File | Description |
|------|-------------|
| `prac6_normalisation.pdf` | Dependency analysis, partial and transitive dependencies, and the step-by-step decomposition to 3NF |
| `prac6_normalised_erd.mwb` | Resulting 3NF model: `STUDENT`, `MAJOR`, `DEPARTMENT`, `ADVISOR`, `OFFICE`, `CLASS` |

## Key Concepts Covered

- Entity relationship modelling in Crow's Foot notation
- Primary, foreign, composite and surrogate keys
- Identifying (strong) and non-identifying (weak) relationships
- Resolving many-to-many relationships with bridge entities
- Supertype and subtype hierarchies
- Normalisation: 1NF, 2NF, 3NF, partial and transitive dependencies
- Forward engineering ERDs into MySQL schemas
- Data integrity with `CHECK` constraints, stored functions and triggers
- Loading data with SQL dumps and CSV imports

## How to Open

- `.mwb` files open in [MySQL Workbench](https://dev.mysql.com/downloads/workbench/) 8.0 (File → Open Model).
- `.sql` files run in MySQL Workbench or the `mysql` command line on MySQL Server 8.0.
- PDFs open directly on GitHub.

## Scope

- Practicals 1–3 are models only. They were not forward-engineered, so they have no SQL.
- All people, addresses and phone numbers in the test data are fictional.
- The assignment brief, lecture slides and data supplied by the subject are not included. They belong to JCU.
- Practicals 7–9 practised SQL queries on databases supplied by the subject, in preparation for Assessment 2's SQL Practical Test. Neither is included.

## About

Both assessments were completed as part of CP5633 — Database Modelling at James Cook University (Trimester 3, 2026).

Check out my other projects: [github.com/nahid-adnan](https://github.com/nahid-adnan)
