// Checks and repairs the link between Claude Desktop and the Revit MCP add-in. Prints no config contents.
import fs from 'node:fs'; import path from 'node:path'; import net from 'node:net';
import { execSync } from 'node:child_process'; import readline from 'node:readline/promises';
const roam = process.env.APPDATA, local = process.env.LOCALAPPDATA;
const say = (k, v) => console.log(k.padEnd(30, '.') + ' ' + v);
const read = f => JSON.parse(fs.readFileSync(f, 'utf8').replace(/^\uFEFF/, '') || '{}');
const stamp = new Date().toISOString().replace(/[-:T]/g, '').slice(0, 14);
const save = (f, o) => { if (fs.existsSync(f)) fs.copyFileSync(f, `${f}.${stamp}.bak`); fs.writeFileSync(f, JSON.stringify(o, null, 2)); };
const end = m => { console.log('\n' + m); process.exit(0); };

// The server part is the same for every Revit version and finds the open one by itself,
// so Claude needs a single link, whichever versions are installed.
const plugOf = y => path.join(roam, 'Autodesk', 'Revit', 'Addins', y, 'revit_mcp_plugin');
const serverOf = y => path.join(plugOf(y), 'Commands', 'RevitMCPCommandSet', 'server', 'build', 'index.js');
const years = ['2027', '2026', '2025', '2024', '2023'].filter(y => fs.existsSync(serverOf(y)));
say('Add-in files', years.length ? 'OK (Revit ' + years.join(', ') + ')' : 'MISSING');
if (!years.length) end('RESULT: the add-in is not installed. Run INSTALL.bat first.');
const nodeOf = y => { const n = path.join(plugOf(y), 'Commands', 'RevitMCPCommandSet', 'server', 'runtime', 'node.exe'); return fs.existsSync(n) ? n : process.execPath; };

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
  const want = { command: nodeOf(years[0]), args: [serverOf(years[0])] }, cur = c.mcpServers?.['revit-mcp'];
  if (cur && cur.command && fs.existsSync(cur.command) && years.some(y => serverOf(y) === cur.args?.[0])) say(name, 'already linked');
  else { c.mcpServers = { ...c.mcpServers, 'revit-mcp': want }; save(f, c); say(name, 'link ADDED'); }
  good++;
});
if (!found) end('RESULT: Claude settings folder was not found.');

const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
for (const y of years) {
  const reg = path.join(plugOf(y), 'Commands', 'commandRegistry.json'), label = `Code command (${y})`;
  try {
    const r = read(reg), c = (r.commands ?? r.Commands ?? []).find(x => x.commandName === 'send_code_to_revit');
    if (c && c.enabled !== false) { say(label, 'enabled'); continue; }
    say(label, 'disabled');
    const a = await rl.question(`Enable it for Revit ${y}? It lets Claude run code in the open Revit file. Y/N: `);
    if (!/^y/i.test(a.trim())) continue;
    if (c) c.enabled = true;
    else (r.commands ??= []).push({ commandName: 'send_code_to_revit', description: 'Execute dynamic C# code in Revit', assemblyPath: 'RevitMCPCommandSet/{VERSION}/RevitMCPCommandSet.dll', enabled: true });
    save(reg, r); say(label, 'ENABLED');
  } catch { say(label, 'could not be checked'); }
}
rl.close();

let port = 8080; for (const y of years) try { port = parseInt(fs.readFileSync(path.join(plugOf(y), 'mcp-port.txt'), 'utf8')) || 8080; break; } catch {}
const on = await new Promise(r => { const s = net.connect(port, '127.0.0.1', () => { s.destroy(); r(true); }); s.on('error', () => r(false)); s.setTimeout(2000, () => { s.destroy(); r(false); }); });
say('Revit MCP Switch', on ? 'ON' : 'OFF');
end(good ? 'RESULT: Claude is linked. Now turn the Switch off/on in Revit and open Claude.' : 'RESULT: settings could not be updated. Check that claude_desktop_config.json is valid JSON.');
