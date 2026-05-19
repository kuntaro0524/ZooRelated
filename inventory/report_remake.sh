#!/bin/bash
#SBATCH -J remake_report
#SBATCH -p kuri
#SBATCH -N 1
#SBATCH -n 1
#SBATCH -c $nproc
#SBATCH -o slurm-%j.out

# 例: 自作Libの場所
source /user/target/dials_dev/dials-v3-26-0/dials_env.sh
export KPATH=/staff/Common/kunpy-dev/Libs/inventory/

kpython $KPATH/submit_remake_reports.py --submit --outdir remake_log --cpus $nproc $PWD
