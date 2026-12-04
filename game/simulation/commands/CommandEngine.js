// CommandEngine — Shell command parser & executor (Days 1–5)
// Routes commands to filesystem, network, or packet engines

const VirtualComputer = require('./../filesystem/VirtualComputer');

class CommandEngine {
  constructor(virtualComputer, networkEngine, packetEngine) {
    this.vc = virtualComputer;
    this.net = networkEngine;
    this.packets = packetEngine;
    this.history = [];
    this.maxHistory = 500;

    // Simulated apt repository
    this.packages = {
      'nmap': { version: '7.94', installed: false },
      'wireshark': { version: '4.0.0', installed: false },
      'tcpdump': { version: '4.99.1', installed: true },
      'curl': { version: '7.88.1', installed: true },
      'vim': { version: '9.0', installed: false },
      'git': { version: '2.43.0', installed: false }
    };
  }

  async execute(input) {
    this.history.push({ input, timestamp: Date.now() });
    if (this.history.length > this.maxHistory) this.history.shift();

    const parts = this._tokenize(input);
    if (parts.length === 0) return { output: '', prompt: true };

    const cmd = parts[0].toLowerCase();
    const args = parts.slice(1);

    try {
      switch (cmd) {
        // Day 1: Identity & Navigation
        case 'whoami': return { output: this.vc.currentUser, prompt: true };
        case 'id': return { output: `uid=${this._uid(this.vc.currentUser)}(${this.vc.currentUser}) gid=${this._gid(this.vc.currentUser)}(${this.vc.currentUser}) groups=${this._gid(this.vc.currentUser)}(${this.vc.currentUser}),${this._gid(this.vc.currentUser)}(adm),${this._gid(this.vc.currentUser)}(sudo)`, prompt: true };
        case 'groups': return { output: `${this.vc.currentUser} adm sudo`, prompt: true };
        case 'hostname': return { output: this.vc.hostname, prompt: true };
        case 'uname': return { output: 'Linux', prompt: true };
        case 'uname -a': return { output: 'Linux hackeroot 6.6.0-kali-amd64 #1 SMP Debian 6.6.26-1kali1 (2024) x86_64 GNU/Linux', prompt: true };
        case 'date': return { output: new Date().toString(), prompt: true };

        case 'pwd': return { output: this.vc.cwd, prompt: true };
        case 'ls': return this._cmdLs(args);
        case 'cd': return this._cmdCd(args);
        case 'tree': return this._cmdTree(args);
        case 'clear': return { output: '\x1b[2J\x1b[H\x1b[3J', prompt: true };
        case 'echo': return this._cmdEcho(args);

        // Day 1: File operations
        case 'mkdir': return this._cmdMkdir(args);
        case 'touch': return this._cmdTouch(args);
        case 'cp': return this._cmdCp(args);
        case 'mv': return this._cmdMv(args);
        case 'rm': return this._cmdRm(args);

        // Day 1: Read/edit
        case 'cat': return this._cmdCat(args);
        case 'head': return this._cmdHead(args);
        case 'tail': return this._cmdTail(args);
        case 'less': return this._cmdCat(args);
        case 'nano': return this._cmdNano(args);

        // Day 1: Search
        case 'find': return this._cmdFind(args);
        case 'grep': return this._cmdGrep(args);
        case 'wc': return this._cmdWc(args);

        // Day 2: Permissions
        case 'chmod': return this._cmdChmod(args);
        case 'chown': return this._cmdChown(args);
        case 'sudo': return this._cmdSudo(args);

        // Day 1: Packages
        case 'apt': return this._cmdApt(args);
        case 'dpkg': return this._cmdDpkg(args);

        // Day 1: Processes
        case 'ps': return this._cmdPs(args);
        case 'top': return this._cmdTop(args);
        case 'kill': return this._cmdKill(args);
        case 'systemctl': return this._cmdSystemctl(args);

        // Day 1: Storage
        case 'df': return this._cmdDf(args);
        case 'du': return this._cmdDu(args);
        case 'free': return this._cmdFree(args);

        // Day 3: Network inspection
        case 'ip': return this._cmdIp(args);
        case 'ping': return this._cmdPing(args);
        case 'ss': return this._cmdSs(args);
        case 'hostnamectl': return this._cmdHostnamectl(args);

        // Day 4: traceroute
        case 'traceroute': return this._cmdTraceroute(args);

        // Day 5: Packet capture
        case 'capture': return this._cmdCapture(args);
        case 'packets': return this._cmdPackets(args);
        case 'inspect': return this._cmdInspect(args);
        case 'tcpdump': return this._cmdTcpdump(args);

        // Day 1: Logs & help
        case 'journalctl': return this._cmdJournalctl(args);
        case 'history': return this._cmdHistory(args);
        case 'man': return this._cmdMan(args);
        case '--help':
        case 'help': return { output: 'Use `help` for game commands. `man <command>` for command manual.\n', prompt: true };

        default:
          return { output: `${cmd}: command not found`, prompt: true };
      }
    } catch (err) {
      return { output: err.message, prompt: true, error: true };
    }
  }

