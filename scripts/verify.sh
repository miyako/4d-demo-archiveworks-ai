#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p evidence site/public
name="accept-$(date +%s)-$$"
bash scripts/run.sh
jq -e '.success and (.errors|length==0)' build.json
bash scripts/run.sh Acceptance "$name"
jq -e 'length>=35 and all(.[]; .==true)' evidence/acceptance.json
bash scripts/run.sh RestartTest "$name"
jq -e '.count==120 and .issues==4 and .location=="Studio" and .loan=="Returned" and (.held|not) and .seedError==""' evidence/restart.json
bash scripts/run.sh PrintSamples "$name"
for doc in Condition-1 History-2 Packing-3; do
  pdftotext "site/public/$doc.pdf" - | grep -q "MM-1001"
done
bash scripts/run.sh capture "$name-ui" desk
bash scripts/run.sh capture "$name-ui" dark
for file in desk dark; do
  sips -g pixelWidth "site/public/$file.png"
done
