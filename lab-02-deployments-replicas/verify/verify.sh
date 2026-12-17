#!/usr/bin/env bash
# Lab 02 — A Deployment is not "a few copies of a Pod"
# Automatic verification script

set -uo pipefail

NAMESPACE="devopscoffeelab-lab02"
DEPLOY="coffee-api"
SELECTOR="app=coffee-api"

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

jp() {
  kubectl get deployment "$DEPLOY" -n "$NAMESPACE" -o jsonpath="$1" 2>/dev/null
}

echo "🔍 Lab 02 verification — Deployments and ReplicaSets"
echo "-------------------------------------------------"

check "kubectl is installed and available" \
  "command -v kubectl"

check "Namespace '$NAMESPACE' exists" \
  "kubectl get namespace $NAMESPACE"

check "Deployment '$DEPLOY' exists" \
  "kubectl get deployment $DEPLOY -n $NAMESPACE"

check "Deployment asks for 3 replicas" \
  "[[ \"\$(jp '{.spec.replicas}')\" == '3' ]]"

check "Selector matches 'app: coffee-api'" \
  "[[ \"\$(jp '{.spec.selector.matchLabels.app}')\" == 'coffee-api' ]]"

check "Strategy is RollingUpdate with maxSurge=1 and maxUnavailable=0" \
  "[[ \"\$(jp '{.spec.strategy.type}/{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}')\" == 'RollingUpdate/1/0' ]]"

check "Container 'api' has an HTTP readiness probe on port 80" \
  "[[ \"\$(jp '{.spec.template.spec.containers[?(@.name==\"api\")].readinessProbe.httpGet.port}')\" == '80' ]]"

check "3 Pods are ready" \
  "kubectl rollout status deployment/$DEPLOY -n $NAMESPACE --timeout=90s && [[ \"\$(jp '{.status.readyReplicas}')\" == '3' ]]"

check "Pods are owned by a ReplicaSet (not created by hand)" \
  "[[ \"\$(kubectl get pods -n $NAMESPACE -l $SELECTOR -o jsonpath='{.items[0].metadata.ownerReferences[0].kind}' 2>/dev/null)\" == 'ReplicaSet' ]]"

echo "-------------------------------------------------"
echo "💥 Self-healing test: deleting one Pod..."
VICTIM="$(kubectl get pods -n "$NAMESPACE" -l "$SELECTOR" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null)"
if [[ -n "$VICTIM" ]]; then
  kubectl delete pod "$VICTIM" -n "$NAMESPACE" --wait=false >/dev/null 2>&1
  sleep 3
fi

check "A deleted Pod is replaced and 3 Pods are ready again" \
  "kubectl rollout status deployment/$DEPLOY -n $NAMESPACE --timeout=90s && [[ \"\$(jp '{.status.readyReplicas}')\" == '3' ]]"

check "At least one rollout happened (2 or more ReplicaSets exist)" \
  "[[ \"\$(kubectl get rs -n $NAMESPACE -l $SELECTOR --no-headers 2>/dev/null | wc -l)\" -ge 2 ]]"

echo "-------------------------------------------------"
echo "Result: $PASS passed / $((PASS + FAIL)) test(s)"
echo ""

if [[ $FAIL -eq 0 ]]; then
  echo "🎉 Lab validated! You saw the full chain: Deployment → ReplicaSet → Pods,"
  echo "   self-healing, rolling update and rollback."
  exit 0
else
  echo "🔧 Some checks are still failing. Look at the ❌ above and re-read"
  echo "   the 'Steps' section of the README if you are stuck."
  echo "   (The last check needs steps 5 and 6: update the image, then roll back.)"
  exit 1
fi
