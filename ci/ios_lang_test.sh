#!/usr/bin/env bash
# Plays pace scenarios into the iOS Simulator microphone and records what the
# app counted. Audio path: afplay -> BlackHole 2ch (virtual device) -> default
# input device -> iOS Simulator microphone.
# The app is built with --dart-define=AUTO_OPEN_DHIKR=1 --dart-define=AUTO_RESET=1,
# so every launch opens the Subhanallah counter at 0 — no UI automation needed.
# Deliberately NOT `set -e`: every step reports, so one failure still leaves a
# complete log to read.
set -u
BUNDLE="${BUNDLE_ID:-com.sesliTesbih.app}"


OUT=ci_out
mkdir -p "$OUT"
exec > >(tee "$OUT/full.log") 2>&1
log() { echo "[$(date +%H:%M:%S)] $*"; }

log "=================== 1. audio loopback ==================="
brew install --cask blackhole-2ch 2>&1 | tail -12
brew install switchaudio-osx 2>&1 | tail -3
sudo killall coreaudiod 2>/dev/null; sleep 8
system_profiler SPAudioDataType 2>&1 | head -50
SwitchAudioSource -a 2>&1
SwitchAudioSource -t input  -s "BlackHole 2ch" 2>&1
SwitchAudioSource -t output -s "BlackHole 2ch" 2>&1
echo "default input : $(SwitchAudioSource -c -t input 2>&1)"
echo "default output: $(SwitchAudioSource -c -t output 2>&1)"

log "=================== 2. simulator ==================="
UDID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
d = json.load(sys.stdin)["devices"]
c = [(r, x) for r, v in d.items() if "iOS" in r for x in v if x["name"].startswith("iPhone")]
c.sort(key=lambda t: (t[0], t[1]["name"]))
r, x = c[-1]
sys.stderr.write("using %s / %s\n" % (r, x["name"]))
print(x["udid"])')
echo "UDID=$UDID"
xcrun simctl boot "$UDID" 2>&1
xcrun simctl bootstatus "$UDID" -b 2>&1 | tail -2
xcrun simctl install "$UDID" ci_app/test.app 2>&1
xcrun simctl privacy "$UDID" grant microphone "$BUNDLE" 2>&1

# Speech-recognition permission cannot be granted with simctl: write it into the
# simulator's TCC database directly (best effort), then reboot the simulator.
log "TCC: grant microphone + speech recognition"
xcrun simctl shutdown "$UDID" 2>&1
TCC="$HOME/Library/Developer/CoreSimulator/Devices/$UDID/data/Library/TCC/TCC.db"
echo "TCC db: $TCC  exists=$([ -f "$TCC" ] && echo yes || echo no)"
if [ -f "$TCC" ]; then
  sqlite3 "$TCC" ".schema access" 2>&1 | head -5
  for svc in kTCCServiceMicrophone kTCCServiceSpeechRecognition; do
    sqlite3 "$TCC" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags, last_modified) VALUES ('$svc','$BUNDLE',0,2,2,1,'UNUSED',0,CAST(strftime('%s','now') AS INTEGER));" 2>&1 | head -3
  done
  sqlite3 "$TCC" "SELECT service, client, auth_value FROM access;" 2>&1 | head
fi
xcrun simctl boot "$UDID" 2>&1
xcrun simctl bootstatus "$UDID" -b 2>&1 | tail -1
open -a Simulator --args -CurrentDeviceUDID "$UDID" 2>&1 || true
sleep 6

log "=================== 3. runs ==================="
capture() {  # $1 = output file: the DIAG lines of the LAST app launch
  xcrun simctl spawn "$UDID" log show --style compact --info --debug --last 100s \
    --predicate 'eventMessage CONTAINS "flutter: DIAG"' > "$1.all" 2>&1
  local n
  n=$(grep -n "DIAG [0-9]* init " "$1.all" | tail -1 | cut -d: -f1)
  if [ -n "$n" ]; then tail -n +"$n" "$1.all" > "$1"; else cp "$1.all" "$1"; fi
  rm -f "$1.all"
}

