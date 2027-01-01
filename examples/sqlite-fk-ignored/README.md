# Example: `ON DELETE CASCADE` leaves orphan rows in SQLite

`schema.sql` declares `FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE` on `order_items`. Deleting order `1` removes the row from `orders`, yet both rows in `order_items` stay behind without any error. All output below is real: run it yourself, or run `./check.sh` to compare it all at once.

```console
$ rm -f /tmp/orders.db && python3 delete_order.py /tmp/orders.db
orders=0 items=2
```

## 1. Sort the problem

A silent data-integrity fault where a declared cascade does not fire: logic and runtime.

## 2. Compare causes

| Possible cause | Check | Result |
|---|---|---|
| `ON DELETE CASCADE` was dropped when creating the table | query `sqlite_master` for `order_items` | `FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE` is present |
| `DELETE` did not commit or matched no row | count `orders` after `DELETE` | `orders=0` (parent row was deleted) |
| SQLite leaves foreign-key enforcement off unless enabled per connection | run `PRAGMA foreign_keys` on a fresh connection | prints `0` |

```console
$ python3 -c 'import sqlite3; print(sqlite3.connect(":memory:").execute("PRAGMA foreign_keys").fetchone()[0])'
0
```

## 3. Report

- **Cause:** `delete_order.py` line 7. SQLite stores the `FOREIGN KEY ... ON DELETE CASCADE` definition in the schema, but defaults `PRAGMA foreign_keys` to `OFF` on every new connection for backwards compatibility, so cascade enforcement stays disabled on this script's connections until explicitly enabled.
- **Proof:** `sqlite_master` contains the exact `ON DELETE CASCADE` clause, `orders` drops to `0`, and `PRAGMA foreign_keys` returns `0` on the connection.
- **Fix:**

```diff
 def connect(db_path: str) -> sqlite3.Connection:
-    return sqlite3.connect(db_path)
+    conn = sqlite3.connect(db_path)
+    conn.execute("PRAGMA foreign_keys = ON")
+    return conn
```

- **Check:** `rm -f /tmp/fixed.db && python3 delete_order.py /tmp/fixed.db` prints `orders=0 items=0`.

A symptom patch would have added a manual `DELETE FROM order_items WHERE order_id = ?` inside `delete_order()`: every other delete path and every other child table would still leak orphans, and invalid foreign keys on `INSERT` would still succeed.
