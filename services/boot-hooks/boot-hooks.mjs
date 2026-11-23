// boot-hooks.mjs — cordis plugin whose only job is "DSH just started, wake the
// local fish-soul service stack". It lives in <DSH root>\boot-hooks
// (outside node_modules) so npm/pnpm plugin updates cannot delete it, and it is
// registered from the profile's own cordis.patch.yml.
//
// It deliberately does nothing else: no services of its own, no timers, no state.
// The heavy lifting stays in app-triggered-boot.ps1 + the two watchdogs, which are
// resident loops that exit on their own once DSH is gone.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

export const name = 'dsh-boot-hooks';
export const inject = [];

// DSH root, resolved instead of hard-coded: %DSH_ROOT% wins when the user set it,
// otherwise <user profile>\.dsh (os.homedir() reads USERPROFILE on Windows and
// HOME elsewhere), so the same file works on any machine.
const DSH_ROOT = process.env.DSH_ROOT || path.join(os.homedir(), '.dsh');
const WSCRIPT = path.join(process.env.SystemRoot || 'C:\\Windows', 'System32', 'wscript.exe');
const LAUNCHER = path.join(DSH_ROOT, 'app-triggered-boot.vbs');
const MARK = path.join(DSH_ROOT, 'boot-hooks', 'loaded.log');

function mark(line) {
  try { fs.appendFileSync(MARK, new Date().toISOString() + ' ' + line + '\r\n'); } catch {}
}

let fired = false;

export function apply() {
  mark('apply called (fired=' + fired + ')');
  if (fired) return;
  fired = true;
  try {
    const child = spawn(
      WSCRIPT,
      ['//B', '//Nologo', LAUNCHER],
      { detached: true, stdio: 'ignore', windowsHide: true }
    );
    child.on('error', (e) => mark('spawn error: ' + (e && e.message)));
    mark('spawned pid ' + child.pid);
    child.unref();
  } catch (e) {
    mark('spawn threw: ' + (e && e.message));
  }
}
