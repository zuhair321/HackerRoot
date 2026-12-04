// DesktopSession — UI adapter for the visual workstation.
// Owns presentation state (window layout is client-side; topology layout lives here).
// Commands, files, packets, and missions go through the existing Game instance.

const Game = require('../index');
const fs = require('fs');
const os = require('os');
const path = require('path');
const crypto = require('crypto');

const SAVE_VERSION = 2;

class CaptureUI {
  constructor() {
    this.chunks = [];
  }

  render(text) {
    this.chunks.push(String(text));
  }

  clear() {
    this.chunks = [];
  }

  drain() {
    const text = this.chunks.join('').replace(/\n?> $/, '');
    this.chunks = [];
    return text;
  }
}

function formatMode(node) {
  const m = node.mode & 0o777;
  const bit = (mask, ch) => ((m & mask) ? ch : '-');
  return (node.type === 'dir' ? 'd' : '-')
    + bit(0o400, 'r') + bit(0o200, 'w') + bit(0o100, 'x')
    + bit(0o040, 'r') + bit(0o020, 'w') + bit(0o010, 'x')
    + bit(0o004, 'r') + bit(0o002, 'w') + bit(0o001, 'x');
}

function shortCwd(cwd, home) {
  if (cwd === home) return '~';
  if (home && cwd.startsWith(home + '/')) return '~' + cwd.slice(home.length);
  return cwd;
}

const DEVICE_TYPES = ['pc', 'laptop', 'server', 'switch', 'router', 'firewall', 'ap', 'printer', 'cloud'];

function computeSaveHash(payload) {
  return crypto.createHash('sha256').update(JSON.stringify(payload)).digest('hex');
}

function saveSlotPath(slot) {
  const dir = process.env.HACKERROOT_SAVE_PATH
    ? path.resolve(process.env.HACKERROOT_SAVE_PATH)
    : path.join(os.homedir(), '.hackerroot');
  return path.join(dir, `campaign-v${SAVE_VERSION}-slot${slot}.json`);
}

class DesktopSession {
  constructor() {
    this.ui = new CaptureUI();
    this.game = new Game({ ui: this.ui });
    this.ready = null;
    this.bootText = '';
    this.topology = null;
    this.currentSlot = 1;
    this.savePath = saveSlotPath(this.currentSlot);
    this.saveError = '';
    this.autoSaveEnabled = true;
  }

  async start() {
    if (!this.ready) {
      this.ready = this.game.init().then(() => {
        this.bootText = this.ui.drain();
        this.topology = seedTopology(this.game.networkEngine);
        this.loadSave(this.currentSlot);
        this.ui.clear();
        if (this.game.day <= 10) this.game.missionLoader.loadDay(this.game.day);
        else this.ui.render('Campaign Days 1–10 complete!\n');
        this.bootText = this.ui.drain();
      });
    }
    await this.ready;
    return this.snapshot();
  }

  snapshot() {
    const game = this.game;
    const pc = game.virtualComputer.state();
    const home = game.virtualComputer.users[pc.user].home;
    const mission = game.missionLoader.missions[game.day] || null;
    this.syncLiveDevices();
    let listing = [];
    let listError = '';
    try {
      listing = this.listEntries(pc.cwd);
    } catch (err) {
      listError = err.message;
    }
    return {
      day: game.day,
      saveVersion: SAVE_VERSION,
      saveError: this.saveError,
      currentSlot: this.currentSlot,
      running: game.running,
      autoSaveEnabled: this.autoSaveEnabled,
      user: pc.user,
      hostname: pc.hostname,
      home,
      cwd: pc.cwd,
      prompt: `${pc.user}@${pc.hostname}:${shortCwd(pc.cwd, home)}$ `,
      listing,
      listError,
      network: {
        summary: game.networkEngine.summary(),
        interfaces: game.networkEngine.ip(),
        routes: game.networkEngine.routes,
        dns: game.networkEngine.dns,
        sockets: game.networkEngine.ss()
      },
      packets: {
        capturing: game.packetEngine.capturing,
        count: game.packetEngine.count(),
        recent: game.packetEngine.list().slice(-20)
      },
      mission: mission ? {
        day: game.day,
        title: mission.title,
        objective: mission.objective,
        tasks: mission.tasks.map((task) => ({
          id: task.id,
          cmd: task.cmd,
          desc: task.desc,
          done: mission.completed.has(task.id)
        })),
        done: mission.completed.size,
        total: mission.tasks.length
      } : null,
      topology: this.publicTopology()
    };
  }