  _tokenize(input) {
    const tokens = [];
    let current = '';
    let inQuote = false;
    for (const ch of input) {
      if (ch === '"' || ch === "'") {
        inQuote = !inQuote;
        continue;
      }
      if (ch === ' ' && !inQuote) {
        if (current) { tokens.push(current); current = ''; }
        continue;
      }
      current += ch;
    }
    if (current) tokens.push(current);
    return tokens;
  }

  _uid(user) { return (this.vc.users[user] && this.vc.users[user].uid) || 1000; }
  _gid(user) { return (this.vc.users[user] && this.vc.users[user].gid) || 1000; }

  // ---- Day 1: Navigation ----
  _cmdLs(args) {
    const long = args.includes('-l');
    const all = args.includes('-a') || args.includes('-la') || args.includes('-al');
    const operand = args.find(arg => !arg.startsWith('-'));
    const target = operand ? this.vc.resolve(operand) : this.vc.cwd;
    const entries = this.vc.list(target);
    // Color codes: directory=blue, file=white
    const dirColor = '\x1b[34m';   // blue
    const fileColor = '\x1b[37m';  // white
    const reset = '\x1b[0m';
    if (long) {
      const lines = entries.map(e => {
        const type = e.type === 'dir' ? 'd' : '-';
        const mode = (e.mode & 0o777).toString(8).padStart(4, '0');
        const color = e.type === 'dir' ? dirColor : fileColor;
        const name = e.type === 'dir' ? e.name + '/' : e.name;
        return `${type}${mode}  ${e.owner}  ${e.group}  ${String(e.size || 0).padStart(5)}  ${color}${name}${reset}`;
      });
      const total = entries.reduce((sum, e) => sum + Math.ceil((e.size || 0) / 512), 0);
      return { output: `total ${total}\n` + lines.join('\n'), prompt: true };
    }
    // short format: colorized, column-like
    const items = entries.map(e => {
      const color = e.type === 'dir' ? dirColor : fileColor;
      const name = e.type === 'dir' ? e.name + '/' : e.name;
      return color + name + reset;
    });
    return { output: items.join('  ') || '', prompt: true };
  }

  _cmdCd(args) {
    if (!args.length) { this.vc.cwd = this.vc.users[this.vc.currentUser].home; return { output: '', prompt: true }; }
    const target = this.vc.resolve(args[0]);
    const node = this.vc._getNode(target);
    if (!node || node.type !== 'dir') throw new Error(`cd: ${args[0]}: No such directory`);
    if (!this.vc._hasPermission(node, 'read')) throw new Error(`cd: ${args[0]}: Permission denied`);
    this.vc.cwd = target;
    return { output: '', prompt: true };
  }

