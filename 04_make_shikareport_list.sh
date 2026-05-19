#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat << 'EOF'
Usage:
  mkhtml_spotfinder_slurm.sh [options] <ROOT>

Options:
  -l, --list FILE        Write/read target list file (default: <ROOT>/spotfinder_targets.lst)
      --make-list        Create list from ROOT (default action)
      --submit           Submit SLURM array job using the list
      --dry-run          Show what would be listed/submitted, do not write/submit
      --max-parallel N   Max concurrent array tasks (default: 100)
      --time HH:MM:SS    SLURM time (default: 00:10:00)
      --mem MEM          SLURM mem (default: 1G)
      --cpus N           SLURM cpus-per-task (default: 1)
      --partition NAME   SLURM partition (optional)
      --constraint NAME  SLURM constraint (optional)
      --job-name NAME    SLURM job name (default: mkhtml)
      --runner PATH      Path to runner script (default: ./run_make_report_one.sh)
  -h, --help             Show help

Examples:
  # 1) listだけ作る
  ./mkhtml_spotfinder_slurm.sh --make-list /path/to/CPS4474-07

  # 2) 既存listで投げる（＝「リストができてから」）
  ./mkhtml_spotfinder_slurm.sh --submit -l /path/to/spotfinder_targets.lst /path/to/CPS4474-07

  # 3) list作成→即submit（2段階を1回で）
  ./mkhtml_spotfinder_slurm.sh --make-list --submit /path/to/CPS4474-07
EOF
}

# defaults
DO_MAKE_LIST=1
DO_SUBMIT=0
DRY_RUN=0
ROOT=""
LISTFILE=""
MAX_PARALLEL=100
SLURM_TIME="00:10:00"
SLURM_MEM="1G"
SLURM_CPUS=1
SLURM_PARTITION=""
SLURM_CONSTRAINT=""
JOB_NAME="mkhtml"
RUNNER="$HOME/ZooScripts/05_run_make_report_one.sh"

# parse args
while [ $# -gt 0 ]; do
  case "$1" in
    --make-list) DO_MAKE_LIST=1; shift;;
    --submit) DO_SUBMIT=1; shift;;
    --dry-run) DRY_RUN=1; shift;;
    -l|--list) LISTFILE="$2"; shift 2;;
    --max-parallel) MAX_PARALLEL="$2"; shift 2;;
    --time) SLURM_TIME="$2"; shift 2;;
    --mem) SLURM_MEM="$2"; shift 2;;
    --cpus) SLURM_CPUS="$2"; shift 2;;
    --partition) SLURM_PARTITION="$2"; shift 2;;
    --constraint) SLURM_CONSTRAINT="$2"; shift 2;;
    --job-name) JOB_NAME="$2"; shift 2;;
    --runner) RUNNER="$2"; shift 2;;
    -h|--help) usage; exit 0;;
    -*)
      echo "ERROR: unknown option: $1" >&2
      usage
      exit 1
      ;;
    *)
      ROOT="$1"; shift;;
  esac
done

if [ -z "$ROOT" ]; then
  echo "ERROR: ROOT is required" >&2
  usage
  exit 1
fi
if [ ! -d "$ROOT" ]; then
  echo "ERROR: ROOT not found: $ROOT" >&2
  exit 1
fi

if [ -z "$LISTFILE" ]; then
  LISTFILE="${ROOT%/}/spotfinder_targets.lst"
fi

# --- make list ---
if [ "$DO_MAKE_LIST" -eq 1 ]; then
  echo "[MAKE-LIST] ROOT=$ROOT"
  echo "[MAKE-LIST] LISTFILE=$LISTFILE"

  if [ "$DRY_RUN" -eq 1 ]; then
    find "$ROOT" -type d -name "_spotfinder" | sort | while read -r dir; do
      if ls "$dir"/report*html >/dev/null 2>&1; then
        continue
      fi
      echo "$dir"
    done
  else
    tmp="$(mktemp)"
    find "$ROOT" -type d -name "_spotfinder" | sort > "$tmp"

    : > "$LISTFILE"
    while IFS= read -r dir; do
      if ls "$dir"/report*html >/dev/null 2>&1; then
        continue
      fi
      echo "$dir" >> "$LISTFILE"
    done < "$tmp"
    rm -f "$tmp"
  fi
fi

# --- submit ---
if [ "$DO_SUBMIT" -eq 1 ]; then
  if [ ! -f "$LISTFILE" ]; then
    echo "ERROR: listfile not found: $LISTFILE" >&2
    exit 1
  fi
  if [ ! -x "$RUNNER" ]; then
    echo "ERROR: runner not executable: $RUNNER" >&2
    echo "Hint: chmod +x $RUNNER" >&2
    exit 1
  fi

  N=$(wc -l < "$LISTFILE" | tr -d ' ')
  if [ "$N" -eq 0 ]; then
    echo "[SUBMIT] No targets in list: $LISTFILE"
    exit 0
  fi

  echo "[SUBMIT] Targets=$N"
  echo "[SUBMIT] List=$LISTFILE"
  echo "[SUBMIT] Runner=$RUNNER"

  sbatch_args=(
    --job-name="$JOB_NAME"
    --output="${ROOT%/}/slurm_${JOB_NAME}_%A_%a.out"
    --error="${ROOT%/}/slurm_${JOB_NAME}_%A_%a.err"
    --time="$SLURM_TIME"
    --mem="$SLURM_MEM"
    --cpus-per-task="$SLURM_CPUS"
    --array="1-${N}%${MAX_PARALLEL}"
  )

  if [ -n "$SLURM_PARTITION" ]; then
    sbatch_args+=( --partition="$SLURM_PARTITION" )
  fi
  if [ -n "$SLURM_CONSTRAINT" ]; then
    sbatch_args+=( --constraint="$SLURM_CONSTRAINT" )
  fi

  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[DRY-RUN] sbatch ${sbatch_args[*]} $RUNNER $LISTFILE"
  else
    sbatch "${sbatch_args[@]}" "$RUNNER" "$LISTFILE"
  fi
fi

if [ "$DO_MAKE_LIST" -eq 1 ] && [ "$DO_SUBMIT" -eq 0 ]; then
  if [ "$DRY_RUN" -eq 0 ]; then
    echo "[DONE] list created: $LISTFILE"
    echo "[DONE] targets: $(wc -l < "$LISTFILE" | tr -d ' ')"
  fi
fi

