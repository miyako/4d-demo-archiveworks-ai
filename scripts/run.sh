#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
root="${FOURD_HOME:-/Applications/4D 21.3 LTS (100719)}"
app=tool4d
if [[ ${1:-} == capture ]]; then app=4D; fi
mkdir -p .probe
args=(--project "$PWD/Project/ArchiveWorks.4DProject" --skip-onstartup --startup-method "${1:-checkBuild}")
if [[ ${1:-} == checkBuild || $# == 0 ]]; then
  args+=(--dataless)
else
  args+=(--data "$PWD/.probe/${2:-museum}.4DD" --user-param "${3:-desk}")
  if [[ ! -e ".probe/${2:-museum}.4DD" ]]; then args+=(--create-data); fi
fi
"$root/$app.app/Contents/MacOS/$app" "${args[@]}"
