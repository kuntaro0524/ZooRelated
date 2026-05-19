#!/bin/bash
export OUTD=/user/target/Auto/2025A/BL32XU_250714_Hirata/CPS1006-01/scan00/2d/TEST00/
#SBATCH -D $OUTD
#SBATCH -o $OUTD/test_o.log
#SBATCH -e $OUTD/test_j.log
#SBATCH -c 100
source /user/target/app/dials/dials-dev20250721/dials_env.sh
/user/target/app/cheetah-eiger-zmq/eiger-zmq/bin/cheetah.local ../2d_master.h5 --nproc=100 > $OUTD/cheetah.log
