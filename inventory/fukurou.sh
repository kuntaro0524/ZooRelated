#!/bin/bash
# 例: 自作Libの場所
source /user/target/dials_dev/dials-v3-26-0/dials_env.sh
sbatch -p kuri -N 1 -n 1 -c 64 --job-name=fukurou --wrap="kpython /staff/Common/kunpy-dev/Libs/toiletty/Sara.py"
