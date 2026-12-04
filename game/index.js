// HACKER ROOT — Campaign Prototype Entry Point
// Single-player cybersecurity learning RPG with CLI + Godot 3D

const path = require('path');
const VirtualComputer = require('./simulation/filesystem/VirtualComputer');
const CommandEngine = require('./simulation/commands/CommandEngine');
const NetworkEngine = require('./simulation/network/NetworkEngine');
const PacketEngine = require('./simulation/packets/PacketEngine');
const MissionLoader = require('./campaign/missions/MissionLoader');

// UI stub (renders to terminal for CLI prototype)
class UI {
  constructor() {
    this.buffer = [];
  }

  render(text) {
    process.stdout.write(text);
  }

  clear() {
    process.stdout.write('\x1b[2J\x1b[H');
  }
}

class Game {
  constructor(config = {}) {
    this.version = '2.0.0-prototype';
    this.day = 1;
    this.player = null;
    this.virtualComputer = null;
    this.commandEngine = null;
    this.networkEngine = null;
    this.packetEngine = null;
    this.missionLoader = null;
    this.ui = config.ui || new UI();
    this.running = false;
  }

  async init() {
    this.ui.render('╔═════════════════════════════════════════════════════════════╗\n');
    this.ui.render('║  HACKER ROOT — Campaign Prototype                          ║\n');
    this.ui.render('║  Days 1–10 | Single-Player | CLI + Godot 3D World           ║\n');
    this.ui.render('╚═════════════════════════════════════════════════════════════╝\n\n');

    // Initialize simulation layers
    this.virtualComputer = new VirtualComputer();
    this.networkEngine = new NetworkEngine();
    this.packetEngine = new PacketEngine(this.networkEngine);
    this.commandEngine = new CommandEngine(
      this.virtualComputer,
      this.networkEngine,
      this.packetEngine
    );
    this.missionLoader = new MissionLoader(this);

    // Initialize player session
    await this.missionLoader.loadDay(this.day);

    this.running = true;
    this.ui.render(`Day ${this.day} campaign loaded. Type 'help' for commands.\n`);
    this.ui.render('> ');
  }

  async handleInput(input) {
    if (!this.running) return;

    const trimmed = input.trim();
    if (!trimmed) {
      this.ui.render('> ');
      return;
    }

    // Special game commands
    if (trimmed === 'help') {
      this.showHelp();
      this.ui.render('> ');
      return;
    }
    if (trimmed === 'day') {
      this.ui.render(`Current day: ${this.day}\n`);
      this.ui.render('> ');
      return;
    }
    if (trimmed === 'status') {
      this.showStatus();
      this.ui.render('> ');
      return;
    }
    if (trimmed === 'exit' || trimmed === 'quit') {
      this.running = false;
      this.ui.render('Campaign session ended.\n');
      this.ui.render('> ');
      return;
    }

    // Route to command engine
    try {
      const result = await this.commandEngine.execute(trimmed);
      if (result.output) this.ui.render(result.output + '\n');
      // Check mission task completion
      this.missionLoader.checkTask(this.day, trimmed, result);
      if (result.prompt !== false) this.ui.render('> ');
    } catch (err) {
      this.ui.render(`Error: ${err.message}\n> `);
    }
  }

  showHelp() {
    this.ui.render('Available commands:\n');
    this.ui.render('  help        — Show this help\n');
    this.ui.render('  day         — Show current campaign day\n');
    this.ui.render('  status      — Show player/system status\n');
    this.ui.render('  exit        — Quit campaign\n');
    this.ui.render('\nLinux CLI: whoami, pwd, ls, cd, mkdir, touch, cat, chmod, chown\n');
    this.ui.render('Network: ip, ping, ss, traceroute\n');
    this.ui.render('Packets: capture, packets, inspect\n');
  }

  showStatus() {
    const pc = this.virtualComputer.state();
    this.ui.render(`Player: ${pc.user} | Day: ${this.day}\n`);
    this.ui.render(`CWD: ${pc.cwd}\n`);
    this.ui.render(`Network: ${this.networkEngine.summary()}\n`);
    this.ui.render(`Packets captured: ${this.packetEngine.count()}\n`);
  }
}

// Start if run directly
if (require.main === module) {
  const game = new Game();
  game.init().then(() => {
    const readline = require('readline');
    const rl = readline.createInterface({
      input: process.stdin,
      output: process.stdout,
      terminal: false
    });
    rl.on('line', (line) => {
      if (!game.running) { rl.close(); return; }
      game.handleInput(line).catch((err) => {
        game.ui.render(`Error: ${err.message}\n> `);
      });
    });
    rl.on('close', () => {
      game.ui.render('\nSession closed.\n');
      process.exit(0);
    });
  });
}

module.exports = Game;
