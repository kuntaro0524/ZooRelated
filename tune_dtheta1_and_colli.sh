#!/bin/bash
# dtheta1 のtune と コリメータのスキャンを順に行う（PPPP/colli_tune_all.py を呼ぶだけ）。
#   中身: dtheta_tune_peak.py -> prep_scan.py -> colli_scan.py -> finish_scan.py
#   エネルギーは変えない（先に波長を設定しておく）。装置が動く。
#
# 使い方:
#   tune_dtheta1_and_colli.sh        各ステップの前に y/N を聞く（既定）
#   tune_dtheta1_and_colli.sh -y     聞かずに全部実行する
#   tune_dtheta1_and_colli.sh -h     使い方だけ表示（装置は動かない）
# ログ: /staff/bl32xu/Staff/<年度A|B>/<yymmdd>/colli_tune_<時刻>.log
# いつもの alias（yamtbx.python）が要るので、対話的な tcsh で実行する。
exec tcsh -ic "cd /user/target/PPPP; yamtbx.python colli_tune_all.py $*"
