// MissionLoader — Days 1–10 campaign missions (single-player)
const path = require('path');
const fs = require('fs');

class MissionLoader {
  constructor(game) {
    this.game = game;
    this.missions = this._defineMissions();
  }

  _defineMissions() {
    return {
      // ── Day 01 — First Contact ─────────────────────────────────────
      1: {
        title: 'First Contact',
        objective: 'Explore the Kali Linux workstation. Run basic CLI commands: whoami, pwd, ls, cd, mkdir, touch, cat.',
        tasks: [
          { id: 'whoami', cmd: 'whoami', desc: 'Confirm your user identity' },
          { id: 'pwd', cmd: 'pwd', desc: 'Show your current directory' },
          { id: 'ls', cmd: 'ls', desc: 'List files in current directory' },
          { id: 'mkdir', cmd: 'mkdir lab1', desc: 'Create a directory named lab1' },
          { id: 'touch', cmd: 'touch lab1/notes.txt', desc: 'Create a file named notes.txt' },
          { id: 'cat', cmd: 'cat lab1/notes.txt', desc: 'Read the file contents' }
        ],
        completed: new Set()
      },
      // ── Day 02 — System Explorer ───────────────────────────────────
      2: {
        title: 'System Explorer',
        objective: 'Work with the Linux filesystem and permissions. Create files, change permissions with chmod, inspect ownership.',
        tasks: [
          { id: 'touch2', cmd: 'touch lab1/secret.txt', desc: 'Create secret.txt' },
          { id: 'chmod', cmd: 'chmod 600 lab1/secret.txt', desc: 'Set secret.txt to owner read/write only' },
          { id: 'ls2', cmd: 'ls lab1/', desc: 'Verify secret.txt exists with new permissions' },
          { id: 'chown', cmd: 'sudo chown root lab1/secret.txt', desc: 'Change owner to root (requires sudo)' }
        ],
        completed: new Set()
      },
      // ── Day 03 — The Network ───────────────────────────────────────
      3: {
        title: 'The Network',
        objective: 'Inspect network configuration. Check IP, MAC, DNS, and listening ports.',
        tasks: [
          { id: 'ip', cmd: 'ip addr eth0', desc: 'View eth0 interface details' },
          { id: 'hostnamectl', cmd: 'hostnamectl', desc: 'View system and network identity' },
          { id: 'ss', cmd: 'ss', desc: 'List listening network ports' },
          { id: 'ping', cmd: 'ping gateway.local', desc: 'Ping the local gateway' }
        ],
        completed: new Set()
      },
      // ── Day 04 — Network Tools ─────────────────────────────────────
      4: {
        title: 'Network Tools',
        objective: 'Use network diagnostic tools: ip, ss, traceroute.',
        tasks: [
          { id: 'ip2', cmd: 'ip addr', desc: 'Show all interfaces' },
          { id: 'ss2', cmd: 'ss', desc: 'Confirm listening network ports' },
          { id: 'traceroute', cmd: 'traceroute scanme.hackeroot.local', desc: 'Trace route to external target' },
          { id: 'ping2', cmd: 'ping target.local', desc: 'Ping the security target' }
        ],
        completed: new Set()
      },
      // ── Day 05 — Packet Hunter ─────────────────────────────────────
      5: {
        title: 'Packet Hunter',
        objective: 'Capture and inspect network packets using tcpdump-style tools.',
        tasks: [
          { id: 'capture', cmd: 'capture start', desc: 'Start packet capture on eth0' },
          { id: 'ping', cmd: 'ping target.local', desc: 'Generate traffic while capturing' },
          { id: 'packets', cmd: 'packets', desc: 'List captured packets' },
          { id: 'inspect', cmd: 'inspect 1', desc: 'Inspect the first packet in detail' },
          { id: 'stop', cmd: 'capture stop', desc: 'Stop packet capture' }
        ],
        completed: new Set()
      },
      // ── Day 06 — Recon Begins ──────────────────────────────────────
      6: {
        title: 'Recon Begins',
        objective: 'Use Nmap to map open ports and services on the fictional scan target.',
        tasks: [
          { id: 'nmap', cmd: 'nmap -sV scanme.hackeroot.local', desc: 'Run service version scan on scan target' },
          { id: 'nmap_ping', cmd: 'nmap -sn 192.168.1.0/24', desc: 'Ping-scan the local subnet for live hosts' },
          { id: 'nmap_ports', cmd: 'nmap -p 1-1000 target.local', desc: 'Scan the first 1000 ports on target.local' },
          { id: 'nmap_os', cmd: 'nmap -O scanme.hackeroot.local', desc: 'Attempt OS fingerprinting on scan target' }
        ],
        completed: new Set()
      },
      // ── Day 07 — First Assessment ──────────────────────────────────
      7: {
        title: 'First Assessment',
        objective: 'Perform a structured network reconnaissance assessment and document findings.',
        tasks: [
          { id: 'recon_list', cmd: 'nmap -sV -p- scanme.hackeroot.local', desc: 'Full port version scan on scan target' },
          { id: 'recon_dns', cmd: 'nslookup scanme.hackeroot.local', desc: 'Resolve DNS for scan target' },
          { id: 'recon_whois', cmd: 'whois scanme.hackeroot.local', desc: 'Query WHOIS record for target domain' },
          { id: 'recon_report', cmd: 'cat lab1/recon_notes.txt', desc: 'Read your recon notes file' }
        ],
        completed: new Set()
      },
      // ── Day 08 — Web Foundations ───────────────────────────────────
      8: {
        title: 'Web Foundations',
        objective: 'Inspect HTTP/HTTPS traffic, headers, and status codes on the fictional web target.',
        tasks: [
          { id: 'web_http', cmd: 'curl -I http://scanme.hackeroot.local', desc: 'Fetch HTTP headers from scan target' },
          { id: 'web_https', cmd: 'curl -kI https://scanme.hackeroot.local', desc: 'Fetch HTTPS headers from scan target' },
          { id: 'web_status', cmd: 'curl -s -o /dev/null -w "%{http_code}" http://target.local', desc: 'Check HTTP status code on target.local' },
          { id: 'web_header', cmd: 'curl -sI http://scanme.hackeroot.local | grep -i server', desc: 'Extract the Server header value' }
        ],
        completed: new Set()
      },
      // ── Day 09 — Web Investigation ─────────────────────────────────
      9: {
        title: 'Web Investigation',
        objective: 'Inspect simulated browser developer tools: elements, network tab, cookies, and storage.',
        tasks: [
          { id: 'web_elements', cmd: 'cat lab1/web_elements.html', desc: 'Read captured DOM snapshot' },
          { id: 'web_network', cmd: 'cat lab1/web_network.log', desc: 'Read captured network request log' },
          { id: 'web_cookies', cmd: 'cat lab1/web_cookies.txt', desc: 'Read captured cookie values' },
          { id: 'web_storage', cmd: 'cat lab1/web_storage.json', desc: 'Read captured browser storage JSON' }
        ],
        completed: new Set()
      },
      // ── Day 10 — Directory Discovery ───────────────────────────────
      10: {
        title: 'Directory Discovery',
        objective: 'Perform web content discovery against the fictional web target using simulated tools.',
        tasks: [
          { id: 'web_dir', cmd: 'gobuster dir -u http://scanme.hackeroot.local -w /usr/share/wordlists/dirb/common.txt', desc: 'Run directory discovery on scan target' },
          { id: 'web_robots', cmd: 'curl -s http://scanme.hackeroot.local/robots.txt', desc: 'Fetch robots.txt from scan target' },
          { id: 'web_sitemap', cmd: 'curl -s http://scanme.hackeroot.local/sitemap.xml', desc: 'Fetch sitemap.xml from scan target' },
          { id: 'web_hidden', cmd: 'curl -sI http://scanme.hackeroot.local/.hidden', desc: 'Probe for hidden directory on scan target' }
        ],
        completed: new Set()
      }
    };
  }

