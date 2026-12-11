import os 
import sys
import orjson
from collections import Counter

backup_path = sys.argv[1]

records = []
keys = []

with open(backup_path, "rb") as f:
  for line in f:
    if line.strip():
        continue
    record = orjson.loads(line)

    if record.get("type") == "key":
      keys.append(record.get("key"))

counts = Counter(keys)

most_common_num, count = counts.most_common(1)[0]

print(f"一番多い数字: {most_common_num}（{count}回）")
