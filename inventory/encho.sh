#!/bin/bash
nproc=64
#SBATCH -J ENCHO
#SBATCH -p kuri
#SBATCH -N 1
#SBATCH -n 1
#SBATCH -c $nproc
#SBATCH -o slurm-%j.out

# 例: 自作Libの場所
source /user/target/dials_dev/dials-v3-26-0/dials_env.sh
export KPATH=/staff/Common/kunpy-dev/Libs/inventory/

# kpython is reffering '/staff/Common/kunpy-dev/' directories.
kpython $KPATH/Encho.py --invdir inv_out/

