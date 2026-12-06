# PharmaPro: Provenance-Enabled Pharmacy Database

A pharmacy database management system built on **Oracle Database** that automatically
tracks **data provenance**: what changed, who changed it, and when. Every insert, update
and delete on medicines and orders is logged by PL/SQL triggers into audit tables, and a
**Python Tkinter GUI** lets users manage data and view the full change history.

> Course project for **CSE464: Advanced Database Management Systems**, East West University (Fall 2025)

## Screenshots

| Medicines | Orders |
|---|---|
| ![Medicine tab](docs/screenshots/medicine_tab.png) | ![Orders tab](docs/screenshots/orders_tab.png) |

**Audit log:** a price change on medicine 102 (120 → 200), recorded automatically with the user and time:

![Audit tab](docs/screenshots/audit_tab.png)

## Features

- **Automatic provenance tracking:** triggers log every INSERT, UPDATE and DELETE on `Medicine` and `Orders`
- **Old and new values:** audit tables keep the previous and new price or status for each change
- **Who and when:** each audit record stores the database user and a timestamp
- **Tkinter GUI** with four tabs:
  - **Medicines:** view all medicines and update prices
  - **Orders:** view orders and create new ones
  - **Payments:** view and add payments (Cash, bKash, Nagad, Card)
  - **Audit Logs:** view the medicine and order change history
- Sample data included: 10 customers, 10 medicines, 10 orders and 10 payments

## Database Design

![Relational Schema](docs/relational_schema.png)

**Main tables**

| Table | Description |
|---|---|
| `Customer` | Customer details (name, email, phone) |
| `Medicine` | Medicine name, company, price and expiry date |
| `Orders` | Orders placed by customers, with status |
| `Order_Items` | Links orders and medicines (many-to-many) with quantity |
| `Payments` | Payment amount, date and method for each order |

**Audit tables**

| Table | What it records |
|---|---|
| `Audit_Medicine` | Operation type, old price, new price, user, time |
| `Audit_Orders` | Operation type, old status, new status, user, time |

## Provenance Captured

- **Why-provenance:** why a value exists (which operation created it)
- **Where-provenance:** who changed the data and in which table
- **How-provenance:** how a value evolved over time (for example `PENDING → SHIPPED`)

Example query, the price history of one medicine:

```sql
SELECT operation_type, old_price, new_price, performed_by, operation_time
FROM   Audit_Medicine
WHERE  medicine_id = 101
ORDER  BY operation_time;
```

## Tech Stack

- **Database:** Oracle Database (XE), SQL and PL/SQL triggers
- **Language:** Python 3
- **GUI:** Tkinter
- **DB driver:** [python-oracledb](https://oracle.github.io/python-oracledb/)

## Project Structure

```
pharmapro-provenance-rdbms/
├── README.md
├── requirements.txt
├── src/
│   └── gui.py                 # Tkinter GUI application
├── sql/
│   ├── project_setup.sql      # Tables, audit tables, triggers and sample data
│   └── triggers.sql           # Alternative version: one trigger per operation
└── docs/
    ├── Project_Report.pdf     # Full project report
    ├── relational_schema.png
    └── screenshots/
```

## How to Run

**Requirements:** Oracle Database (XE works) and Python 3.

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/pharmapro-provenance-rdbms.git
   cd pharmapro-provenance-rdbms
   ```
2. Run the setup script in SQL\*Plus or SQL Developer. It creates all tables, audit tables,
   triggers and sample data:
   ```sql
   @sql/project_setup.sql
   ```
   `triggers.sql` is an optional alternative with separate triggers for each operation.
   Use either the triggers in `project_setup.sql` or `triggers.sql`, not both.
3. Install the Python dependency:
   ```bash
   pip install -r requirements.txt
   ```
4. Set your database login (Windows):
   ```bash
   set DB_USER=your_username
   set DB_PASS=your_password
   set DB_DSN=localhost:1521/XEPDB1
   ```
   On macOS or Linux, use `export` instead of `set`.
5. Start the GUI:
   ```bash
   python src/gui.py
   ```

## Try It

1. Open the **Medicines** tab and change the price of a medicine.
2. Open **Audit Logs** and click **Show Medicine Audit**. The change appears with the old price,
   new price, your username and the time.

## Report

The full project report, with the schema design, triggers, provenance queries and results:
[Project_Report.pdf](docs/Project_Report.pdf)

## Team

- **Hemary Ahmed**
- **Tasnia Tabassum Azra**
- **Mujahida Nazmoon Naher**

Supervised by **Antu Chowdhury**, Lecturer, Department of CSE, East West University.
