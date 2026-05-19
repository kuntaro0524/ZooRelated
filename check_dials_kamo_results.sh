#!/bin/bash

good_list="good_dirs.txt"
bad_list="bad_dirs.txt"

> "$good_list"
> "$bad_list"

find . -type f -name "dials_auto.sh" | while read -r script_path; do
    proc_dir=$(dirname "$script_path")

    if [ -f "$proc_dir/aimless_unmerged.mtz" ]; then
        echo "$proc_dir" | tee -a "$good_list"
    else
        echo "$proc_dir" | tee -a "$bad_list"
    fi
done
