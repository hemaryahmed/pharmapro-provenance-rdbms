import tkinter as tk
from tkinter import ttk, messagebox
import os
import oracledb

# Database settings are read from environment variables.
# Set DB_USER, DB_PASS and DB_DSN before running, or edit the defaults below.
DB_USER = os.getenv("DB_USER", "your_username")
DB_PASS = os.getenv("DB_PASS", "your_password")
DB_DSN  = os.getenv("DB_DSN", "localhost:1521/XEPDB1")


def get_conn():
    try:
        return oracledb.connect(user=DB_USER, password=DB_PASS, dsn=DB_DSN)
    except Exception as e:
        messagebox.showerror("DB Connection Failed", str(e))
        return None

def fetch_all(query, params=None):
    conn = get_conn()
    if not conn:
        return []
    try:
        cur = conn.cursor()
        cur.execute(query, params or {})
        rows = cur.fetchall()
        return rows
    except Exception as e:
        messagebox.showerror("Query Error", str(e))
        return []
    finally:
        try:
            conn.close()
        except:
            pass

def execute(query, params=None):
    conn = get_conn()
    if not conn:
        return False
    try:
        cur = conn.cursor()
        cur.execute(query, params or {})
        conn.commit()
        return True
    except Exception as e:
        messagebox.showerror("DB Error", str(e))
        return False
    finally:
        try:
            conn.close()
        except:
            pass


# GUI App

