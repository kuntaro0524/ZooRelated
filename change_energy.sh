#!/bin/bash
# エネルギー（波長）の変更をBSSに指示する。使い方は -h。
#   change_energy.sh 20 [--wait 15] [--tune] [-y]   /   change_energy.sh --check
#   --tune : 波長を変えて、待ち時間（--wait）が終わったあとに、
#            tune_dtheta1_and_colli.sh（dtheta1のtune→コリメータのスキャン）まで続けて行う。
#            -y を付けると、tuneの各ステップも確認なしで進む。
#            波長が変わらなかった（すでにその波長）、中止した、エラーのときは、tuneしない。
# いつもの alias と JunkZoo の環境（~/.kjunkzoo）が要るので、対話的な tcsh で実行する。
HERE=$(cd "$(dirname "$0")" && pwd)
TUNE=0; YES=0; ARGS=()
for a in "$@"; do
  case "$a" in
    --tune) TUNE=1 ;;
    -y|--yes) YES=1; ARGS+=("$a") ;;
    --check|-h|--help) TUNE=0; ARGS+=("$a") ;;   # 読むだけ・使い方表示のときは、tuneしない
    *) ARGS+=("$a") ;;
  esac
done
# --check/-h が付いていたら、--tune があっても tune しない
for a in "${ARGS[@]}"; do case "$a" in --check|-h|--help) TUNE=0 ;; esac; done

tcsh -ic "cd /user/target/JunkZoo; source ~/.kjunkzoo; /oys/xtal/dials/dials-dev20250323/build/bin/junkzoopy /user/target/ZooScripts/change_energy.py ${ARGS[*]}"
RC=$?
if [ "$TUNE" -eq 1 ]; then
  if [ "$RC" -eq 0 ]; then
    echo "[change_energy] 波長の変更と待ち時間が終わりました。続けて調整を行います。"
    if [ "$YES" -eq 1 ]; then exec "$HERE/tune_dtheta1_and_colli.sh" -y; else exec "$HERE/tune_dtheta1_and_colli.sh"; fi
  elif [ "$RC" -eq 10 ]; then
    echo "[change_energy] 波長は変わっていないので、調整はしません（調整だけなら tune_dtheta1_and_colli.sh）。"
  else
    echo "[change_energy] 終了コード $RC のため、調整はしません。"
  fi
fi
exit $RC
