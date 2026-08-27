#!/bin/bash
#SBATCH --job-name=kamo_cc_random60
#SBATCH --partition=kuri
#SBATCH --cpus-per-task=4
#SBATCH --mem=100G
#SBATCH --output=/user/target/Auto/2026A/BL32XU_260611_Hirata/_kamoproc/merge_kakenhi/merge_ccc_1.10S_tln/kamo_cc_random60-%j.out

set -eu

source /etc/profile.d/modules.sh
module purge
module load ccp4/9.0
module load xds/20250327
module load dials/3-23-0

base_dir=/user/target/Auto/2026A/BL32XU_260611_Hirata/_kamoproc/merge_kakenhi
list_file=$base_dir/formerge_60_random.lst
merge_dir=$base_dir/merge_ccc_1.10S_tln/cc_1.10A_random60

cd "$base_dir"
test -s "$list_file"
if test -e "$merge_dir"; then
  echo "Refusing to overwrite existing workdir: $merge_dir" >&2
  exit 1
fi

/opt/dials/dials-v3-23-0/build/bin/kamo.multi_merge \
  lstin="$list_file" \
  workdir="$merge_dir" \
  anomalous=false \
  d_min=1.10 \
  clustering=cc \
  reject_method=framecc+lpstats \
  rejection.lpstats.stats=em.b+bfactor \
  max_clusters=100 \
  xscale.reference=bmin \
  cc_clustering.d_min=2.0 \
  cc_clustering.min_cmpl=95.0 \
  cc_clustering.min_acmpl=24 \
  cc_clustering.min_aredun=24 \
  cc_clustering.nproc=4 \
  xscale.degrees_per_batch=1.0 \
  xscale.use_tmpdir_if_available=true \
  batch.engine=slurm \
  batch.sge_pe_name=kuri \
  batch.par_run=merging \
  batch.nproc_each=4 \
  nproc=4
