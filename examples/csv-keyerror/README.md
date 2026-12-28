# Example: a column that is there and "missing"

`total.py` adds up the `price` column of `orders.csv`. The column is in the file, yet the script says it isn't. All output below is real: run it yourself, or run `./check.sh` to compare it all at once.

```console
$ python3 total.py orders.csv
KeyError: 'price'
```

## 1. Sort the problem

A traceback: logic and runtime.

## 2. Compare causes

| Possible cause | Check | Result |
|---|---|---|
| The header is spelled differently | print the header exactly as Python sees it | `['\ufeffprice', 'item']`: an invisible character in front |
| The file uses another separator | same output | two columns, so the comma is right |
| The script reads the wrong file | same output | right file |

```console
$ python3 -c 'import csv; print(next(csv.reader(open("orders.csv", newline=""))))'
['\ufeffprice', 'item']
```

## 3. Report

- **Cause:** `total.py` line 6. `orders.csv` starts with a UTF-8 byte order mark, which Excel adds when it saves "CSV UTF-8". Python keeps it as part of the first column's name.
- **Proof:** the header above. The same file without the mark gives `30.5`.
- **Fix:**

```diff
-    with open(path, newline="") as f:
+    with open(path, newline="", encoding="utf-8-sig") as f:
```

- **Check:** `python3 total.py orders.csv` prints `30.5`, and a file without the mark still works.

A symptom patch would have been `row.get("price", 0)`: no crash, and a total of 0.
