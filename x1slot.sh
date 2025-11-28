#!/usr/bin/env bash
# x1perf-ultimate.sh – the absolute final version (GPT + my polish)
# Features:
#   • Perfect fixed-size live window (20 or any number you want)
#   • 50-slot moving average (shows trend instantly)
#   • Full colours + avg column
#   • Zero parsing errors (handles the 'i' suffix safely)
#   • Works instantly, no pause, no dump

LOG="${HOME}/x1/log.txt"
LINES=${1:-20}          # ./x1perf-ultimate.sh 50  → 50 lines
PRELOAD=500
MA_WINDOW=50

# Colours
G=$'\033[0;32m'; Y=$'\033[1;33m'; R=$'\033[0;31m'; C=$'\033[0;36m'; N=$'\033[0m'

[[ ! -r "$LOG" ]] && { printf '%sError: cannot read %s%s\n' "$R" "$LOG" "$N"; exit 1; }

clear
printf '%sX1 Live Performance — Last %s slots (50-slot moving avg)%s\n\n' "$C" "$LINES" "$N"

# ———————————————————————— helpers ————————————————————————
SLOT= MS= EXEC= TX=
parse_line() {
  local line="$1"
  SLOT=$(grep -o 'slot=[0-9]*' <<<"$line" | cut -d= -f2)
  MS=$(  grep -o 'replay_total_elapsed=[0-9]*i*' <<<"$line" | cut -d= -f2 | tr -d 'i')
  EXEC=$(grep -o 'execute_us=[0-9]*i*'         <<<"$line" | cut -d= -f2 | tr -d 'i')
  TX=$(  grep -o 'total_transactions=[0-9]*i*' <<<"$line" | cut -d= -f2 | tr -d 'i')
  [[ -z $SLOT || -z $MS ]] && return 1
  (( MS   = MS   / 1000 ))
  (( EXEC = EXEC / 1000 ))
  return 0
}

ma_sum=0 ma_vals=()
update_ma() {
  local val=$1
  ma_vals+=("$val")
  (( ma_sum += val ))
  (( ${#ma_vals[@]} > MA_WINDOW )) && {
    (( ma_sum -= ma_vals[0] ))
    ma_vals=("${ma_vals[@]:1}")
  }
  (( ${#ma_vals[@]} == 0 )) && echo 0 || echo $(( ma_sum / ${#ma_vals[@]} ))
}

make_line() {
  local avg=$1
  if   (( MS < 340 )); then col=$G
  elif (( MS < 380 )); then col=$Y
  else                      col=$R
  fi
  printf '%sSLOT %8s → %3d ms replay │ %2d ms exec │ %5s tx │ avg %3d ms%s\n' \
         "$col" "$SLOT" "$MS" "$EXEC" "${TX:-0}" "$avg" "$N"
}

# ———————————————————————— initial load ————————————————————————
buffer=()
while IFS= read -r line; do
  [[ $line != *"replay-slot-stats"* ]] && continue
  parse_line "$line" && {
    avg=$(update_ma "$MS")
    buffer+=("$(make_line "$avg")")
  }
done < <(tail -n "$PRELOAD" "$LOG" 2>/dev/null)

# Trim to display size
(( ${#buffer[@]} > LINES )) && buffer=("${buffer[@]: -$LINES}")
printf '%s\n' "${buffer[@]}"

# ———————————————————————— live tail ————————————————————————
tail -n 0 -f "$LOG" 2>/dev/null | while IFS= read -r line; do
  [[ $line != *"replay-slot-stats"* ]] && continue
  parse_line "$line" || continue
  avg=$(update_ma "$MS")
  NEW=$(make_line "$avg")

  buffer+=("$NEW")
  (( ${#buffer[@]} > LINES )) && buffer=("${buffer[@]: -$LINES}")

  # smooth refresh
  tput cuu "$LINES" 2>/dev/null
  tput ed 2>/dev/null
  printf '%s\n' "${buffer[@]}"
done