  _cmdTree(args) {
    const target = args.length ? this.vc.resolve(args[0]) : this.vc.cwd;
    const walk = (dirPath, prefix = '') => {
      const node = this.vc._getNode(dirPath);
      if (!node || node.type !== 'dir') return '';
      const children = Object.entries(node.children);
      let out = '';
      children.forEach(([name, child], i) => {
        const last = i === children.length - 1;
        out += `${prefix}${last ? '└── ' : '├── '}${name}${child.type === 'dir' ? '/' : ''}\n`;
        if (child.type === 'dir') {
          out += walk(path.join(dirPath, name), prefix + (last ? '    ' : '│   '));
        }
      });
      return out;
    };
    const path = require('path');
    return { output: target + '/\n' + walk(target), prompt: true };
  }

  // ---- Day 1: File ops ----
  _cmdMkdir(args) {
    if (!args.length) throw new Error('mkdir: missing operand');
    const target = this.vc.resolve(args[0]);
    this.vc.mkdir(target);
    return { output: '', prompt: true };
  }

  _cmdTouch(args) {
    if (!args.length) throw new Error('touch: missing file operand');
    const target = this.vc.resolve(args[0]);
    this.vc.touch(target);
    return { output: '', prompt: true };
  }

  _cmdCp(args) {
    if (args.length < 2) throw new Error('cp: missing file operand');
    this.vc.cp(this.vc.resolve(args[0]), this.vc.resolve(args[1]));
    return { output: '', prompt: true };
  }

  _cmdMv(args) {
    if (args.length < 2) throw new Error('mv: missing file operand');
    this.vc.mv(this.vc.resolve(args[0]), this.vc.resolve(args[1]));
    return { output: '', prompt: true };
  }

  _cmdRm(args) {
    if (!args.length) throw new Error('rm: missing operand');
    const recursive = args.includes('-r') || args.includes('-rf');
    const target = args.find(a => !a.startsWith('-'));
    this.vc.rm(this.vc.resolve(target), recursive);
    return { output: '', prompt: true };
  }

  // ---- Day 1: Read ----
  _cmdCat(args) {
    if (!args.length) throw new Error('cat: missing file operand');
    const content = this.vc.read(this.vc.resolve(args[0]));
    return { output: content, prompt: true };
  }

  _cmdEcho(args) {
    if (!args.length) return { output: '', prompt: true };
    const redirect = args.includes('>');
    const idx = args.indexOf('>');
    let text;
    if (redirect) {
      text = args.slice(0, idx).join(' ');
      const target = args[idx + 1];
      if (!target) throw new Error('echo: missing redirect target');
      this.vc.write(this.vc.resolve(target), text + '\n', false);
      return { output: '', prompt: true };
    }
    text = args.join(' ');
    return { output: text, prompt: true };
  }

  _cmdNano(args) {
    const target = args.length ? this.vc.resolve(args[0]) : this.vc.cwd + '/notes.txt';
    if (!this.vc.pathExists(target)) {
      this.vc.touch(target);
    }
    const content = this.vc.read(target);
    return { output: `nano: opened ${target}\n${content}`, prompt: true };
  }

  _cmdHead(args) {
    const n = args.find(a => a.startsWith('-n')) ? parseInt(args[args.indexOf('-n') + 1], 10) || 10 : 10;
    const target = args.find(a => !a.startsWith('-') && !a.startsWith('-n'));
    const content = this.vc.read(this.vc.resolve(target));
    const lines = content.split('\n').slice(0, n);
    return { output: lines.join('\n'), prompt: true };
  }

  _cmdTail(args) {
    const n = args.find(a => a.startsWith('-n')) ? parseInt(args[args.indexOf('-n') + 1], 10) || 10 : 10;
    const target = args.find(a => !a.startsWith('-') && !a.startsWith('-n'));
    const content = this.vc.read(this.vc.resolve(target));
    const lines = content.split('\n').slice(-n);
    return { output: lines.join('\n'), prompt: true };
  }

  // ---- Day 1: Search ----
  _cmdFind(args) {
    const target = args.length ? this.vc.resolve(args[0]) : this.vc.cwd;
    const results = [];
    const walk = (dirPath) => {
      const node = this.vc._getNode(dirPath);
      if (!node) return;
      for (const [name, child] of Object.entries(node.children)) {
        const abs = path.join(dirPath, name);
        results.push(abs);
        if (child.type === 'dir') walk(abs);
      }
    };
    const path = require('path');
    walk(target);
    return { output: results.join('\n'), prompt: true };
  }

