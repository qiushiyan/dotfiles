#!/usr/bin/env python3
"""What an Obelisk index lost: compare-index.py <old obelisk.sqlite> <new obelisk.sqlite>

Prints rows of the old index that the new one lacks (exit 1 when there are any),
then what it added and what it changed the visibility of. Reads both, writes neither.
"""
import sqlite3
import sys

KEYS = {"sessions": "id", "messages": "uuid", "tool_calls": "id", "tool_results": "tool_use_id", "memories": "id"}

if len(sys.argv) != 3:
    sys.exit(__doc__)
db = sqlite3.connect(f"file:{sys.argv[2]}?mode=ro", uri=True)
db.execute("ATTACH ? AS old", (f"file:{sys.argv[1]}?mode=ro",))
lost = 0
for table, key in KEYS.items():
    gone, added = (db.execute(f"SELECT COUNT(*) FROM {a}.{table} WHERE {key} NOT IN (SELECT {key} FROM {b}.{table} WHERE {key} IS NOT NULL)").fetchone()[0]
                   for a, b in (("old", "main"), ("main", "old")))
    lost += gone
    print(f"{table:<14}lost {gone:<8}added {added}")
for row in db.execute("""SELECT n.source, COALESCE(o.visibility,'visible') || ' -> ' || COALESCE(n.visibility,'visible'), COUNT(*)
    FROM main.messages n JOIN old.messages o USING (uuid)
    WHERE COALESCE(n.visibility,'visible') <> COALESCE(o.visibility,'visible') GROUP BY 1, 2"""):
    print("visibility    ", *row)
sys.exit(1 if lost else 0)