  async loadDay(day) {
    const mission = this.missions[day];
    if (!mission) throw new Error(`No mission defined for day ${day}`);

    this.game.ui.render(`\n╔═════════════════════════════════════════════════════════════╗`);
    this.game.ui.render(`║  DAY ${day}: ${mission.title.padEnd(40)}║`);
    this.game.ui.render(`╚═════════════════════════════════════════════════════════════╝`);
    this.game.ui.render(`\nObjective: ${mission.objective}\n`);
    this.game.ui.render('Tasks:\n');
    mission.tasks.forEach((t, i) => {
      const done = mission.completed.has(t.id) ? '[✓]' : '[ ]';
      this.game.ui.render(`  ${i + 1}. ${done} ${t.desc}  →  ${t.cmd}\n`);
    });
    this.game.ui.render('\n> ');
  }

  checkTask(day, input, result) {
    const mission = this.missions[day];
    if (!mission) return false;

    const normalize = value => value.trim().replace(/\s+/g, ' ').toLowerCase();
    const actual = normalize(input);
    const task = mission.tasks.find(t => !mission.completed.has(t.id));
    if (!task) return false;

    // Only validate when the command produced output without error.
    if (!result || result.error) return false;

    // Allow exact command match OR state-based validation.
    const exactMatch = normalize(task.cmd) === actual;
    const stateOk = this._validateState(day, task, actual);
    if (!exactMatch && !stateOk) return false;

    mission.completed.add(task.id);
    this.game.ui.render(`\n✓ Task complete: ${task.desc}\n`);
    if (mission.completed.size === mission.tasks.length) {
      this.game.ui.render(`\n╔═════════════════════════════════════════════════════════════╗`);
      this.game.ui.render(`║  DAY ${day} COMPLETE — ${mission.title}                      ║`);
      this.game.ui.render(`╚═════════════════════════════════════════════════════════════╝\n`);
      this.game.day = day + 1;
      if (this.missions[this.game.day]) {
        this.game.ui.render('Loading the next mission...\n');
        this.loadDay(this.game.day);
      } else {
        this.game.ui.render('Campaign Days 1–10 complete!\n');
      }
    }
    return true;
  }

