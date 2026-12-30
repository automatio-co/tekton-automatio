#!/usr/bin/env bash
# Runs the task in the current cluster, which has Tekton and the image stand-in:test.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
task=../task/automatio-run/1.0/automatio-run.yaml

kubectl create secret generic automatio --from-literal=api-key=aut_FAKE_madeUp
kubectl apply -f "$task"
sed -e 's#^  name: automatio-run$#  name: automatio-run-test#' \
  -e 's#image: registry.gitlab.com/.*#image: stand-in:test#' "$task" | kubectl apply -f -
kubectl apply -f seed.yaml
kubectl wait pod/seed --for=jsonpath='{.status.phase}'=Succeeded --timeout=180s
kubectl apply -f runs.yaml

ended() {
  local i
  for ((i = 0; i < 90; i++)); do
    state="$(kubectl get taskrun "$1" -o jsonpath='{.status.conditions[0].status}')"
    if [[ "$state" == True || "$state" == False ]]; then return; fi
    sleep 2
  done
  kubectl describe taskrun "$1"
  echo "FAIL $1 did not end"
  exit 1
}
logs() { kubectl logs -l "tekton.dev/taskRun=$1" --all-containers --tail=-1; }
result() { kubectl get taskrun "$1" -o jsonpath="{.status.results[?(@.name==\"$2\")].value}"; }
has() {
  if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else
    echo "FAIL $1: \"$3\" is not in:"
    echo "$2"
    exit 1
  fi
}

ended full
has "a task with all settings ends well" "$state" True
said="$(logs full)"
has "the flags" "$said" "arguments: run --output a/b.md --id-file /tmp/task-id --timeout 15m --model=some/model --file log.txt --"
# shellcheck disable=SC2016 # the point is that nothing here is run
has "the goal is text" "$said" 'goal: --help $(touch /tmp/owned) "quoted" `id` $(AUTOMATIO_API_KEY)'
has "the key arrives" "$said" "key: 15 characters"
has "the input file arrives" "$said" "input: two tests failed"
has "the log has the whole answer" "$said" "line 199 of a long answer"
has "the id is a result" "$(result full task-id)" task-123
answer="$(result full answer)"
has "the answer is a result" "$answer" "goal: --help"
[[ ${#answer} -le 1500 && ${#answer} -ge 1490 ]] || { echo "FAIL the result has ${#answer} characters"; exit 1; }
echo "ok   the result is cut at 1,500 characters"

ended small
has "a task without a workspace ends well" "$state" True
has "its answer is a result" "$(result small answer)" "goal: hello"

ended bad-time
has "a wrong time is refused" "$state" False
has "and says why" "$(logs bad-time)" "wait-minutes must be a whole number above 0"

ended real-program
has "the real program refuses a made-up key" "$state" False
has "and says why" "$(logs real-program)" "does not know this API key"
echo "all good"
