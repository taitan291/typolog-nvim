import sys
from collections import Counter

import orjson
import pynvim

backup_path = sys.argv[1]
socket_path = sys.argv[2]
nvim = pynvim.attach("socket", path=socket_path)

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
    nvim.out_write("キーの記録がまだありません\n")
    sys.exit()

most_common_key, count = counts.most_common(1)[0]
string = "一番多いキー:" + str(most_common_key) + "（" + str(count) + "回）"
nvim.out_write(string + "\n")