  _cmdGrep(args) {
    const pattern = args[0];
    const target = args[1];
    if (!pattern || !target) throw new Error('grep: usage: grep <pattern> <file>');
    const content = this.vc.read(this.vc.resolve(target));
    const lines = content.split('\n').filter(l => l.includes(pattern));
    return { output: lines.join('\n'), prompt: true };
  }

  _cmdWc(args) {
    const target = args.find(a => !a.startsWith('-'));
    const content = this.vc.read(this.vc.resolve(target));
    const lines = content.split('\n').length;
    const words = content.split(/\s+/).filter(Boolean).length;
    const bytes = Buffer.byteLength(content);
    return { output: `${lines}  ${words}  ${bytes}  ${target}`, prompt: true };
  }

  // ---- Day 2: Permissions ----
  _cmdChmod(args) {
    if (args.length < 2) throw new Error('chmod: missing operand');
    const mode = parseInt(args[0], 8);
    if (isNaN(mode)) throw new Error('chmod: invalid mode');
    this.vc.chmod(this.vc.resolve(args[1]), mode);
    return { output: '', prompt: true };
  }

  _cmdChown(args) {
    if (args.length < 2) throw new Error('chown: missing operand');
    const owner = args[0];
    const group = args[1] || owner;
    this.vc.chown(this.vc.resolve(args[args.length - 1]), owner, group);
    return { output: '', prompt: true };
  }

  async _cmdSudo(args) {
    if (this.vc.currentUser === 'root') {
      // already root, just run
      return { output: 'sudo: already root\n', prompt: true };
    }
    if (this.vc.currentUser !== 'player') throw new Error('sudo: user not authorized');
    if (!args.length) return { output: '[sudo] password for player: (simulated — granted)', prompt: true };
    // Elevate only for this command, then restore the player's session.
    const originalUser = this.vc.currentUser;
    this.vc.currentUser = 'root';
    try {
      const result = await this.execute(args.join(' '));
      return { ...result, output: `[sudo] password for player: (simulated — granted)\n${result.output}` };
    } finally {
      this.vc.currentUser = originalUser;
    }
  }

  // ---- Day 1: Packages ----
  _cmdApt(args) {
    if (args[0] === 'list' && args[1] === '--installed') {
      const installed = Object.entries(this.packages).filter(([, p]) => p.installed).map(([n, p]) => `${n}/${p.version} installed`);
      return { output: installed.join('\n') || '(none)', prompt: true };
    }
    if (args[0] === 'install') {
      const pkg = args[1];
      if (!this.packages[pkg]) throw new Error(`apt: package '${pkg}' not found`);
      this.packages[pkg].installed = true;
      return { output: `Reading package lists... Done\nInstalling ${pkg}... Done\n`, prompt: true };
    }
    return { output: 'apt: simulated — use `apt list --installed` or `apt install <pkg>`\n', prompt: true };
  }

  _cmdDpkg(args) {
    if (args[0] === '-l') {
      const list = Object.entries(this.packages).map(([n, p]) => `${p.installed ? 'ii' : 'un'}  ${n}  ${p.version}`).join('\n');
      return { output: list, prompt: true };
    }
    return { output: 'dpkg: simulated\n', prompt: true };
  }

  // ---- Day 1: Processes ----
  _cmdPs() {
    return { output: '  PID TTY          TIME CMD\n  1  pts/0    00:00:00 bash\n  2  pts/0    00:00:00 ps', prompt: true };
  }

  _cmdTop() {
    return { output: 'top - simulated (press q to quit)\n%Cpu(s):  5.0 us,  2.0 si, 93.0 id\nMiB Mem :   2048.0 total,   1536.0 free\n  PID USER      PR  NI    VIRT    RES    SHR S  %CPU  %MEM TIME+ COMMAND\n    1 root      20   0   10240   2048   1024 S   0.0   0.1   0:00 bash', prompt: true };
  }

