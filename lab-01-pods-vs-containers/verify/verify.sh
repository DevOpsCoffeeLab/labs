#!/usr/bin/env bash
# Lab 01 — Why a Pod is not a container
# Automatic verification script

set -uo pipefail

NAMESPACE="devopscoffeelab-lab01"
POD_NAME="web-with-logger"

PASS=0
FAIL=0

check() {
  local description="$1"
  local condition="$2"
  if eval "$condition" >/dev/null 2>&1; then
    echo "✅ $description"
    PASS=$((PASS + 1))
  else
    echo "❌ $description"
    FAIL=$((FAIL + 1))
  fi
}

echo "🔍 Lab 01 verification — Multi-container Pods"
echo "-------------------------------------------------"

check "kubectl is installed and available" \
  "command -v kubectl"

check "Namespace '$NAMESPACE' exists" \
  "kubectl get namespace $NAMESPACE"

check "Pod '$POD_NAME' exists in the namespace" \
  "kubectl get pod $POD_NAME -n $NAMESPACE"

check "Pod is in Running state" \
  "[[ \"\$(kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath='{.status.phase}' 2>/dev/null)\" == 'Running' ]]"

check "Pod contains exactly 2 containers" \
  "[[ \"\$(kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath='{.spec.containers[*].name}' 2>/dev/null | wc -w)\" -eq 2 ]]"

check "Container 'web' is present" \
  "kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath='{.spec.containers[*].name}' 2>/dev/null | grep -qw web"

check "Container 'logger' is present" \
  "kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath='{.spec.containers[*].name}' 2>/dev/null | grep -qw logger"

check "A 'shared-logs' volume is declared on the Pod" \
  "kubectl get pod $POD_NAME -n $NAMESPACE -o jsonpath='{.spec.volumes[*].name}' 2>/dev/null | grep -qw shared-logs"

echo "-------------------------------------------------"
echo "⏳ Waiting for a few log lines from the 'logger' container..."
sleep 6

check "Shared log file exists and is not empty (read from 'web')" \
  "kubectl exec -n $NAMESPACE $POD_NAME -c web -- sh -c 'test -s /var/log/shared/access.log'"

echo "-------------------------------------------------"
echo "Result: $PASS passed / $((PASS + FAIL)) test(s)"
echo ""

if [[ $FAIL -eq 0 ]]; then
  echo "🎉 Lab validated! The 'web' container can read the logs written by 'logger'"
  echo "   — proof that the two share a volume and a lifecycle,"
  echo "   without ever communicating over the network."
  exit 0
else
  echo "🔧 Some checks are still failing. Look at the ❌ above and re-read"
  echo "   the 'Steps' section of the README if you are stuck."
  exit 1
fi
