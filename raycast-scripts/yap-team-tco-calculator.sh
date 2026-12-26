#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Yap 3-Year Team Dictation TCO
# @raycast.mode fullOutput

# Optional parameters:
# @raycast.packageName Yap Offline Dictation
# @raycast.argument1 { "type": "text", "placeholder": "seats (e.g. 5)", "optional": true }
# @raycast.description Calculates 3-year team dictation savings for Yap Team Lifetime vs Wispr Flow Pro and Dragon Medical One.

set -euo pipefail

SEATS="${1:-5}"
if ! [[ "$SEATS" =~ ^[0-9]+$ ]] || [ "$SEATS" -lt 3 ] || [ "$SEATS" -gt 200 ]; then
  echo "Enter a seat count between 3 and 200 (default: 5)."
  exit 1
fi

if [ "$SEATS" -ge 10 ]; then
  YAP_SEAT=69
elif [ "$SEATS" -ge 5 ]; then
  YAP_SEAT=79
else
  YAP_SEAT=89
fi

YAP_TOTAL=$((SEATS * YAP_SEAT))
WISPR_3YR=$((SEATS * 144 * 3))
AQUA_3YR=$((SEATS * 120 * 3))
DRAGON_3YR=$((SEATS * 1188 * 3))
SAVE_WISPR=$((WISPR_3YR - YAP_TOTAL))

echo "Yap Multi-Seat Team Lifetime TCO (${SEATS} seats, USD)"
echo "---------------------------------------------------"
echo "Yap Team Lifetime (once):      \$${YAP_TOTAL} (\$${YAP_SEAT}/seat, never renews)"
echo "Wispr Flow Pro (3 years):      \$${WISPR_3YR} (saves \$${SAVE_WISPR})"
echo "Aqua Voice Pro (3 years):      \$${AQUA_3YR}"
echo "Dragon Medical One (3 years):  ~\$${DRAGON_3YR}"
echo ""
echo "Self-serve Stripe checkout:    https://yapapp.cc/teams/lifetime?seats=${SEATS}#order"
echo "Printable IT procurement kit:  https://yapapp.cc/procurement"
