import sys
from collections import Counter

import orjson
import pynvim

temp_path = sys.argv[1]
top_n = int(sys.argv[2])

keys = []

with open(temp_path, "rb") as f:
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
most_common_key = []
count = []

for i, (key, count) in enumerate(counts.most_common(top_n), start=1):
    print(f"{i}番目に多いキー: {key}（{count}回）\n")
