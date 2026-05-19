#!/bin/sh
# 2 dmin values should be evaluated.
# Merging process will be applied to datasets with better thresholds
# of completeness/redundancy.
# When a "wrongly" shorter dmin(higher resolution) is set here, 
# completeness value becomes very low for bad datasets and this 
# process does not reach to merging/scaling stages.
dmin_start_1=0.78

# dmin for CC calculation
# this should be set for each dmin values
# Very simple calculation (modify 'cc_margin' if you need)
# cc_dmin = dmin_start + cc_margin
cc_dmin=2.0

# Minimum normal/anomalous completeness
# Normal completeness
min_cmpl=95.0
# Anomalous completeness
min_acmpl=1

# Minimum anomalous redundancy
min_aredun=1.0

# Maximum number of cluster
max_clusters=10

# Memory disk
use_ramdisk=true

# Number of cores
nproc=24

kamo.auto_multi_merge   filtering.choice=cell filtering.cell_iqr_scale=2.5   csv="/user/target/Auto/2025A/BL32XU_250722_Hirata/_kamoproc/merge_5MGy/all_5MGy.csv" workdir=/user/target/Auto/2025A/BL32XU_250722_Hirata/_kamoproc/merge_5MGy/ prefix=merge_ccc_${dmin_start_1}S_   cell_method=reindex   reject_method=framecc+lpstats   rejection.lpstats.stats=em.b+bfactor   merge.max_clusters=${max_clusters}   xscale.reference=bmin   merge.d_min_start=$dmin_start_1   merge.clustering=cc   merge.cc_clustering.d_min=${cc_dmin}   merge.cc_clustering.min_cmpl=$min_cmpl   merge.cc_clustering.min_acmpl=$min_acmpl   merge.cc_clustering.min_aredun=$min_aredun   xscale.degrees_per_batch=1.0   batch.engine=sge   merge.batch.engine=slurm   merge.batch.par_run=merging   merge.nproc=$nproc   merge.batch.nproc_each=$nproc   xscale.use_tmpdir_if_available=${use_ramdisk}   batch.sge_pe_name=all &
