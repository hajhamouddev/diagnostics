import pathlib
import sqlite3
import sys


def connect(db_path: str) -> sqlite3.Connection:
    return sqlite3.connect(db_path)


def init_db(db_path: str) -> None:
    schema = (pathlib.Path(__file__).parent / "schema.sql").read_text(encoding="utf-8")
    with connect(db_path) as conn:
        conn.executescript(schema)
        conn.execute("INSERT INTO orders (id, customer) VALUES (1, 'Nadia')")
        conn.execute("INSERT INTO order_items (order_id, sku) VALUES (1, 'LH-101')")
        conn.execute("INSERT INTO order_items (order_id, sku) VALUES (1, 'LH-102')")


def delete_order(db_path: str, order_id: int) -> tuple[int, int]:
    with connect(db_path) as conn:
        conn.execute("DELETE FROM orders WHERE id = ?", (order_id,))
        orders_left = conn.execute("SELECT COUNT(*) FROM orders").fetchone()[0]
        items_left = conn.execute("SELECT COUNT(*) FROM order_items").fetchone()[0]
    return orders_left, items_left


if __name__ == "__main__":
    path = sys.argv[1]
    init_db(path)
    orders_left, items_left = delete_order(path, 1)
    print(f"orders={orders_left} items={items_left}")