  _cmdKill(args) {
    return { output: `kill: ${args[0] || 'PID'}: (simulated — no real processes)\n`, prompt: true };
  }

  _cmdSystemctl(args) {
    return { output: 'systemctl: simulated — no real services\n', prompt: true };
  }

  // ---- Day 1: Storage ----
  _cmdDf() {
    return { output: 'Filesystem     1K-blocks  Used Available Use% Mounted on\noverlay        52428800  51200  52377600   1% /\ntmpfs           1048576       0   1048576   0% /tmp', prompt: true };
  }

  _cmdDu() {
    return { output: `0\t${this.vc.cwd}\n`, prompt: true };
  }

  _cmdFree() {
    return { output: '              total        used        free      shared  buff/cache   available\nMem:        2097152     524288    1572864           0            0    1572864', prompt: true };
  }

  // ---- Day 3: Network ----
  _cmdIp(args) {
    if (!args.length) return { output: this._ipAddr(), prompt: true };
    if (args[0] === 'addr' || args[0] === 'address') {
      const iface = args[1] || 'eth0';
      return { output: this._ipAddr(iface), prompt: true };
    }
    return { output: this._ipAddr(), prompt: true };
  }

  _ipAddr(iface) {
    const ifaces = iface ? [this.net.ip(iface)] : Object.values(this.net.ip());
    const lines = [];
    for (const ifc of ifaces) {
      const bits = this._cidrBits(ifc.mask);
      lines.push(`${ifc.name}: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast state ${ifc.state.toUpperCase()} group default qlen 1000`);
      lines.push(`    link/ether ${ifc.mac} brd ff:ff:ff:ff:ff:ff`);
      lines.push(`    inet ${ifc.ip}/${bits} brd ${this._broadcast(ifc.ip, ifc.mask)} scope global ${ifc.name}`);
      lines.push(`       valid_lft forever preferred_lft forever`);
      lines.push('');
    }
    return lines.join('\n');
  }

  _cidrBits(mask) {
    return mask.split('.').reduce((bits, octet) => bits + parseInt(octet, 10).toString(2).split('0').join('').length, 0);
  }

  _broadcast(ip, mask) {
    const n = ((this.net._ipToNum(ip) | ~this.net._ipToNum(mask)) >>> 0);
    return [ (n >>> 24) & 0xFF, (n >>> 16) & 0xFF, (n >>> 8) & 0xFF, n & 0xFF ].join('.');
  }

  _cmdPing(args) {
    if (!args.length) throw new Error('ping: usage: ping <host>');
    const result = this.net.ping(args[0]);
    // Inject capture packets if capturing
    if (this.packets.capturing) {
      this.packets.inject({ srcIP: this.net.interfaces.eth0.ip, dstIP: result.ip, protocol: 'ICMP', payload: 'ICMP Echo Request' });
      this.packets.inject({ srcIP: result.ip, dstIP: this.net.interfaces.eth0.ip, protocol: 'ICMP', payload: 'ICMP Echo Reply' });
    }
    const lines = [`PING ${result.target} (${result.ip}) 56(84) bytes of data.`];
    for (let i = 0; i < (result.received || 0); i++) {
      lines.push(`64 bytes from ${result.ip} (${result.ip}): icmp_seq=${i + 1} ttl=${result.ttl} time=${result.rtt}`);
    }
    lines.push('');
    lines.push(`--- ${result.target} ping statistics ---`);
    lines.push(`${result.packets} packets transmitted, ${result.received} received, ${result.packetLoss}% packet loss, time ${result.packets * 1000}ms`);
    if (result.received > 0) {
      lines.push(`rtt min/avg/max/mdev = ${result.min}/${result.avg}/${result.max}/${Math.round((result.max - result.min) / 2)}ms`);
    }
    return { output: lines.join('\n'), prompt: true };
  }

  _cmdSs() {
    const sockets = this.net.ss();
    const lines = ['Netid  State      Recv-Q Send-Q Local Address:Port               Peer Address:Port'];
    for (const s of sockets) {
      lines.push(`tcp  LISTEN     0      128    ${s.localAddress}:${s.localPort}              *:*`);
    }
    return { output: lines.join('\n'), prompt: true };
  }

