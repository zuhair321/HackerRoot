// TerminalUI — Minimal CLI UI for the prototype (renders to stdout)
class TerminalUI {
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

module.exports = TerminalUI;
