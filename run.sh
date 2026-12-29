#!/usr/bin/env bash
# Scan every case on its own and report which false positives still happen.
#   ./run.sh [image tag]              e.g. ./run.sh 5.13.0-python3.11
#   SKYLOS=/path/to/skylos ./run.sh   use a local install instead of Docker
# Exits 0 when every case still reproduces, 1 when any result changed.
set -euo pipefail

cd "$(dirname "$0")"

VERSION="${1:-5.13.0-python3.11}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

# scan <case dir> <items in generated data.py, or 0> <false positives> <true positives> [skylos flags]
scan() {
  local name="$1" items="$2" false_positives="$3" true_positives="$4"
  shift 4
  local dir="$WORK/$name" out="$WORK/$name.out" log="$WORK/$name.log" symbol

  # Work on a copy: cases must not see each other, and data.py stays out of the repo.
  cp -R "$name" "$dir"
  if [ "$items" -gt 0 ]; then
    awk -v n="$items" 'BEGIN { printf "ROWS = ["; for (i = 0; i < n; i++) printf "0,"; print "]\nprint(len(ROWS))" }' > "$dir/data.py"
  fi

  if [ -n "${SKYLOS:-}" ]; then
    (cd "$dir" && "$SKYLOS" . -c 80 --format concise "$@") > "$out" 2>&1 || true
  else
    docker run --rm -v "$dir":/usr/src/app -w /usr/src/app \
      "ghcr.io/duriantaco/skylos:${VERSION}" . -c 80 --format concise "$@" > "$out" 2>&1 || true
  fi

  {
    echo "== $name: skylos . -c 80 $*"
    # Without the true positives the scan itself went wrong, so a quiet result means nothing.
    for symbol in $true_positives; do
      grep -qE "unused [a-z]+: ${symbol}\$" "$out" || echo "  INVALID         $symbol should be reported"
    done
    for symbol in $false_positives; do
      if grep -qE "unused [a-z]+: ${symbol}\$" "$out"; then
        echo "  FALSE POSITIVE  $symbol"
      else
        echo "  NOT REPORTED    $symbol"
      fi
    done
    sed 's/^/    | /' "$out"
  } > "$log"
}

scan 1400_nested_function_import 0 "Loader" "never_called" &
scan 1401_suppressed_caller 0 "is_known helper" "never_called" &
scan 1402_middleware_process_exception 0 "ErrorMiddleware.process_exception" "ErrorMiddleware.never_called" &
scan 1403_local_named_like_method 0 "Client.dates" "Client.never_called" &
scan 1404_nested_serializer_field 0 "history" "never_called" &
wait
scan 1405_same_named_methods_exclude 0 "Csv.rows Xls.rows" "Xls.never_called" --no-grep-verify --exclude legacy &
scan 1406_underscore_class 30000 "_Replayer.replay _Replayer._handle" "_Replayer.never_called" --no-grep-verify --exclude legacy &
scan 1407_factory_step_limit 30000 "Csv.rows Xls.rows" "Xls.never_called" --no-grep-verify --exclude legacy &
scan celery_app 0 "app" "never_called" &
wait
scan model_method_caller 0 "total_with_tax" "never_called" --no-grep-verify &
scan inherited_same_name 0 "PlayerData._load TeamData._load" "TeamData.never_called" --no-grep-verify &
scan method_returns_class 0 "Csv.rows Xls.rows" "Xls.never_called" --no-grep-verify &
wait

cat "$WORK"/*.log
if grep -qE '^  (INVALID|NOT REPORTED)' "$WORK"/*.log; then
  echo "Some results changed: see INVALID / NOT REPORTED above."
  exit 1
fi
echo "Every case still reproduces."
