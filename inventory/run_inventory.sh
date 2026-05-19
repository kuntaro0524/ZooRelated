#!/bin/bash
set -euo pipefail

A="/user/target/ZooScripts/inventory/zoo_inventory.sh"
B="/user/target/ZooScripts/inventory/shiikuin.sh"
C="/user/target/ZooScripts/inventory/Jui.sh"
D="/user/target/ZooScripts/inventory/encho.sh"

jidA=$(sbatch "$A" | awk '{print $4}')
jidB=$(sbatch --dependency=afterok:"$jidA" "$B" | awk '{print $4}')
jidC=$(sbatch --dependency=afterok:"$jidB" "$C" | awk '{print $4}')
jidD=$(sbatch --dependency=afterok:"$jidC" "$D" | awk '{print $4}')

echo "Submitted: zoo_inventory=$jidA -> Shiikuin=$jidB -> Jui=$jidC -> encho=$jidD"
