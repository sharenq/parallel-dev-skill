#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/common.sh"

if [[ ! -f "$PARALLEL_DEV_REGISTRY" ]]; then
  echo "[parallel-dev] registry not found: $PARALLEL_DEV_REGISTRY"
  exit 1
fi

python3 - "$PARALLEL_DEV_REGISTRY" "$PROJECT_STATE_DIR" <<'PY'
import json,sys,glob,os,subprocess
reg=json.load(open(sys.argv[1]))
projects=reg.get('projects',reg)
state_dir=sys.argv[2]
states={}
for f in glob.glob(os.path.join(state_dir,'*.json')):
    try: states[os.path.basename(f)[:-5]]=json.load(open(f))
    except: pass

for name,cfg in projects.items():
    st=states.get(name,{})
    spid=str(st.get('serverPid','')).strip()
    cpid=str(st.get('clientPid','')).strip()
    tpid=str(st.get('tunnelPid','')).strip()
    def alive(pid):
        if not pid: return False
        return subprocess.call(['bash','-lc',f'kill -0 {pid} >/dev/null 2>&1'])==0
    run = any([alive(spid),alive(cpid),alive(tpid)])
    ports=cfg.get('ports',{})
    print(f"- {name}: {'running' if run else 'stopped'} | client:{ports.get('client','-')} server:{ports.get('server','-')} | branch:unknown")
PY