  _validateState(day, task, actual) {
    const vc = this.game.virtualComputer;
    const net = this.game.networkEngine;
    const pk = this.game.packetEngine;
    const [cmd, ...args] = actual.split(' ');

    // Day 1 — First Contact
    if (day === 1) {
      if (task.id === 'whoami') return vc.currentUser === 'player';
      if (task.id === 'pwd') return vc.cwd === '/home/player';
      if (task.id === 'ls') return vc.pathIsDir(vc.cwd);
      if (task.id === 'mkdir') return vc.pathIsDir('/home/player/lab1');
      if (task.id === 'touch') return vc.pathIsFile('/home/player/lab1/notes.txt');
      if (task.id === 'cat') return vc.pathContent('/home/player/lab1/notes.txt') !== null;
    }

    // Day 2 — System Explorer
    if (day === 2) {
      if (task.id === 'touch2') return vc.pathIsFile('/home/player/lab1/secret.txt');
      if (task.id === 'chmod') return vc.pathMode('/home/player/lab1/secret.txt') === 0o600;
      if (task.id === 'ls2') return vc.pathIsDir('/home/player/lab1');
      if (task.id === 'chown') return vc.pathOwner('/home/player/lab1/secret.txt') === 'root';
    }

    // Day 3 — The Network
    if (day === 3) {
      if (task.id === 'ip') return net.interfaceUp('eth0') && net.interfaceIp('eth0') === '192.168.1.10';
      if (task.id === 'hostnamectl') return vc.hostname === 'kali';
      if (task.id === 'ss') return net.ss().length > 0;
      if (task.id === 'ping') return net.hostReachable('192.168.1.1');
    }

    // Day 4 — Network Tools
    if (day === 4) {
      if (task.id === 'ip2') return net.interfaceUp('eth0');
      if (task.id === 'ss2') return net.ss().length > 0;
      if (task.id === 'traceroute') return net.routeExists('192.168.1.50');
      if (task.id === 'ping2') return net.hostReachable('192.168.1.60');
    }

    // Day 5 — Packet Hunter
    if (day === 5) {
      if (task.id === 'capture') return pk.capturing;
      if (task.id === 'ping') return net.hostReachable('192.168.1.60');
      if (task.id === 'packets') return pk.count() > 0;
      if (task.id === 'inspect') {
        const n = Number(args[0]);
        return Number.isFinite(n) && !!pk.inspect(n - 1);
      }
      if (task.id === 'stop') return !pk.capturing;
    }

    // Day 6 — Recon Begins
    if (day === 6) {
      if (task.id === 'nmap') return net.hostReachable('192.168.1.50');
      if (task.id === 'nmap_ping') return net.interfaceUp('eth0');
      if (task.id === 'nmap_ports') return net.hostReachable('192.168.1.60');
      if (task.id === 'nmap_os') return net.hostReachable('192.168.1.50');
    }

    // Day 7 — First Assessment
    if (day === 7) {
      if (task.id === 'recon_list') return net.hostReachable('192.168.1.50');
      if (task.id === 'recon_dns') return net.dns['scanme.hackeroot.local'] !== undefined;
      if (task.id === 'recon_whois') return net.hostReachable('192.168.1.50');
      if (task.id === 'recon_report') return vc.pathIsFile('/home/player/lab1/recon_notes.txt');
    }

    // Day 8 — Web Foundations
    if (day === 8) {
      if (task.id === 'web_http') return net.hostReachable('192.168.1.50');
      if (task.id === 'web_https') return net.hostReachable('192.168.1.50');
      if (task.id === 'web_status') return net.hostReachable('192.168.1.60');
      if (task.id === 'web_header') return net.hostReachable('192.168.1.50');
    }

    // Day 9 — Web Investigation
    if (day === 9) {
      if (task.id === 'web_elements') return vc.pathIsFile('/home/player/lab1/web_elements.html');
      if (task.id === 'web_network') return vc.pathIsFile('/home/player/lab1/web_network.log');
      if (task.id === 'web_cookies') return vc.pathIsFile('/home/player/lab1/web_cookies.txt');
      if (task.id === 'web_storage') return vc.pathIsFile('/home/player/lab1/web_storage.json');
    }

    // Day 10 — Directory Discovery
    if (day === 10) {
      if (task.id === 'web_dir') return net.hostReachable('192.168.1.50');
      if (task.id === 'web_robots') return net.hostReachable('192.168.1.50');
      if (task.id === 'web_sitemap') return net.hostReachable('192.168.1.50');
      if (task.id === 'web_hidden') return net.hostReachable('192.168.1.50');
    }

    return false;
  }
}

module.exports = MissionLoader;