  listEntries(absPath) {
    return this.game.virtualComputer.list(absPath).map((entry) => ({
      name: entry.name,
      type: entry.type,
      mode: formatMode(entry),
      owner: entry.owner,
      group: entry.group,
      size: entry.size || 0
    })).sort((a, b) => {
      if (a.type !== b.type) return a.type === 'dir' ? -1 : 1;
      return a.name.localeCompare(b.name);
    });
  }

  async command(line) {
    await this.start();
    const trimmed = String(line || '');
    if (trimmed.trim() === 'exit' || trimmed.trim() === 'quit') {
      return {
        output: 'The desktop keeps this campaign session open. Close the terminal window instead.\n',
        session: this.snapshot()
      };
    }
    await this.game.handleInput(trimmed);
    if (!this.game.running) this.game.running = true;
    if (this.autoSaveEnabled) this.save(this.currentSlot);
    return { output: this.ui.drain(), session: this.snapshot() };
  }

  files(absPath) {
    const pc = this.game.virtualComputer;
    const target = pc.resolve(absPath || pc.cwd);
    const node = pc._getNode(target);
    if (!node || node.type !== 'dir') {
      const error = new Error(`Not a directory: ${target}`);
      error.status = 400;
      throw error;
    }
    return { path: target, entries: this.listEntries(target) };
  }

  readFile(absPath) {
    const pc = this.game.virtualComputer;
    const target = pc.resolve(absPath);
    return { path: target, content: pc.read(target) };
  }

  writeFile(absPath, content) {
    const pc = this.game.virtualComputer;
    const target = pc.resolve(absPath);
    pc.write(target, String(content ?? ''), false);
    if (this.autoSaveEnabled) this.save(this.currentSlot);
    return { path: target, session: this.snapshot() };
  }

  publicTopology() {
    return {
      devices: this.topology.devices.map((device) => ({ ...device })),
      links: this.topology.links.map((link) => ({ ...link })),
      issues: validateTopology(this.topology)
    };
  }

  syncLiveDevices() {
    if (!this.topology) return;
    const net = this.game.networkEngine;
    const live = {
      'pc-kali': { ip: net.interfaces.eth0.ip, mac: net.interfaces.eth0.mac },
      'ap-wlan': { ip: net.interfaces.wlan0.ip, mac: net.interfaces.wlan0.mac },
      'rtr-gw': {
        ip: net.dns['gateway.local'] || '192.168.1.1',
        mac: net.arpcache['192.168.1.1'] || ''
      },
      'srv-scan': {
        ip: net.dns['scanme.hackeroot.local'] || '',
        mac: net.arpcache['192.168.1.50'] || ''
      },
      'srv-target': {
        ip: net.dns['target.local'] || '',
        mac: net.arpcache['192.168.1.60'] || ''
      }
    };
    for (const device of this.topology.devices) {
      if (live[device.id]) {
        device.ip = live[device.id].ip;
        device.mac = live[device.id].mac;
        device.live = true;
      }
    }
  }

  topologyAction(body) {
    const op = body.op;
    const topo = this.topology;
    if (op === 'reset') {
      this.topology = seedTopology(this.game.networkEngine);
    } else if (op === 'add') {
      if (!DEVICE_TYPES.includes(body.type)) {
        const error = new Error('Unknown device type');
        error.status = 400;
        throw error;
      }
      const id = `dev-${topo.nextId++}`;
      topo.devices.push({
        id,
        type: body.type,
        name: `${body.type}-${topo.nextId}`,
        pingTarget: '',
        x: clamp(Number(body.x) || 160, 40, 1400),
        y: clamp(Number(body.y) || 160, 40, 800),
        ip: '',
        mac: '',
        notes: '',
        live: false
      });
    } else if (op === 'move') {
      const device = mustDevice(topo, body.id);
      device.x = clamp(Number(body.x), 24, 1500);
      device.y = clamp(Number(body.y), 24, 900);
    } else if (op === 'update') {
      const device = mustDevice(topo, body.id);
      if (typeof body.name === 'string') device.name = body.name.slice(0, 48);
      if (!device.live && typeof body.ip === 'string') device.ip = body.ip.trim().slice(0, 40);
      if (!device.live && typeof body.mac === 'string') device.mac = body.mac.trim().slice(0, 32);
      if (typeof body.notes === 'string') device.notes = body.notes.slice(0, 240);
    } else if (op === 'remove') {
      topo.devices = topo.devices.filter((device) => device.id !== body.id);
      topo.links = topo.links.filter((link) => link.a !== body.id && link.b !== body.id);
    } else if (op === 'connect') {
      mustDevice(topo, body.a);
      mustDevice(topo, body.b);
      if (body.a === body.b) {
        const error = new Error('A cable needs two different devices');
        error.status = 400;
        throw error;
      }
      const key = [body.a, body.b].sort().join('|');
      const exists = topo.links.some((link) => [link.a, link.b].sort().join('|') === key);
      if (!exists) {
        topo.links.push({ id: `link-${topo.nextId++}`, a: body.a, b: body.b, status: 'up' });
      }
    } else if (op === 'disconnect') {
      topo.links = topo.links.filter((link) => link.id !== body.id);
    } else if (op === 'link') {
      const link = topo.links.find((item) => item.id === body.id);
      if (!link) {
        const error = new Error('Cable not found');
        error.status = 404;
        throw error;
      }
      if (body.status === 'up' || body.status === 'down') link.status = body.status;
    } else {
      const error = new Error('Unknown topology action');
      error.status = 400;
      throw error;
    }
    this.save(this.currentSlot);
    return { topology: this.publicTopology(), session: this.snapshot() };
  }

