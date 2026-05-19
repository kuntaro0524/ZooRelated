#!/usr/bin/env bash
set -euo pipefail

LISTFILE="${1:-}"
if [ -z "$LISTFILE" ] || [ ! -f "$LISTFILE" ]; then
  echo "ERROR: listfile not found: $LISTFILE" >&2
  exit 1
fi

TASK_ID="${SLURM_ARRAY_TASK_ID:-}"
if [ -z "$TASK_ID" ]; then
  echo "ERROR: SLURM_ARRAY_TASK_ID is not set (run via sbatch --array)" >&2
  exit 1
fi

DIRECTORY="$(sed -n "${TASK_ID}p" "$LISTFILE")"
if [ -z "$DIRECTORY" ]; then
  echo "ERROR: No directory at line $TASK_ID in $LISTFILE" >&2
  exit 1
fi
if [ ! -d "$DIRECTORY" ]; then
  echo "ERROR: directory not found: $DIRECTORY" >&2
  exit 1
fi

# 競合・再投入対策
if ls "$DIRECTORY"/report*html >/dev/null 2>&1; then
  echo "SKIP: report exists: $DIRECTORY"
  exit 0
fi

echo "HOST: $(hostname)"
echo "DIR : $DIRECTORY"

# --- module load を各ノードで有効化 ---
# 環境によって module コマンドが非対話シェルで無いことがあるので初期化を試す
if ! command -v module >/dev/null 2>&1; then
  # よくある module 初期化パス（環境に応じて追加/変更）
  [ -f /etc/profile.d/modules.sh ] && source /etc/profile.d/modules.sh
  [ -f /usr/share/Modules/init/bash ] && source /usr/share/Modules/init/bash
fi

# module が使えるならロード（使えない環境でも落とさず続行するなら || true でもOK）
if command -v module >/dev/null 2>&1; then
  module purge || true
  module load dials/3-23-0
else
  echo "WARN: module command not available on this node" >&2
fi

# --- 実行 ---
export SCRIPT_PATH=/opt/dials/dials-v3-23-0/modules/yamtbx/yamtbx/dataproc/myspotfinder/command_line/
SCRIPT="$SCRIPT_PATH/make_html_report.py"

ls $SCRIPT

yamtbx.python "$SCRIPT" mode=zoo "$DIRECTORY"

echo "DONE: $DIRECTORY"


