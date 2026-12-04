// PacketEngine — Packet capture & inspection (Day 5)
// Wireshark/tcpdump style capture from simulated network events

class PacketEngine {
  constructor(networkEngine) {
    this.networkEngine = networkEngine;
    this.capturing = false;
    this.packets = [];
    this.maxPackets = 1000;
  }

  start() {
    this.capturing = true;
    this.packets = [];
    return { status: 'capturing', interface: 'eth0' };
  }

  stop() {
    this.capturing = false;
    return { status: 'stopped', packets: this.packets.length };
  }

  count() {
    return this.packets.length;
  }

  list(filter) {
    let result = this.packets;
    if (filter) {
      const f = filter.toLowerCase();
      result = this.packets.filter(p =>
        p.srcIP.toLowerCase().includes(f) ||
        p.dstIP.toLowerCase().includes(f) ||
        p.protocol.toLowerCase().includes(f) ||
        p.srcMAC.toLowerCase().includes(f) ||
        p.dstMAC.toLowerCase().includes(f)
      );
    }
    return result;
  }

  inspect(index) {
    const p = this.packets[index];
    if (!p) return null;
    return {
      ...p,
      headers: {
        ethernet: { srcMAC: p.srcMAC, dstMAC: p.dstMAC, ethertype: p.ethertype },
        ip: { srcIP: p.srcIP, dstIP: p.dstIP, protocol: p.protocol, ttl: p.ttl },
        transport: p.srcPort && p.dstPort ? { srcPort: p.srcPort, dstPort: p.dstPort } : null,
        payload: p.payload ? p.payload.slice(0, 64) : ''
      },
      encapsulation: ['Ethernet II', 'IPv4', p.protocol === 'TCP' || p.protocol === 'UDP' ? p.protocol : 'ICMP']
    };
  }

  // Simulate a packet being sent (called by network tools)
  inject({ srcIP, dstIP, protocol = 'TCP', srcPort, dstPort, payload = '', size = 64 }) {
    if (!this.capturing) return;
    const packet = {
      id: this.packets.length + 1,
      timestamp: new Date().toISOString(),
      srcMAC: this.networkEngine.interfaces.eth0.mac,
      dstMAC: this.networkEngine.resolveMac(dstIP),
      srcIP,
      dstIP,
      protocol,
      srcPort,
      dstPort,
      size,
      ttl: 64,
      ethertype: '0x0800',
      payload: payload ? payload.slice(0, 200) : ''
    };
    this.packets.push(packet);
    if (this.packets.length > this.maxPackets) this.packets.shift();
    return packet;
  }

  export() {
    return {
      format: 'pcap-ng',
      interface: 'eth0',
      packetCount: this.packets.length,
      packets: this.packets
    };
  }
}

module.exports = PacketEngine;