  save(slot) {
    const slotPath = saveSlotPath(slot);
    const payload = {
      version: SAVE_VERSION,
      savedAt: new Date().toISOString(),
      day: this.game.day,
      currentSlot: slot,
      missions: Object.fromEntries(Object.entries(this.game.missionLoader.missions).map(([day, mission]) => [day, [...mission.completed]])),
      computer: this.game.virtualComputer.exportState(),
      network: {
        interfaces: this.game.networkEngine.interfaces,
        routes: this.game.networkEngine.routes,
        dns: this.game.networkEngine.dns,
        services: this.game.networkEngine.services,
        arpcache: this.game.networkEngine.arpcache,
        latency: this.game.networkEngine.latency
      },
      topology: this.topology
    };
    payload.hash = computeSaveHash(payload);
    try {
      fs.mkdirSync(path.dirname(slotPath), { recursive: true });
      const tempPath = `${slotPath}.tmp`;
      fs.writeFileSync(tempPath, JSON.stringify(payload, null, 2), { mode: 0o600 });
      fs.renameSync(tempPath, slotPath);
      this.savePath = slotPath;
      this.currentSlot = slot;
      this.saveError = '';
      return true;
    } catch (error) {
      this.saveError = `Could not save campaign: ${error.message}`;
      return false;
    }
  }

  loadSave(slot) {
    const slotPath = saveSlotPath(slot);
    if (!fs.existsSync(slotPath)) return false;
    try {
      const data = JSON.parse(fs.readFileSync(slotPath, 'utf8'));
      if (!data || data.version !== SAVE_VERSION) throw new Error('Save version is not supported');
      // Verify integrity hash
      const expectedHash = data.hash;
      const dataCopy = { ...data };
      delete dataCopy.hash;
      const actualHash = computeSaveHash(dataCopy);
      if (expectedHash && expectedHash !== actualHash) {
        throw new Error('Save file integrity check failed — file may be corrupted or tampered.');
      }
      this.game.virtualComputer.restoreState(data.computer);
      const network = data.network || {};
      for (const key of ['interfaces', 'routes', 'dns', 'services', 'arpcache', 'latency']) {
        if (network[key] && typeof network[key] === 'object') this.game.networkEngine[key] = network[key];
      }
      this.game.day = Number.isInteger(data.day) ? Math.max(1, Math.min(10, data.day)) : 1;
      for (const [day, completed] of Object.entries(data.missions || {})) {
        const mission = this.game.missionLoader.missions[day];
        if (mission && Array.isArray(completed)) {
          const validIds = new Set(mission.tasks.map((task) => task.id));
          mission.completed = new Set(completed.filter((id) => validIds.has(id)));
        }
      }
      if (data.topology && Array.isArray(data.topology.devices) && Array.isArray(data.topology.links)) {
        this.topology = data.topology;
      }
      this.currentSlot = slot;
      this.savePath = slotPath;
      this.syncLiveDevices();
      return true;
    } catch (error) {
      this.saveError = `Save could not be loaded: ${error.message}`;
      return false;
    }
  }

  listSaves() {
    const dir = path.dirname(saveSlotPath(1));
    const saves = [];
    if (!fs.existsSync(dir)) return saves;
    for (let slot = 1; slot <= 3; slot++) {
      const p = saveSlotPath(slot);
      if (fs.existsSync(p)) {
        try {
          const data = JSON.parse(fs.readFileSync(p, 'utf8'));
          saves.push({
            slot,
            day: data.day || 1,
            savedAt: data.savedAt || null,
            hashValid: data.hash === computeSaveHash({ ...data, hash: undefined })
          });
        } catch (e) {
          saves.push({ slot, day: null, savedAt: null, hashValid: false, corrupt: true });
        }
      } else {
        saves.push({ slot, day: null, savedAt: null, hashValid: false, empty: true });
      }
    }
    return saves;
  }

