#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
working_dir=$PWD
result=$(printf 'input with spaces\n' | ./crew-run --mem 128M -- bash -ec '
    IFS= read -r input
    IFS=: read -r hierarchy controllers cgroup < /proc/self/cgroup
    [[ $hierarchy == 0 && -z $controllers && $cgroup == /* ]]
    [[ $(cat "/sys/fs/cgroup$cgroup/memory.max") == 134217728 ]]
    [[ $(cat "/sys/fs/cgroup$cgroup/memory.swap.max") == 0 ]]
    [[ $PWD == "$1" ]]
    printf "%s\n" "$input"
' bash "$working_dir")
[[ $result == 'input with spaces' ]]
status=0
./crew-run --mem 128M -- bash -c 'exit 37' || status=$?
[[ $status == 37 ]]
echo 'crew-run systemd integration passed'