class PharmacyGUI(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("PharmaPro — Pharmacy DB GUI (CSE464)")
        self.geometry("1050x650")

        self.style = ttk.Style(self)
        self.style.theme_use("clam")

        # Top header
        header = ttk.Frame(self, padding=10)
        header.pack(fill="x")

        ttk.Label(header, text="PharmaPro", font=("Segoe UI", 18, "bold")).pack(side="left")
        ttk.Label(header, text="Customer • Medicine • Orders • Payments • Audit", font=("Segoe UI", 10)).pack(side="left", padx=12)

        # Tabs
        self.tabs = ttk.Notebook(self)
        self.tabs.pack(fill="both", expand=True, padx=10, pady=10)

        self.tab_medicine = ttk.Frame(self.tabs, padding=10)
        self.tab_orders   = ttk.Frame(self.tabs, padding=10)
        self.tab_payments = ttk.Frame(self.tabs, padding=10)
        self.tab_audit    = ttk.Frame(self.tabs, padding=10)

        self.tabs.add(self.tab_medicine, text="💊 Medicines")
        self.tabs.add(self.tab_orders,   text="🧾 Orders")
        self.tabs.add(self.tab_payments, text="💳 Payments")
        self.tabs.add(self.tab_audit,    text="🕵️ Audit Logs")

        self.build_medicine_tab()
        self.build_orders_tab()
        self.build_payments_tab()
        self.build_audit_tab()


    # MEDICINE TAB

    def build_medicine_tab(self):
        top = ttk.Frame(self.tab_medicine)
        top.pack(fill="x")

        ttk.Button(top, text="Refresh Medicines", command=self.refresh_medicines).pack(side="left")

        # Update price box
        upd = ttk.LabelFrame(top, text="Update Price (triggers audit)", padding=8)
        upd.pack(side="right")

        ttk.Label(upd, text="Medicine ID").grid(row=0, column=0, padx=6, pady=4)
        self.med_id_var = tk.StringVar()
        ttk.Entry(upd, textvariable=self.med_id_var, width=10).grid(row=0, column=1, padx=6, pady=4)

        ttk.Label(upd, text="New Price").grid(row=0, column=2, padx=6, pady=4)
        self.med_price_var = tk.StringVar()
        ttk.Entry(upd, textvariable=self.med_price_var, width=10).grid(row=0, column=3, padx=6, pady=4)

        ttk.Button(upd, text="Update", command=self.update_price).grid(row=0, column=4, padx=6, pady=4)

        # table
        self.med_tree = ttk.Treeview(self.tab_medicine, columns=("id","name","company","price","expiry"), show="headings")
        for c, w in [("id",90),("name",220),("company",160),("price",90),("expiry",130)]:
            self.med_tree.heading(c, text=c.upper())
            self.med_tree.column(c, width=w)
        self.med_tree.pack(fill="both", expand=True, pady=10)

        self.refresh_medicines()

    def refresh_medicines(self):
        self.med_tree.delete(*self.med_tree.get_children())
        rows = fetch_all("SELECT medicine_id, medicine_name, company, price, TO_CHAR(expiry_date,'YYYY-MM-DD') FROM medicine ORDER BY medicine_id")
        for r in rows:
            self.med_tree.insert("", "end", values=r)

    def update_price(self):
        try:
            mid = int(self.med_id_var.get().strip())
            price = float(self.med_price_var.get().strip())
        except:
            messagebox.showwarning("Input", "Enter valid Medicine ID and Price.")
            return

        ok = execute("UPDATE medicine SET price = :p WHERE medicine_id = :id", {"p": price, "id": mid})
        if ok:
            messagebox.showinfo("Done", "Price updated. Audit trigger should log it.")
            self.refresh_medicines()

    # ORDERS TAB

    def build_orders_tab(self):
        top = ttk.Frame(self.tab_orders)
        top.pack(fill="x")

        ttk.Button(top, text="Refresh Orders", command=self.refresh_orders).pack(side="left")

        create = ttk.LabelFrame(top, text="Create Order (simple)", padding=8)
        create.pack(side="right")

        self.order_id_var = tk.StringVar()
        self.order_cust_var = tk.StringVar()

        ttk.Label(create, text="Order ID").grid(row=0, column=0, padx=6, pady=4)
        ttk.Entry(create, textvariable=self.order_id_var, width=10).grid(row=0, column=1, padx=6, pady=4)

        ttk.Label(create, text="Customer ID").grid(row=0, column=2, padx=6, pady=4)
        ttk.Entry(create, textvariable=self.order_cust_var, width=10).grid(row=0, column=3, padx=6, pady=4)

        ttk.Button(create, text="Create", command=self.create_order).grid(row=0, column=4, padx=6, pady=4)

        self.order_tree = ttk.Treeview(self.tab_orders, columns=("id","date","status","cust"), show="headings")
        for c, w in [("id",90),("date",160),("status",120),("cust",120)]:
            self.order_tree.heading(c, text=c.upper())
            self.order_tree.column(c, width=w)
        self.order_tree.pack(fill="both", expand=True, pady=10)

        self.refresh_orders()

    def refresh_orders(self):
        self.order_tree.delete(*self.order_tree.get_children())
        rows = fetch_all("SELECT order_id, TO_CHAR(order_date,'YYYY-MM-DD HH24:MI'), status, customer_id_pk FROM orders ORDER BY order_id")
        for r in rows:
            self.order_tree.insert("", "end", values=r)

    def create_order(self):
        try:
            oid = int(self.order_id_var.get().strip())
            cid = int(self.order_cust_var.get().strip())
        except:
            messagebox.showwarning("Input", "Enter valid Order ID and Customer ID.")
            return

        ok = execute(
            "INSERT INTO orders(order_id, order_date, status, customer_id_pk) VALUES (:oid, SYSDATE, 'PENDING', :cid)",
            {"oid": oid, "cid": cid}
        )
        if ok:
            messagebox.showinfo("Done", "Order created. Audit trigger should log INSERT.")
            self.refresh_orders()

    # PAYMENTS TAB
    def build_payments_tab(self):
        top = ttk.Frame(self.tab_payments)
        top.pack(fill="x")

        ttk.Button(top, text="Refresh Payments", command=self.refresh_payments).pack(side="left")

        addp = ttk.LabelFrame(top, text="Add Payment", padding=8)
        addp.pack(side="right")

        self.pay_id = tk.StringVar()
        self.pay_order = tk.StringVar()
        self.pay_amount = tk.StringVar()
        self.pay_method = tk.StringVar(value="CASH")

        ttk.Label(addp, text="Payment ID").grid(row=0, column=0, padx=6, pady=4)
        ttk.Entry(addp, textvariable=self.pay_id, width=10).grid(row=0, column=1, padx=6, pady=4)

        ttk.Label(addp, text="Order ID").grid(row=0, column=2, padx=6, pady=4)
        ttk.Entry(addp, textvariable=self.pay_order, width=10).grid(row=0, column=3, padx=6, pady=4)

        ttk.Label(addp, text="Amount").grid(row=0, column=4, padx=6, pady=4)
        ttk.Entry(addp, textvariable=self.pay_amount, width=10).grid(row=0, column=5, padx=6, pady=4)

        ttk.Label(addp, text="Method").grid(row=0, column=6, padx=6, pady=4)
        ttk.Combobox(addp, textvariable=self.pay_method, values=["CASH","BKASH","NAGAD","CARD"], width=8, state="readonly").grid(row=0, column=7, padx=6, pady=4)

        ttk.Button(addp, text="Add", command=self.add_payment).grid(row=0, column=8, padx=6, pady=4)

        self.pay_tree = ttk.Treeview(self.tab_payments, columns=("pid","oid","amount","date","method"), show="headings")
        for c, w in [("pid",100),("oid",100),("amount",120),("date",180),("method",120)]:
            self.pay_tree.heading(c, text=c.upper())
            self.pay_tree.column(c, width=w)
        self.pay_tree.pack(fill="both", expand=True, pady=10)

        self.refresh_payments()

    def refresh_payments(self):
        self.pay_tree.delete(*self.pay_tree.get_children())
        rows = fetch_all("SELECT payment_id, order_id, amount, TO_CHAR(payment_date,'YYYY-MM-DD HH24:MI'), method FROM payments ORDER BY payment_id")
        for r in rows:
            self.pay_tree.insert("", "end", values=r)

    def add_payment(self):
        try:
            pid = int(self.pay_id.get().strip())
            oid = int(self.pay_order.get().strip())
            amt = float(self.pay_amount.get().strip())
            method = self.pay_method.get().strip()
        except:
            messagebox.showwarning("Input", "Enter valid payment fields.")
            return

        ok = execute(
            "INSERT INTO payments(payment_id, order_id, amount, payment_date, method) VALUES (:pid, :oid, :amt, SYSDATE, :m)",
            {"pid": pid, "oid": oid, "amt": amt, "m": method}
        )
        if ok:
            messagebox.showinfo("Done", "Payment added.")
            self.refresh_payments()

    # AUDIT TAB

    def build_audit_tab(self):
        top = ttk.Frame(self.tab_audit)
        top.pack(fill="x")

        ttk.Button(top, text="Show Medicine Audit", command=self.show_med_audit).pack(side="left", padx=6)
        ttk.Button(top, text="Show Orders Audit", command=self.show_order_audit).pack(side="left", padx=6)

        self.audit_tree = ttk.Treeview(self.tab_audit, columns=("c1","c2","c3","c4","c5","c6","c7"), show="headings")
        for c in self.audit_tree["columns"]:
            self.audit_tree.heading(c, text=c.upper())
            self.audit_tree.column(c, width=140)
        self.audit_tree.pack(fill="both", expand=True, pady=10)

    def _fill_audit(self, headers, rows):
        self.audit_tree.delete(*self.audit_tree.get_children())
        self.audit_tree["columns"] = tuple([f"c{i+1}" for i in range(len(headers))])
        for i, h in enumerate(headers):
            cid = f"c{i+1}"
            self.audit_tree.heading(cid, text=h)
            self.audit_tree.column(cid, width=150)
        for r in rows:
            self.audit_tree.insert("", "end", values=r)

    def show_med_audit(self):
        rows = fetch_all(
            "SELECT audit_id, medicine_id, operation_type, old_price, new_price, performed_by, TO_CHAR(operation_time,'YYYY-MM-DD HH24:MI') "
            "FROM audit_medicine ORDER BY audit_id"
        )
        self._fill_audit(
            ["audit_id","medicine_id","op","old_price","new_price","user","time"],
            rows
        )

    def show_order_audit(self):
        rows = fetch_all(
            "SELECT audit_id, order_id, operation_type, old_status, new_status, performed_by, TO_CHAR(operation_time,'YYYY-MM-DD HH24:MI') "
            "FROM audit_orders ORDER BY audit_id"
        )
        self._fill_audit(
            ["audit_id","order_id","op","old_status","new_status","user","time"],
            rows
        )


if __name__ == "__main__":
    app = PharmacyGUI()
    app.mainloop()