  newCampaign(slot) {
    if (fs.existsSync(saveSlotPath(slot))) fs.unlinkSync(saveSlotPath(slot));
    this.ready = null;
    this.ui.clear();
    this.game = new Game({ ui: this.ui });
    this.bootText = '';
    this.topology = null;
    this.currentSlot = slot;
    this.savePath = saveSlotPath(slot);
    this.saveError = '';
    return this.start().then((session) => ({ session, bootText: this.bootText }));
  }
}

function clamp(value, min, max) {
  const number = Number.isFinite(value) ? value : min;
  return Math.max(min, Math.min(max, number));
}

function mustDevice(topo, id) {
  const device = topo.devices.find((item) => item.id === id);
  if (!device) {
    const error = new Error('Device not found');
    error.status = 404;
    throw error;
  }
  return device;
}

function validateTopology(topo) {
  const issues = [];
  const names = new Map();
  for (const device of topo.devices) {
    const name = device.name.trim();
    if (!name) issues.push('A device is missing a name.');
    else if (names.has(name)) issues.push(`Duplicate name “${name}”.`);
    else names.set(name, true);
    if (device.ip && !isIpv4(device.ip)) issues.push(`${device.name || device.id}: address is not IPv4.`);
  }
  const seen = new Set();
  const ids = new Set(topo.devices.map((device) => device.id));
  for (const link of topo.links) {
    if (!ids.has(link.a) || !ids.has(link.b)) issues.push('A cable points at a missing device.');
    if (link.a === link.b) issues.push('A cable connects a device to itself.');
    const key = [link.a, link.b].sort().join('|');
    if (seen.has(key)) issues.push('Two cables join the same pair of devices.');
    seen.add(key);
  }
  return issues;
}

function isIpv4(value) {
  const parts = value.split('.');
  if (parts.length !== 4) return false;
  return parts.every((part) => /^\d{1,3}$/.test(part) && Number(part) <= 255);
}

function seedTopology(net) {
  return {
    nextId: 1,
    devices: [
      {
        id: 'pc-kali', type: 'pc', name: 'kali', pingTarget: net.interfaces.eth0.ip,
        x: 180, y: 340, ip: net.interfaces.eth0.ip, mac: net.interfaces.eth0.mac,
        notes: 'Player workstation. Addresses come from the campaign network simulation.', live: true
      },
      {
        id: 'ap-wlan', type: 'ap', name: 'wlan0', pingTarget: net.interfaces.wlan0.ip,
        x: 180, y: 140, ip: net.interfaces.wlan0.ip, mac: net.interfaces.wlan0.mac,
        notes: 'Wireless interface on the same workstation.', live: true
      },
      {
        id: 'sw-lan', type: 'switch', name: 'LAN-SW1', pingTarget: '',
        x: 460, y: 280, ip: '', mac: '',
        notes: 'Lab switch for the 192.168.1.0/24 segment.', live: false
      },
      {
        id: 'rtr-gw', type: 'router', name: 'gateway.local', pingTarget: 'gateway.local',
        x: 720, y: 150, ip: net.dns['gateway.local'] || '192.168.1.1',
        mac: net.arpcache['192.168.1.1'] || '',
        notes: 'Default gateway from the simulated routing table.', live: true
      },
      {
        id: 'srv-scan', type: 'server', name: 'scanme.hackeroot.local', pingTarget: 'scanme.hackeroot.local',
        x: 980, y: 220, ip: net.dns['scanme.hackeroot.local'] || '',
        mac: net.arpcache['192.168.1.50'] || '',
        notes: 'Fictional scan target. SSH, HTTP, HTTPS.', live: true
      },
      {
        id: 'srv-target', type: 'server', name: 'target.local', pingTarget: 'target.local',
        x: 980, y: 420, ip: net.dns['target.local'] || '',
        mac: net.arpcache['192.168.1.60'] || '',
        notes: 'Fictional mission target. FTP, HTTP, MySQL.', live: true
      }
    ],
    links: [
      { id: 'seed-1', a: 'pc-kali', b: 'sw-lan', status: 'up' },
      { id: 'seed-2', a: 'ap-wlan', b: 'sw-lan', status: 'up' },
      { id: 'seed-3', a: 'sw-lan', b: 'rtr-gw', status: 'up' },
      { id: 'seed-4', a: 'sw-lan', b: 'srv-scan', status: 'up' },
      { id: 'seed-5', a: 'sw-lan', b: 'srv-target', status: 'up' }
    ]
  };
}

module.exports = { DesktopSession, DEVICE_TYPES };

