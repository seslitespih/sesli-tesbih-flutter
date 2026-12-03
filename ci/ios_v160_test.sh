#!/usr/bin/env bash
# v1.6.0 automatic recognition-language test on the REAL iOS recogniser.
# Audio: afplay -> BlackHole 2ch -> default input -> iOS Simulator microphone.
# Each voice is one "user": app language = the voice's language, recognition
# language = Automatic, learned language reset before the first dhikr and kept
# across that user's five dhikr (as on a phone). Every clip (8 reps) is played
# twice -> 16 reps expected per run.
set -u
BUNDLE="${BUNDLE_ID:-com.sesliTesbih.app}"
OUT=ci_out
mkdir -p "$OUT"
exec > >(tee "$OUT/full.log") 2>&1
log() { echo "[$(date +%H:%M:%S)] $*"; }

log "=================== 1. audio loopback ==================="
brew install --cask blackhole-2ch 2>&1 | tail -3
brew install switchaudio-osx 2>&1 | tail -2
sudo killall coreaudiod 2>/dev/null; sleep 8
SwitchAudioSource -t input  -s "BlackHole 2ch" 2>&1
SwitchAudioSource -t output -s "BlackHole 2ch" 2>&1
echo "default input : $(SwitchAudioSource -c -t input 2>&1)"

log "=================== 2. simulator ==================="
UDID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
d = json.load(sys.stdin)["devices"]
c = [(r, x) for r, v in d.items() if "iOS" in r for x in v if x["name"].startswith("iPhone")]
c.sort(key=lambda t: (t[0], t[1]["name"]))
r, x = c[-1]
sys.stderr.write("using %s / %s\n" % (r, x["name"]))
print(x["udid"])')
xcrun simctl boot "$UDID" 2>&1
xcrun simctl bootstatus "$UDID" -b 2>&1 | tail -1
xcrun simctl install "$UDID" ci_app/test.app 2>&1
xcrun simctl privacy "$UDID" grant microphone "$BUNDLE" 2>&1
xcrun simctl shutdown "$UDID" 2>&1
TCC="$HOME/Library/Developer/CoreSimulator/Devices/$UDID/data/Library/TCC/TCC.db"
if [ -f "$TCC" ]; then
  for svc in kTCCServiceMicrophone kTCCServiceSpeechRecognition; do
    sqlite3 "$TCC" "INSERT OR REPLACE INTO access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags, last_modified) VALUES ('$svc','$BUNDLE',0,2,2,1,'UNUSED',0,CAST(strftime('%s','now') AS INTEGER));" 2>&1 | head -2
  done
fi
xcrun simctl boot "$UDID" 2>&1
xcrun simctl bootstatus "$UDID" -b 2>&1 | tail -1
open -a Simulator --args -CurrentDeviceUDID "$UDID" 2>&1 || true
sleep 6

log "=================== 3. runs ==================="
capture() {  # DIAG lines of the LAST app launch
  xcrun simctl spawn "$UDID" log show --style compact --info --debug --last 120s \
    --predicate 'eventMessage CONTAINS "flutter: DIAG"' > "$1.all" 2>&1
  local n
  n=$(grep -n "DIAG [0-9]* init " "$1.all" | tail -1 | cut -d: -f1)
  if [ -n "$n" ]; then tail -n +"$n" "$1.all" > "$1"; else cp "$1.all" "$1"; fi
  rm -f "$1.all"
}

applang() { case "$1" in tr) echo tr;; arSA|arMA) echo ar;; ur) echo ur;; en) echo en;; fr) echo fr;; id) echo id;; *) echo tr;; esac; }

VOICES="${VOICES:-tr arSA arMA ur en fr id}"
PHRASES="${PHRASES:-subhanallah alhamdulillah allahuakbar astaghfirullah lailaha}"
PASSES="${PASSES:-2}"
echo "pass,voice,applang,phrase,counted,expected,switches,locale" > "$OUT/results.csv"

run_one() {  # voice phrase reset pass
  local v=$1 p=$2 reset=$3 pass=$4 id al
  case "$p" in subhanallah) id=1;; alhamdulillah) id=2;; allahuakbar) id=3;; astaghfirullah) id=5;; lailaha) id=4;; esac
  al=$(applang "$v")
  local f="$OUT/raw_${v}_${p}_p${pass}.txt"
  xcrun simctl terminate "$UDID" "$BUNDLE" >/dev/null 2>&1
  local CONT; CONT=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data 2>&1)
  mkdir -p "$CONT/tmp"
  printf 'AUTO_DHIKR=%s\nAUTO_RESET=1\nAPP_LANG=%s\nSTT_CHOICE=auto\nLANG_RESET=%s\n' "$id" "$al" "$reset" > "$CONT/tmp/lang_test.txt"
  xcrun simctl launch --terminate-running-process "$UDID" "$BUNDLE" > /dev/null 2>&1
  sleep 9
  afplay "ci_audio_lang/${v}__${p}.wav" > /dev/null 2>&1
  sleep 2
  afplay "ci_audio_lang/${v}__${p}.wav" > /dev/null 2>&1
  sleep 8
  capture "$f"
  local final sw loc
  final=$(grep -E "DIAG [0-9]+ count " "$f" | tail -1 | sed -E 's/.*→ ([0-9]+).*/\1/'); final=${final:-0}
  sw=$(grep -cE "DIAG [0-9]+ lang-switch" "$f")
  loc=$(grep -E "DIAG [0-9]+ listen " "$f" | tail -1 | sed -E 's/.*locale=//')
  printf "p%s %-5s app=%-2s %-15s counted=%-3s expect=16 switches=%-2s locale=%s\n" "$pass" "$v" "$al" "$p" "$final" "$sw" "$loc"
  printf "%s,%s,%s,%s,%s,16,%s,%s\n" "$pass" "$v" "$al" "$p" "$final" "$sw" "$loc" >> "$OUT/results.csv"
}

for v in $VOICES; do
  reset=1
  for pass in $(seq 1 "$PASSES"); do
    for p in $PHRASES; do run_one "$v" "$p" "$reset" "$pass"; reset=0; done
  done
done

log "=================== 4. summary ==================="
python3 - <<'PY'
import csv, collections
rows = list(csv.DictReader(open('ci_out/results.csv')))
t = collections.defaultdict(dict)
for r in rows:
    t['p%s %s' % (r['pass'], r['voice'])][r['phrase']] = (int(r['counted']), r['switches'], r['locale'])
phr = ['subhanallah', 'alhamdulillah', 'allahuakbar', 'astaghfirullah', 'lailaha']
for v, d in t.items():
    print('%-5s ' % v + ' '.join('%-22s' % ('%s:%s(sw%s,%s)' % (p[:5], *d[p])) if p in d else '-' for p in phr)
          + '  total=%d/80' % sum(x[0] for x in d.values()))
PY
log "done"
exit 0