FIRST=1
RECS="${RECS:-tr ar}"
VOICES="${VOICES:-arMA arSA ur tr en fr id}"
PHRASES="${PHRASES:-subhanallah alhamdulillah allahuakbar astaghfirullah lailaha}"
echo "rec,voice,phrase,counted,expected,sessions,locale" > "$OUT/results.csv"

run_one() {  # rec voice phrase
  local rec=$1 v=$2 p=$3 id
  case "$p" in subhanallah) id=1;; alhamdulillah) id=2;; allahuakbar) id=3;; astaghfirullah) id=5;; lailaha) id=4;; esac
  local f="$OUT/raw_${rec}_${v}_${p}.txt"
  xcrun simctl terminate "$UDID" "$BUNDLE" >/dev/null 2>&1
  local CONT; CONT=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data 2>&1)
  mkdir -p "$CONT/tmp"
  printf 'AUTO_DHIKR=%s
AUTO_RESET=1
STT_CHOICE=%s
' "$id" "$rec" > "$CONT/tmp/lang_test.txt"
  [ "$FIRST" = 1 ] && { echo "container: $CONT"; cat "$CONT/tmp/lang_test.txt"; }
  local LAUNCH
  LAUNCH=$(SIMCTL_CHILD_AUTO_DHIKR=$id SIMCTL_CHILD_AUTO_RESET=1 SIMCTL_CHILD_STT_CHOICE=$rec     xcrun simctl launch --terminate-running-process "$UDID" "$BUNDLE" 2>&1)
  [ "$FIRST" = 1 ] && echo "launch: $LAUNCH"
  sleep 9
  afplay "ci_audio_lang/${v}__${p}.wav" > /dev/null 2>&1
  sleep 8
  [ "$FIRST" = 1 ] && { xcrun simctl io "$UDID" screenshot "$OUT/first_${rec}_${v}_${p}.png" 2>&1 | tail -1; FIRST=0; }
  capture "$f"
  local final lis loc
  final=$(grep -E "DIAG [0-9]+ count " "$f" | tail -1 | sed -E 's/.*→ ([0-9]+).*/\1/'); final=${final:-0}
  lis=$(grep -cE "DIAG [0-9]+ status listening" "$f")
  loc=$(grep -E "DIAG [0-9]+ listen " "$f" | tail -1 | sed -E 's/.*locale=//')
  printf "%-3s %-5s %-15s counted=%-3s expect=8 sessions=%-2s locale=%s\n" "$rec" "$v" "$p" "$final" "$lis" "$loc"
  printf "%s,%s,%s,%s,8,%s,%s\n" "$rec" "$v" "$p" "$final" "$lis" "$loc" >> "$OUT/results.csv"
}

for rec in $RECS; do
  for v in $VOICES; do
    for p in $PHRASES; do run_one "$rec" "$v" "$p"; done
  done
done

log "=================== 4. summary ==================="
python3 - <<'PY'
import csv, collections
rows = list(csv.DictReader(open('ci_out/results.csv')))
t = collections.defaultdict(dict)
for r in rows:
    t[(r['voice'], r['rec'])][r['phrase']] = int(r['counted'])
phr = ['subhanallah', 'alhamdulillah', 'allahuakbar', 'astaghfirullah', 'lailaha']
print('%-6s %-4s ' % ('voice', 'rec') + ' '.join('%-14s' % p for p in phr) + ' total/40')
for (v, rec), d in sorted(t.items()):
    print('%-6s %-4s ' % (v, rec) + ' '.join('%-14s' % d.get(p, '-') for p in phr) + ' %d' % sum(d.values()))
PY

log "=================== 5. final transcripts (first 2 per run) ==================="
for f in "$OUT"/raw_*.txt; do
  echo "--- $(basename "$f")"
  grep -E "DIAG [0-9]+ raw " "$f" | sed -E 's/^.*flutter: DIAG [0-9]+ raw //' | head -2 | cut -c1-200
done
xcrun simctl io "$UDID" screenshot "$OUT/final.png" 2>&1 | tail -1
log "done"
exit 0
