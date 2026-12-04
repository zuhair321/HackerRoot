// VirtualComputer — Persistent virtual machine state (Days 1–2)
// Filesystem, users, permissions, current working directory

const path = require('path');

class VirtualComputer {
  constructor() {
    this.users = {
      root: { uid: 0, gid: 0, home: '/root', password: null },
      player: { uid: 1000, gid: 1000, home: '/home/player', password: null }
    };
    this.currentUser = 'player';
    this.hostname = 'kali';

    // Build nested tree; fs flat map holds references to the same node objects
    const root = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    const home = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    const playerHome = { type: 'dir', owner: 'player', group: 'player', mode: 0o755, children: {}, mtime: Date.now() };
    const rootHome = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    const etc = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    const tmp = { type: 'dir', owner: 'root', group: 'root', mode: 0o777, children: {}, mtime: Date.now() };
    const bin = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    const usr = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    const varDir = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };

    root.children.home = home;
    home.children.player = playerHome;
    root.children.root = rootHome;
    root.children.etc = etc;
    root.children.tmp = tmp;
    root.children.bin = bin;
    root.children.usr = usr;
    root.children.var = varDir;
    const proc = { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() };
    root.children.proc = proc;

    this.fs = {
      '/': root,
      '/home': home,
      '/home/player': playerHome,
      '/root': rootHome,
      '/etc': etc,
      '/tmp': tmp,
      '/bin': bin,
      '/usr': usr,
      '/var': varDir,
      '/proc': proc
    };
    this._writeFile('/etc/os-release', 'PRETTY_NAME="Kali GNU/Linux"\nNAME="Kali GNU/Linux"\nID=kali\nVERSION="2024.2"\nVERSION_ID="2024.2"\nVERSION_CODENAME=kali-rolling\nID_LIKE=debian\nANSI_COLOR="1;31"\nHOME_URL="https://www.kali.org/"\nSUPPORT_URL="https://www.kali.org/"\nBUG_REPORT_URL="https://bugs.kali.org/"\n');
    this._writeFile('/etc/hostname', 'hackeroot\n');
    this._writeFile('/proc/version', 'Linux version 6.6.0-kali-amd64 (devel@kali.org) (gcc (Debian 12.2.0-14) 12.2.0, GNU ld (GNU Binutils for Debian) 2.41) #1 SMP Debian 6.6.26-1kali1 (2024)\n');
    this._writeFile('/proc/cpuinfo', 'processor\t: 0\nvendor_id\t: GenuineIntel\ncpu family\t: 6\nmodel\t\t: 158\nmodel name\t: Intel(R) Core(TM) i7-10700K CPU @ 3.80GHz\nstepping\t: 10\nmicrocode\t: 0xea\ncpu MHz\t\t: 3800.000\ncache size\t: 16384 KB\n');
    this._writeFile('/proc/meminfo', 'MemTotal:       16384000 kB\nMemFree:        12000000 kB\nMemAvailable:   14000000 kB\nBuffers:          102400 kB\nCached:           2048000 kB\n');
    this.cwd = '/home/player';
  }

  state() {
    return { user: this.currentUser, hostname: this.hostname, cwd: this.cwd };
  }

  exportState() {
    return {
      currentUser: this.currentUser,
      hostname: this.hostname,
      cwd: this.cwd,
      filesystem: this._exportNode(this.fs['/'])
    };
  }

  restoreState(state) {
    if (!state || typeof state !== 'object' || !state.filesystem) {
      throw new Error('Invalid virtual computer save');
    }
    const root = this._importNode(state.filesystem, 0);
    if (root.type !== 'dir') throw new Error('Invalid virtual filesystem root');
    this.fs = { '/': root };
    this._indexTree(root, '/');
    this.currentUser = this.users[state.currentUser] ? state.currentUser : 'player';
    this.hostname = typeof state.hostname === 'string' ? state.hostname.slice(0, 64) : 'kali';
    const cwd = typeof state.cwd === 'string' ? require('path').normalize(state.cwd) : this.users[this.currentUser].home;
    this.cwd = this._getNode(cwd)?.type === 'dir' ? cwd : this.users[this.currentUser].home;
  }

  _exportNode(node) {
    const result = {
      type: node.type,
      owner: node.owner,
      group: node.group,
      mode: node.mode,
      mtime: node.mtime
    };
    if (node.type === 'dir') {
      result.children = Object.fromEntries(Object.entries(node.children).map(([name, child]) => [name, this._exportNode(child)]));
    } else {
      result.content = node.content;
      result.size = node.size;
    }
    return result;
  }

  _importNode(raw, depth) {
    if (depth > 64 || !raw || !['dir', 'file'].includes(raw.type)) throw new Error('Invalid virtual filesystem save');
    const node = {
      type: raw.type,
      owner: ['root', 'player'].includes(raw.owner) ? raw.owner : 'player',
      group: ['root', 'player'].includes(raw.group) ? raw.group : 'player',
      mode: Number.isInteger(raw.mode) ? raw.mode & 0o777 : (raw.type === 'dir' ? 0o755 : 0o644),
      mtime: Number.isFinite(raw.mtime) ? raw.mtime : Date.now()
    };
    if (raw.type === 'dir') {
      node.children = {};
      const children = raw.children && typeof raw.children === 'object' ? Object.entries(raw.children) : [];
      if (children.length > 10000) throw new Error('Virtual filesystem save is too large');
      for (const [name, child] of children) {
        if (!name || name === '.' || name === '..' || name.includes('/') || name.length > 255) continue;
        node.children[name] = this._importNode(child, depth + 1);
      }
    } else {
      node.content = typeof raw.content === 'string' ? raw.content.slice(0, 2_000_000) : '';
      node.size = Buffer.byteLength(node.content);
    }
    return node;
  }

  _indexTree(node, absPath) {
    this.fs[absPath] = node;
    if (node.type === 'dir') {
      for (const [name, child] of Object.entries(node.children)) {
        this._indexTree(child, require('path').join(absPath, name));
      }
    }
  }

  resolve(target) {
    if (target === '~') return this.users[this.currentUser].home;
    if (path.isAbsolute(target)) return path.normalize(target);
    return path.normalize(path.join(this.cwd, target));
  }

  _getNode(absPath) {
    const normalized = path.normalize(absPath);
    const parts = normalized.split('/').filter(Boolean);
    let node = this.fs['/'];
    for (const part of parts) {
      if (!node.children || !node.children[part]) return null;
      node = node.children[part];
    }
    return node;
  }

  _getParent(absPath) {
    const parent = path.dirname(absPath);
    return parent === absPath ? this.fs['/'] : this._getNode(parent);
  }

  // ---- State queries for CommandEngine ----
  pathExists(absPath) {
    return this._getNode(absPath) !== null;
  }

  pathIsDir(absPath) {
    const node = this._getNode(absPath);
    return node && node.type === 'dir';
  }

  pathIsFile(absPath) {
    const node = this._getNode(absPath);
    return node && node.type === 'file';
  }

  pathMode(absPath) {
    const node = this._getNode(absPath);
    return node ? (node.mode & 0o777) : null;
  }

  pathOwner(absPath) {
    const node = this._getNode(absPath);
    return node ? node.owner : null;
  }

  pathGroup(absPath) {
    const node = this._getNode(absPath);
    return node ? node.group : null;
  }

  pathContent(absPath) {
    const node = this._getNode(absPath);
    return node && node.type === 'file' ? node.content : null;
  }

  _hasPermission(node, action) {
    const mode = node.mode;
    const isOwner = node.owner === this.currentUser;
    const user = this.users[this.currentUser];
    const isGroup = node.group === this.currentUser || node.group === user?.gid;
    const isRoot = this.currentUser === 'root';

    if (isRoot) return true;
    const ownerBit = { read: 0o400, write: 0o200, execute: 0o100 }[action];
    const groupBit = { read: 0o040, write: 0o020, execute: 0o010 }[action];
    const otherBit = { read: 0o004, write: 0o002, execute: 0o001 }[action];
    if (!ownerBit) return false;
    if (isOwner) return !!(mode & ownerBit);
    if (isGroup) return !!(mode & groupBit);
    return !!(mode & otherBit);
  }

  list(absPath) {
    const node = this._getNode(absPath);
    if (!node || node.type !== 'dir') throw new Error(`ls: cannot access '${absPath}': Not a directory`);
    if (!this._hasPermission(node, 'read')) throw new Error(`ls: cannot open directory '${absPath}': Permission denied`);
    return Object.entries(node.children).map(([name, child]) => ({ name, ...child }));
  }

  mkdir(absPath, mode = 0o755) {
    const parent = this._getParent(absPath);
    const name = path.basename(absPath);
    if (!parent || parent.type !== 'dir') throw new Error(`mkdir: cannot create directory '${absPath}': No such file or directory`);
    if (parent.children[name]) throw new Error(`mkdir: cannot create directory '${absPath}': File exists`);
    if (!this._hasPermission(parent, 'write')) throw new Error(`mkdir: cannot create directory '${absPath}': Permission denied`);

    const newNode = { type: 'dir', owner: this.currentUser, group: this.currentUser, mode, children: {}, mtime: Date.now() };
    parent.children[name] = newNode;
    this.fs[path.normalize(absPath)] = newNode;
    return newNode;
  }

  touch(absPath, content = '') {
    const parent = this._getParent(absPath);
    const name = path.basename(absPath);
    if (!parent || parent.type !== 'dir') throw new Error(`touch: cannot touch '${absPath}': No such file or directory`);
    if (!this._hasPermission(parent, 'write')) throw new Error(`touch: cannot touch '${absPath}': Permission denied`);

    if (parent.children[name]) {
      parent.children[name].mtime = Date.now();
      return parent.children[name];
    }

    const newNode = { type: 'file', owner: this.currentUser, group: this.currentUser, mode: 0o644, content, size: Buffer.byteLength(content), mtime: Date.now() };
    parent.children[name] = newNode;
    this.fs[path.normalize(absPath)] = newNode;
    return newNode;
  }

  read(absPath) {
    const node = this._getNode(absPath);
    if (!node) throw new Error(`cat: ${absPath}: No such file or directory`);
    if (node.type !== 'file') throw new Error(`cat: ${absPath}: Is a directory`);
    if (!this._hasPermission(node, 'read')) throw new Error(`cat: ${absPath}: Permission denied`);
    return node.content;
  }

  write(absPath, content, append = false) {
    const parent = this._getNode(path.dirname(absPath));
    const name = path.basename(absPath);
    if (!parent || parent.type !== 'dir') throw new Error(`write: No such file or directory`);
    if (!this._hasPermission(parent, 'write')) throw new Error(`write: Permission denied`);

    let node = this._getNode(absPath);
    if (!node) {
      node = { type: 'file', owner: this.currentUser, group: this.currentUser, mode: 0o644, content: '', size: 0, mtime: Date.now() };
      parent.children[name] = node;
    }
    if (node.type !== 'file') throw new Error(`write: Is a directory`);
    if (!this._hasPermission(node, 'write')) throw new Error(`write: Permission denied`);

    node.content = append ? (node.content + content) : content;
    node.size = Buffer.byteLength(node.content);
    node.mtime = Date.now();
    return node;
  }

  _writeFile(absPath, content) {
    const parent = this._getNode(path.dirname(absPath));
    const name = path.basename(absPath);
    if (!parent) return;
    if (!parent.children) parent.children = {};
    const node = { type: 'file', owner: 'root', group: 'root', mode: 0o644, content: String(content), size: Buffer.byteLength(String(content)), mtime: Date.now() };
    parent.children[name] = node;
    this.fs[absPath] = node;
    return node;
  }

  chmod(absPath, mode) {
    const node = this._getNode(absPath);
    if (!node) throw new Error(`chmod: cannot access '${absPath}': No such file or directory`);
    if (node.owner !== this.currentUser && this.currentUser !== 'root') throw new Error(`chmod: changing permissions of '${absPath}': Operation not permitted`);
    node.mode = mode;
    node.mtime = Date.now();
    return node;
  }

  chown(absPath, owner, group) {
    const node = this._getNode(absPath);
    if (!node) throw new Error(`chown: cannot access '${absPath}': No such file or directory`);
    if (this.currentUser !== 'root') throw new Error(`chown: changing ownership of '${absPath}': Operation not permitted`);
    if (owner) node.owner = owner;
    if (group) node.group = group;
    node.mtime = Date.now();
    return node;
  }

  rm(absPath, recursive = false) {
    const parent = this._getParent(absPath);
    const name = path.basename(absPath);
    if (!parent || !parent.children[name]) throw new Error(`rm: cannot remove '${absPath}': No such file or directory`);
    if (!this._hasPermission(parent, 'write')) throw new Error(`rm: cannot remove '${absPath}': Permission denied`);

    const node = parent.children[name];
    if (node.type === 'dir' && !recursive && Object.keys(node.children).length > 0) {
      throw new Error(`rm: cannot remove '${absPath}': Directory not empty`);
    }
    delete parent.children[name];
    return true;
  }

  cp(srcAbs, destAbs) {
    const src = this._getNode(srcAbs);
    if (!src) throw new Error(`cp: cannot stat '${srcAbs}': No such file or directory`);
    const destParent = this._getParent(destAbs);
    const destName = path.basename(destAbs);
    if (!destParent || destParent.type !== 'dir') throw new Error(`cp: cannot copy to '${destAbs}': No such directory`);
    if (!this._hasPermission(destParent, 'write')) throw new Error(`cp: cannot create '${destAbs}': Permission denied`);

    const copy = JSON.parse(JSON.stringify(src));
    copy.owner = this.currentUser;
    copy.group = this.currentUser;
    copy.mtime = Date.now();
    destParent.children[destName] = copy;
    return copy;
  }

  mv(srcAbs, destAbs) {
    const src = this._getNode(srcAbs);
    if (!src) throw new Error(`mv: cannot stat '${srcAbs}': No such file or directory`);
    this.cp(srcAbs, destAbs);
    this.rm(srcAbs);
    return this._getNode(destAbs);
  }

  // ---- State queries for mission validation (not command text) ----
  pathExists(absPath) {
    return this._getNode(absPath) !== null;
  }

  pathIsDir(absPath) {
    const node = this._getNode(absPath);
    return node && node.type === 'dir';
  }

  pathIsFile(absPath) {
    const node = this._getNode(absPath);
    return node && node.type === 'file';
  }

  pathMode(absPath) {
    const node = this._getNode(absPath);
    return node ? (node.mode & 0o777) : null;
  }

  pathOwner(absPath) {
    const node = this._getNode(absPath);
    return node ? node.owner : null;
  }

  pathGroup(absPath) {
    const node = this._getNode(absPath);
    return node ? node.group : null;
  }

  pathContent(absPath) {
    const node = this._getNode(absPath);
    return node && node.type === 'file' ? node.content : null;
  }

  cwdEntries() {
    return this.list(this.cwd);
  }

  // ---- Save / load ----
  exportState() {
    return {
      users: JSON.parse(JSON.stringify(this.users)),
      currentUser: this.currentUser,
      hostname: this.hostname,
      cwd: this.cwd,
      fs: JSON.parse(JSON.stringify(this.fs))
    };
  }

  restoreState(state) {
    if (!state) return;
    if (state.users) this.users = JSON.parse(JSON.stringify(state.users));
    if (typeof state.currentUser === 'string') this.currentUser = state.currentUser;
    if (typeof state.hostname === 'string') this.hostname = state.hostname;
    if (typeof state.cwd === 'string') this.cwd = state.cwd;
    if (state.fs) this.fs = JSON.parse(JSON.stringify(state.fs));
  }

  // ---- Serialization for save/load ----
  exportState() {
    return {
      users: JSON.parse(JSON.stringify(this.users)),
      currentUser: this.currentUser,
      hostname: this.hostname,
      cwd: this.cwd,
      fs: JSON.parse(JSON.stringify(this.fs))
    };
  }

  restoreState(state) {
    this.users = state.users;
    this.currentUser = state.currentUser;
    this.hostname = state.hostname;
    this.cwd = state.cwd;
    this.fs = state.fs;
  }
}

module.exports = VirtualComputer;