  _cmdHostnamectl() {
    return { output: `Static hostname: ${this.vc.hostname}\nIcon name: computer-virtual\nOperating System: Kali GNU/Linux\nKernel: Linux 6.6.0-kali-amd64\nArchitecture: x86_64`, prompt: true };
  }

  // ---- Day 4: traceroute ----
  _cmdTraceroute(args) {
    if (!args.length) throw new Error('traceroute: usage: traceroute <host>');
    const result = this.net.traceroute(args[0]);
    const lines = [`traceroute to ${result.target} (${result.ip}), 30 hops max, 60 byte packets`];
    result.hops.forEach(h => {
      lines.push(`${h.hop}  ${h.ip} (${h.host})  ${h.rtt}ms  ${h.rtt}ms  ${h.rtt}ms`);
    });
    return { output: lines.join('\n'), prompt: true };
  }

  // ---- Day 5: Packet capture ----
  _cmdCapture(args) {
    if (args[0] === 'start') {
      const res = this.packets.start();
      return { output: `tcpdump: listening on eth0, link-type EN10MB (Ethernet), capture size 262144 bytes\n`, prompt: true };
    }
    if (args[0] === 'stop') {
      const res = this.packets.stop();
      return { output: `${res.packets} packets captured\n`, prompt: true };
    }
    return { output: 'capture: usage: capture start | capture stop\n', prompt: true };
  }

  _cmdPackets(args) {
    const filter = args[0];
    const list = this.packets.list(filter);
    const lines = list.map(p => `${p.timestamp}  ${p.srcMAC} > ${p.dstMAC}  ${p.protocol}  ${p.srcIP}:${p.srcPort || '*'} > ${p.dstIP}:${p.dstPort || '*'}  ${p.size} bytes`);
    return { output: lines.join('\n') || '(no packets captured — run `capture start` first)', prompt: true };
  }

  _cmdInspect(args) {
    const index = parseInt(args[0], 10);
    if (isNaN(index)) throw new Error('inspect: usage: inspect <packet index>');
    const detail = this.packets.inspect(index - 1);
    if (!detail) return { output: 'inspect: packet not found', prompt: true };
    return { output: JSON.stringify(detail, null, 2), prompt: true };
  }

  _cmdTcpdump(args) {
    if (args[0] === '-c' && args[1]) {
      const count = parseInt(args[1], 10);
      const list = this.packets.list().slice(0, count);
      const lines = list.map(p => `${p.timestamp} IP ${p.srcIP} > ${p.dstIP}: ${p.protocol} ${p.srcPort || ''} > ${p.dstPort || ''}`);
      return { output: lines.join('\n'), prompt: true };
    }
    return { output: 'tcpdump: simulated — use `capture start`, `packets`, `inspect <n>`\n', prompt: true };
  }

  // ---- Day 1: Logs & help ----
  _cmdJournalctl(args) {
    return { output: 'journalctl: simulated — no system logs available\n', prompt: true };
  }

  _cmdHistory() {
    return { output: this.history.map((h, i) => `${i + 1}  ${h.input}`).join('\n'), prompt: true };
  }

  _cmdMan(args) {
    const manuals = {
      ls: 'ls — list directory contents',
      cd: 'cd — change directory',
      cat: 'cat — concatenate and display files',
      chmod: 'chmod — change file permissions',
      chown: 'chown — change file owner',
      ping: 'ping — send ICMP echo requests',
      ip: 'ip — show network interfaces',
      ss: 'ss — show sockets',
      traceroute: 'traceroute — trace route to host',
      capture: 'capture — start/stop packet capture',
      packets: 'packets — list captured packets',
      inspect: 'inspect — show packet details',
      sudo: 'sudo — execute command as another user'
    };
    const man = manuals[args[0]];
    if (!man) return { output: `man: no manual entry for ${args[0] || ''}`, prompt: true };
    return { output: man, prompt: true };
  }
}

module.exports = CommandEngine;
