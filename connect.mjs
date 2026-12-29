// Checks and repairs the link between Claude Desktop and the Revit MCP add-in. Prints no config contents.
import fs from 'node:fs'; import path from 'node:path'; import net from 'node:net';
import { execSync } from 'node:child_process'; import readline from 'node:readline/promises';
const roam = process.env.APPDATA, local = process.env.LOCALAPPDATA;
const say = (k, v) => console.log(k.padEnd(30, '.') + ' ' + v);
const read = f => JSON.parse(fs.readFileSync(f, 'utf8').replace(/^\uFEFF/, '') || '{}');
const stamp = new Date().toISOString().replace(/[-:T]/g, '').slice(0, 14);
const save = (f, o) => { if (fs.existsSync(f)) fs.copyFileSync(f, `${f}.${stamp}.bak`); fs.writeFileSync(f, JSON.stringify(o, null, 2)); };
const end = m => { console.log('\n' + m); process.exit(0); };

const plug = path.join(roam, 'Autodesk', 'Revit', 'Addins', '2027', 'revit_mcp_plugin');
const server = path.join(plug, 'Commands', 'RevitMCPCommandSet', 'server', 'build', 'index.js');
say('Add-in files', fs.existsSync(server) ? 'OK' : 'MISSING');
if (!fs.existsSync(server)) end('RESULT: the add-in is not installed. Run INSTALL.bat first.');

let running = false;
try { running = /claude\.exe/i.test(execSync('tasklist /FI "IMAGENAME eq claude.exe"', { stdio: ['ignore', 'pipe', 'ignore'] }).toString()); } catch {}
say('Claude Desktop', running ? 'RUNNING' : 'closed');
if (running) end('RESULT: right-click the Claude icon near the clock, choose Quit, then run this file again.');

const dirs = [path.join(roam, 'Claude')];
const pk = path.join(local, 'Packages');
if (fs.existsSync(pk)) for (const d of fs.readdirSync(pk)) if (/^Claude_/i.test(d)) dirs.push(path.join(pk, d, 'LocalCache', 'Roaming', 'Claude'));
let good = 0, found = 0;
dirs.forEach((d, i) => {
  if (!fs.existsSync(d)) return;
  found++;
  const f = path.join(d, 'claude_desktop_config.json'), name = i ? 'Config (Store version)' : 'Config (standard)';
  let c;
  try { c = fs.existsSync(f) ? read(f) : {}; } catch { say(name, 'UNREADABLE, not changed'); return; }
  const want = { command: process.execPath, args: [server] }, cur = c.mcpServers?.['revit-mcp'];
  if (cur && cur.command && fs.existsSync(cur.command) && cur.args?.[0] === server) say(name, 'already linked');
  else { c.mcpServers = { ...c.mcpServers, 'revit-mcp': want }; save(f, c); say(name, 'link ADDED'); }
  good++;
});
if (!found) end('RESULT: Claude settings folder was not found.');

const reg = path.join(plug, 'Commands', 'commandRegistry.json');
try {
  const r = read(reg), c = (r.commands ?? r.Commands ?? []).find(x => x.commandName === 'send_code_to_revit');
  if (c && c.enabled !== false) say('Code command', 'enabled');
  else {
    say('Code command', 'disabled');
    const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
    const a = await rl.question('Enable it? It lets Claude run code in the open Revit file. Y/N: '); rl.close();
    if (/^y/i.test(a.trim())) {
      if (c) c.enabled = true;
      else (r.commands ??= []).push({ commandName: 'send_code_to_revit', description: 'Execute dynamic C# code in Revit', assemblyPath: 'RevitMCPCommandSet/{VERSION}/RevitMCPCommandSet.dll', enabled: true });
      save(reg, r); say('Code command', 'ENABLED');
    }
  }
} catch { say('Code command', 'could not be checked'); }

let port = 8080; try { port = parseInt(fs.readFileSync(path.join(plug, 'mcp-port.txt'), 'utf8')) || 8080; } catch {}
const on = await new Promise(r => { const s = net.connect(port, '127.0.0.1', () => { s.destroy(); r(true); }); s.on('error', () => r(false)); s.setTimeout(2000, () => { s.destroy(); r(false); }); });
say('Revit MCP Switch', on ? 'ON' : 'OFF');
end(good ? 'RESULT: Claude is linked. Now turn the Switch off/on in Revit and open Claude.' : 'RESULT: settings could not be updated. Check that claude_desktop_config.json is valid JSON.');
