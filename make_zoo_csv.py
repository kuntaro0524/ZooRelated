#!/usr/bin/env python3
"""ZOOの測定用CSVを、既存のCSVと同じ条件で作る。

使い方（実験ディレクトリで実行、またはその場所を --dir で指定）:
  make_zoo_csv.py TLN0206-13:16 TLN0207:0211

指定の書き方:
  TLN0207          1パック（ピン1〜16）
  TLN0207:0211     連続するパック
  TLN0206-13       1ピン
  TLN0206-13:16    同じパックの連続するピン

既存のファイルは上書きしない。DBは作らない（ZOOを実行すると作られる）。
"""
import argparse
import csv
import datetime as dt
import re
import sys
from pathlib import Path

SPEC = re.compile(r"([A-Z]{3})(\d{4})(?:-(\d{1,2}))?(?::(\d+))?$")


def expand(spec):
    m = SPEC.match(spec)
    if not m:
        sys.exit(f"指定を読めません: {spec}")
    code, puck, pin, end = m.groups()
    puck = int(puck)
    if pin:
        first, last = int(pin), int(end or pin)
        if not 1 <= first <= last <= 16:
            sys.exit(f"ピン番号は1〜16で、小さい順に指定します: {spec}")
        return [(f"{code}{puck:04d}", p) for p in range(first, last + 1)]
    last = int(end or puck)
    if last < puck:
        sys.exit(f"パック番号は小さい順に指定します: {spec}")
    return [(f"{code}{n:04d}", p) for n in range(puck, last + 1) for p in range(1, 17)]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("specs", nargs="+", help="測るパック・ピン（並べた順に測定）")
    ap.add_argument("--dir", type=Path, default=Path("."), help="実験ディレクトリ")
    ap.add_argument("--template", type=Path, help="条件の元にするCSV（省略時は更新が最も新しいZOOPREP*.csv）")
    ap.add_argument("--min-per-pin", type=float, default=9.2, help="所要時間の見積り（分/ピン）")
    args = ap.parse_args()

    template = args.template
    if template is None:
        found = sorted(args.dir.glob("ZOOPREP*.csv"), key=lambda p: p.stat().st_mtime)
        if not found:
            sys.exit(f"ZOOPREP*.csvがありません: {args.dir.resolve()}")
        template = found[-1]
    with open(template, newline="") as f:
        header, *rows = [r for r in csv.reader(f) if r]
    ipuck, ipin = header.index("puckid"), header.index("pinid")

    conditions = {tuple(v for i, v in enumerate(r) if i not in (ipuck, ipin)) for r in rows}
    if len(conditions) != 1:
        sys.exit(f"{template} の条件が行ごとに違います。--template で条件が1種類のCSVを指定してください。")

    pins = [p for s in args.specs for p in expand(s)]
    if len(set(pins)) != len(pins):
        sys.exit("同じピンが重複して指定されています。")

    number = 1
    for p in args.dir.glob("ZOOPREP*.csv"):
        m = re.match(r"ZOOPREP(\d*)\.csv$", p.name)
        if m:
            number = max(number, int(m.group(1) or 1) + 1)
    out = args.dir / f"ZOOPREP{number}.csv"

    with open(out, "x", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        for puck, pin in pins:
            row = list(rows[0])
            row[ipuck], row[ipin] = puck, str(pin)
            w.writerow(row)

    c = dict(zip(header, rows[0]))
    minutes = len(pins) * args.min_per_pin
    print(f"条件の元 : {template}")
    print(f"作成     : {out.resolve()}")
    print(f"試料     : {c.get('sample_name')}  波長 {c.get('wavelength')}  線量 {c.get('dose_ds')} MGy")
    print(f"ピン     : {len(pins)}  ({pins[0][0]}-{pins[0][1]:02d} 〜 {pins[-1][0]}-{pins[-1][1]:02d})")
    end = dt.datetime.now() + dt.timedelta(minutes=minutes)
    print(f"所要見積 : {minutes / 60:.1f} 時間（今すぐ開始すると {end:%m-%d %H:%M} 終了）")


if __name__ == "__main__":
    main()
