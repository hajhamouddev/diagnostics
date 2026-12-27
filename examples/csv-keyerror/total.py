import csv
import sys


def total(path):
    with open(path, newline="") as f:
        return sum(float(row["price"]) for row in csv.DictReader(f))


if __name__ == "__main__":
    print(total(sys.argv[1]))
