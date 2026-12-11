import sys
from collections import Counter

import orjson
import pynvim

backup_path = sys.argv[1]

keys = []

with open(backup_path, "rb") as f:
    for line in f:
        if not line.strip():
            continue
        record = orjson.loads(line)

        if record.get("type") == "key":
            keys.append(record.get("key"))

counts = Counter(keys)

if not counts:
    print("キーの記録がまだありません\n")
    sys.exit()

most_common_key, count = counts.most_common(1)[0]
print(f"一番多いキー: {most_common_key}（{count}回）")
