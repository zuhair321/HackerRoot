// NetworkEngine — Simulated network layer (Days 3–4)
// IP, MAC, DNS, ports, interfaces, routing, ping, traceroute, ss

const { v4: uuidv4 } = require('uuid');

class NetworkEngine {
  constructor() {
    this.interfaces = {
      eth0: {
        name: 'eth0',
        mac: '00:1a:2b:3c:4d:5e',
        ip: '192.168.1.10',
        mask: '255.255.255.0',
        gateway: '192.168.1.1',
        state: 'up',
        speed: '1000Mbps'
      },
      lo: {
        name: 'lo',
        mac: '00:00:00:00:00:00',
        ip: '127.0.0.1',
        mask: '255.0.0.0',
        gateway: '',
        state: 'up',
        speed: '10Gbps'
      },
      wlan0: {
        name: 'wlan0',
        mac: 'aa:bb:cc:dd:ee:ff',
        ip: '192.168.1.15',
        mask: '255.255.255.0',
        gateway: '192.168.1.1',
        state: 'up',
        speed: '150Mbps'
      }
    };

    this.routes = [
      { dest: '192.168.1.0', mask: '255.255.255.0', gateway: '0.0.0.0', iface: 'eth0' },
      { dest: '127.0.0.0', mask: '255.0.0.0', gateway: '0.0.0.0', iface: 'lo' },
      { dest: '0.0.0.0', mask: '0.0.0.0', gateway: '192.168.1.1', iface: 'eth0' }
    ];

    this.dns = {
      'scanme.hackeroot.local': '192.168.1.50',
      'target.local': '192.168.1.60',
      'gateway.local': '192.168.1.1',
      'router.local': '192.168.1.1'
    };

    this.services = {
      '192.168.1.50': { 22: 'SSH', 80: 'HTTP', 443: 'HTTPS' },
      '192.168.1.60': { 21: 'FTP', 80: 'HTTP', 3306: 'MySQL' },
      '192.168.1.1': { 22: 'SSH', 80: 'HTTP' },
      '127.0.0.1': { 22: 'SSH', 80: 'HTTP' }
    };

    this.arpcache = {
      '192.168.1.1': '00:11:22:33:44:55',
      '192.168.1.50': 'aa:bb:cc:dd:ee:01',
      '192.168.1.60': 'aa:bb:cc:dd:ee:02'
    };

    this.latency = {
      '192.168.1.1': 2,
      '192.168.1.50': 15,
      '192.168.1.60': 42,
      '127.0.0.1': 0
    };
  }

  summary() {
    const up = Object.values(this.interfaces).filter(i => i.state === 'up').map(i => i.name).join(', ');
    return `Interfaces: ${up || 'none'}`;
  }

  ip(addr) {
    if (!addr) return Object.values(this.interfaces);
    const iface = this.interfaces[addr];
    if (!iface) throw new Error(`ip: device '${addr}' does not exist`);
    return iface;
  }

  dnsLookup(host) {
    const ip = this.dns[host];
    if (!ip) throw new Error(`ping: ${host}: Name or service not known`);
    return ip;
  }

  resolveMac(ip) {
    return this.arpcache[ip] || '00:00:00:00:00:00';
  }

  getRoute(destIp) {
    let best = null;
    for (const route of this.routes) {
      if (this._ipMatches(destIp, route.dest, route.mask)) {
        if (!best || this._cidrBits(route.mask) > this._cidrBits(best.mask)) {
          best = route;
        }
      }
    }
    return best;
  }

  _ipMatches(ip, net, mask) {
    const ipNum = this._ipToNum(ip);
    const netNum = this._ipToNum(net);
    const maskNum = this._ipToNum(mask);
    return (ipNum & maskNum) === (netNum & maskNum);
  }

  _cidrBits(mask) {
    return mask.split('.').map(octet => parseInt(octet, 10).toString(2).split('1').join('').length === 0 ? 0 : 32 - mask.split('.').map(octet => parseInt(octet, 10).toString(2).split('0').length).join('')).reduce((a, b) => a + b, 0);
  }

  _ipToNum(ip) {
    return ip.split('.').reduce((num, octet) => (num << 8) + parseInt(octet, 10), 0) >>> 0;
  }

  ping(target) {
    let ip;
    try {
      ip = this.dnsLookup(target);
    } catch (e) {
      // try raw IP
      const parts = target.split('.');
      if (parts.length === 4 && parts.every(p => !isNaN(parseInt(p, 10)) && parseInt(p, 10) >= 0 && parseInt(p, 10) <= 255)) {
        ip = target;
      } else {
        throw new Error(`ping: ${target}: Name or service not known`);
      }
    }

    const latency = this.latency[ip] || 100;
    const loss = Math.random() < 0.1 ? 100 : 0;
    const ttl = 64;

    return {
      target,
      ip,
      packets: 4,
      received: loss === 100 ? 0 : 4,
      packetLoss: loss,
      min: latency,
      avg: latency + Math.floor(Math.random() * 5),
      max: latency + Math.floor(Math.random() * 10),
      ttl,
      rtt: `${latency}ms`
    };
  }

  traceroute(target) {
    let ip;
    try {
      ip = this.dnsLookup(target);
    } catch (e) {
      const parts = target.split('.');
      if (parts.length === 4 && parts.every(p => !isNaN(parseInt(p, 10)))) {
        ip = target;
      } else {
        throw new Error(`traceroute: ${target}: Name or service not known`);
      }
    }

    const hops = [];
    const hopCount = ip === '192.168.1.50' ? 2 : ip === '192.168.1.60' ? 4 : 1;
    let currentTime = 0;

    for (let h = 1; h <= hopCount; h++) {
      const hopIp = h === hopCount ? ip : `192.168.1.${Math.floor(Math.random() * 254) + 1}`;
      const rtt = Math.floor(Math.random() * 20) + 5;
      currentTime += rtt;
      hops.push({
        hop: h,
        ip: hopIp,
        rtt,
        host: this._reverseDns(hopIp)
      });
    }

    return { target, ip, hops };
  }

  _reverseDns(ip) {
    for (const [host, hIp] of Object.entries(this.dns)) {
      if (hIp === ip) return host;
    }
    return '';
  }

  ss() {
    const sockets = [];
    for (const [host, ports] of Object.entries(this.services)) {
      for (const [port, proto] of Object.entries(ports)) {
        sockets.push({
          localAddress: host,
          localPort: parseInt(port),
          state: 'LISTEN',
          process: proto.toLowerCase()
        });
      }
    }
    return sockets;
  }

  whoami() {
    return 'root';
  }

  // ---- State queries for mission validation ----
  interfaceUp(ifaceName) {
    const iface = this.interfaces[ifaceName];
    return iface ? iface.state === 'up' : false;
  }

  interfaceIp(ifaceName) {
    const iface = this.interfaces[ifaceName];
    return iface ? iface.ip : null;
  }

  routeExists(destIp) {
    return !!this.getRoute(destIp);
  }

  portListening(ip, port) {
    const services = this.services[ip];
    if (!services) return false;
    return !!services[String(port)];
  }

  hostReachable(ip) {
    return ip in this.latency;
  }
}

module.exports = NetworkEngine;
