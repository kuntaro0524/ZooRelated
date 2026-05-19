#!/bin/bash
source ~/dials_dev/dials-v3-26-0/dials_env.sh
root_dir=$PWD
kpython $KPATH/submit_remake_reports.py --outdir remake_html_log --submit $PWD
sleep 60
kpython $KPATH/ZooInventory.py -n 128 $root_dir inv_out
kpython $KPATH/Shiikuin.py --root $root_dir --invdir ./inv_out/
kpython $KPATH/Jui.py --root ./inv_out/
