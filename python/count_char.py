import sys
from collections import Counter

import orjson
import pynvim

nvim = pynvim.attach("socket", path="/tmp/nvim.sock")
backup_path = sys.argv[1]

records = []
keys = []

with open(backup_path, "rb") as f:
    for line in f:
        if not line.strip():
            continue
        record = orjson.loads(line)

        if record.get("type") == "key":
            keys.append(record.get("key"))

counts = Counter(keys)

most_common_num, count = counts.most_common(1)[0]
string = "一番多い数字:" + str(most_common_num) + "（" + str(count) + "回）"
nvim.out_write(string + "\n")
