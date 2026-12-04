// HACKER ROOT — Complete Game Prototype
// Single-player cybersecurity learning RPG with CLI + GUI

const path = require('path');
const fs = require('fs');
const { execSync } = require('child_process');

// ============================================================
// VIRTUAL COMPUTER (Simulated Filesystem)
// ==========================================================
class VirtualComputer {
  constructor() {
    this.users = {
      root: { uid: 0, gid: 0, home: '/root', password: null },
      player: { uid: 1000, gid: 1000, home: '/home/player', password: null }
    };
    this.currentUser = 'player';
    this.hostname = 'kali';
    this.cwd = '/home/player';
    this.fs = {
      '/': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() },
      '/home': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() },
      '/home/player': { type: 'dir', owner: 'player', group: 'player', mode: 0o755, children: {}, mtime: Date.now() },
      '/root': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() },
      '/etc': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() },
      '/tmp': { type: 'dir', owner: 'root', group: 'root', mode: 0o777, children: {}, mtime: Date.now() },
      '/bin': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() },
      '/usr': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() },
      '/var': { type: 'dir', owner: 'root', group: 'root', mode: 0o755, children: {}, mtime: Date.now() }
    };
  }

  state() {
    return { user: this.currentUser, hostname: this.hostname, cwd: this.cwd };
  }

  resolve(target) {
    if (target === '~') return this.users[this.currentUser].home;
    if (path.isAbsolute(target)) return path.normalize(target);
    return path.normalize(path.join(this.cwd, target));
  }

  _getNode(absPath) {
    const normalized = path.normalize(absPath);
    if (this.fs[normalized]) return this.fs[normalized];
    const parts = normalized.split('/').filter(Boolean);
    let node = this.fs['/'];
    for (const part of parts) {
      if (!node.children || !node.children[part]) return null;
      node = node.children[part];
    }
    return node;
  }

  _getParent(absPath) {
    const parentPath = path.dirname(absPath);
    if (parentPath === absPath) return this.fs['/'];
    return this._getNode(parentPath);
  }

  _hasPermission(node, action) {
    const mode = node.mode;
    const isOwner = node.owner === this.currentUser;
    const isRoot = this.currentUser === 'root';
    if (isRoot) return true;
    if (action === 'read') return isOwner ? !!(mode & 0o400) : !!(mode & 0o004);
    if (action === 'write') return isOwner ? !!(mode & 0o200) : !!(mode & 0o002);
    if (action === 'execute') return isOwner ? !!(mode & 0o100) : !!(mode & 0o001);
    return false;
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
    const parent = this._getParent(path.dirname(absPath));
    const name = path.basename(absPath);
    if (!parent || parent.type !== 'dir') throw new Error(`write: No such file or directory`);
    if (!this._hasPermission(parent, 'write')) throw new Error(`write: Permission denied`);
    let node = this._getNode(absPath);
    if (!node) {
      node = { type: 'file', owner: this.currentUser, group: this.currentUser, mode: 0o644, content: '', size: 0, mtime: Date.now() };
      parent.children[name] = node;
      this.fs[path.normalize(absPath)] = node;
    }
    if (node.type !== 'file') throw new Error(`write: Is a directory`);
    if (!this._hasPermission(node, 'write')) throw new Error(`write: Permission denied`);
    node.content = append ? (node.content + content) : content;
    node.size = Buffer.byteLength(node.content);
    node.mtime = Date.now();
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
}

module.exports = VirtualComputer;
