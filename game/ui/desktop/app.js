import { mountTopology } from './topology.js';

const login = document.querySelector('#login');
const desktop = document.querySelector('#desktop');
const windows = document.querySelector('#windows');
const pills = document.querySelector('#window-pills');
const launcher = document.querySelector('#launcher');
const netPop = document.querySelector('#net-pop');

const dom = {
  who: document.querySelector('#who'),
  saveStatus: document.querySelector('#save-status'),
  netChip: document.querySelector('#net-chip'),
  clock: document.querySelector('#clock'),
  bootOverlay: document.querySelector('#boot-overlay'),
  bootScreen: document.querySelector('#boot-screen')
};

const state = {
  session: null,
  bootText: '',
  z: 10,
  windows: new Map(),
  term: { lines: [], history: [], cursor: 0, started: false },
  storyShown: false,
  dayCompleteModal: null
};

const ICONS = [
  ['terminal', '>_', 'Terminal'],
  ['files', '📁', 'Files'],
  ['editor', '✎', 'Editor'],
  ['monitor', '▦', 'Monitor'],
  ['topology', '⧉', 'Topology'],
  ['mission', '⚑', 'Mission'],
  ['packets', '☰', 'Packets']
];

// ---- Audio system (Web Audio API tones) ----
let audioCtx;
function ensureAudio() {
  if (!audioCtx) {
    audioCtx = new (window.AudioContext || window.webkitAudioContext)();
  }
  return audioCtx;
}
function tone(freq, duration, type = 'square', vol = 0.05) {
  try {
    const ctx = ensureAudio();
    const t = ctx.createOscillator();
    const g = ctx.createGain();
    t.type = type;
    t.frequency.setValueAtTime(freq, ctx.currentTime);
    g.gain.setValueAtTime(vol, ctx.currentTime);
    g.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + duration);
    t.connect(g); g.connect(ctx.destination);
    t.start(); t.stop(ctx.currentTime + duration);
  } catch (e) {}
}
function sfx(kind) {
  if (kind === 'type') tone(600, 0.04, 'square', 0.03);
  if (kind === 'enter') tone(900, 0.1, 'sine', 0.06);
  if (kind === 'ok') tone(1100, 0.15, 'sine', 0.07);
  if (kind === 'err') tone(220, 0.2, 'sawtooth', 0.06);
  if (kind === 'boot') tone(440, 0.1, 'sine', 0.04);
  if (kind === 'daycomplete') { tone(660, 0.15); setTimeout(() => tone(880, 0.25), 180); }
  if (kind === 'click') tone(500, 0.03, 'square', 0.02);
  if (kind === 'notify') tone(1000, 0.1, 'sine', 0.05);
}

// ---- Day-by-day story narratives ----
const DAY_STORIES = {
  1: `You wake in a dim apartment in the Row. Your Kali workstation hums on the desk.

A message blinks on the terminal:

  "First contact. They left you a machine, a network, and five days to prove
   you belong. Type whoami to begin."

This is HACKER ROOT — a safe, simulated cybersecurity learning campaign.
No real systems are touched. Everything here is fictional.`,

  2: `The Row's network is watching. You need to understand the machine before
you can move through it.

Today: filesystem, users, permissions. Learn who owns what, and who can touch it.`,

  3: `Your workstation is connected to a lab LAN. A gateway, a switch, two
fictional targets. Today you map the terrain — IP, MAC, DNS, listening ports.`,

  4: `Maps are static. Traffic is alive.

Today: ping, traceroute, socket inspection. Send packets, watch them come back.`,

  5: `The ultimate test: capture what moves on the wire.

Today: start a capture, generate traffic, inspect real packet headers —
Ethernet, IP, ICMP. You are no longer a user. You are an observer.`
};

const DAY_TITLES = {
  1: 'First Contact',
  2: 'System Explorer',
  3: 'The Network',
  4: 'Network Tools',
  5: 'Packet Hunter'
};

// ---- Boot / story sequence ----
function typeWriter(el, text, speed = 24) {
  let i = 0;
  el.textContent = '';
  return new Promise(resolve => {
    function tick() {
      if (i < text.length) {
        el.textContent += text.charAt(i);
        i++;
        el.scrollTop = el.scrollHeight;
        setTimeout(tick, speed);
      } else resolve();
    }
    tick();
  });
}

async function showBootSequence() {
  const boot = document.querySelector('#boot-overlay');
  const screen = document.querySelector('#boot-screen');
  boot.hidden = false;
  desktop.hidden = true;
  login.hidden = true;

  const lines = [
    '[  OK  ]  Initializing HACKER ROOT simulation...',
    '[  OK  ]  Mounting virtual filesystem (/home/player)',
    '[  OK  ]  Loading network stack (eth0, lo, wlan0)',
    '[  OK  ]  Establishing simulated link to gateway.local',
    '[  OK  ]  Campaign session restored.',
    '',
    'Welcome to Day ' + (state.session ? state.session.day : 1) + '.',
    'Type `help` in the terminal for commands.',
    ''
  ];
  for (const line of lines) {
    screen.textContent += line + '\n';
    screen.scrollTop = screen.scrollHeight;
    sfx('boot');
    await new Promise(r => setTimeout(r, 70));
  }
  await new Promise(r => setTimeout(r, 400));
  boot.hidden = true;
  desktop.hidden = false;
  login.hidden = true;
}

function appendStory(text, kind = 'story') {
  const log = document.querySelector('.term-log');
  if (!log) return;
  state.term.lines.push({ kind, text });
  paint();
}

// ---- Day complete ceremony ----
function showDayComplete(day) {
  const modal = document.createElement('div');
  modal.className = 'modal';
  modal.innerHTML = `
    <div class="modal-card day-complete">
      <div class="day-badge">DAY ${day} COMPLETE</div>
      <h2>Mission Accomplished</h2>
      <p class="day-note">Validated against the simulated system state. Progress saved locally.</p>
      <button type="button" id="continue-campaign">Continue to Day ${day + 1}</button>
    </div>`;
  document.body.appendChild(modal);
  document.querySelector('#continue-campaign').onclick = () => {
    document.body.removeChild(modal);
    state.dayCompleteModal = null;
  };
  state.dayCompleteModal = modal;
}

// ---- API ----
async function api(path, body) {
  const response = await fetch(path, body ? {
    method: 'POST',
    headers: { 'Content-Type: application/json' },
    body: JSON.stringify(body)
  } : undefined);
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.error || 'Request failed');
  if (data.session) {
    state.session = data.session;
    paintChrome();
  }
  return data;
}
  return data;
}

const client = {
  session: () => state.session,
  command: (line) => api('/api/command', { line }),
  topology: (body) => api('/api/topology', body),
  files: (filePath) => fetch('/api/files?path=' + encodeURIComponent(filePath)).then(async (response) => {
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || 'Could not list files');
    return data;
  }),
  read: (filePath) => fetch('/api/file?path=' + encodeURIComponent(filePath)).then(async (response) => {
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || 'Could not read file');
    return data;
  }),
  write: (filePath, content) => api('/api/file', { path: filePath, content })
};

document.querySelector('#login-form').addEventListener('submit', async (event) => {
  event.preventDefault();
  const error = document.querySelector('#login-error');
  error.textContent = '';
  try {
    const data = await api('/api/session');
    enterDesktop(data);
  } catch (err) {
    error.textContent = err.message;
  }
});

document.querySelector('#new-campaign').addEventListener('click', async () => {
  const error = document.querySelector('#login-error');
  error.textContent = '';
  if (!window.confirm('Start a new campaign? This replaces the saved campaign on this computer.')) return;
  try {
    const data = await api('/api/new-campaign', {});
    enterDesktop(data);
  } catch (err) {
    error.textContent = err.message;
  }
});

async function enterDesktop(data) {
  state.bootText = data.bootText || '';
  state.session = data.session;

  // Track day changes for ceremony
  const prevDay = state.session && state.session.day ? state.session.day : 1;

  await showBootSequence();
  paintChrome();
  buildIcons();
  openApp('mission');
  openApp('terminal');

  // Day-by-day story cutscene (only once per day, on fresh mission start)
  const mission = state.session.mission;
  const dayKey = `story_day_${state.session.day}`;
  if (mission && mission.done === 0 && !sessionStorage.getItem(dayKey)) {
    sessionStorage.setItem(dayKey, '1');
    setTimeout(() => showDayStory(state.session.day), 500);
  }

  // Day-complete ceremony when a day just finished
  if (data.day > prevDay && data.mission) {
    setTimeout(() => { showDayComplete(data.day - 1); sfx('daycomplete'); }, 400);
  } else if (!data.mission) {
    setTimeout(() => { showDayComplete(5); sfx('daycomplete'); }, 400);
  }
}

// ---- Day story cutscene modal ----
function showDayStory(day) {
  const title = DAY_TITLES[day] || 'Mission';
  const story = DAY_STORIES[day] || '';
  const modal = document.createElement('div');
  modal.className = 'modal';
  modal.innerHTML = `
    <div class="modal-card story-card">
      <div class="day-badge" style="background:linear-gradient(90deg,var(--accent-2),var(--accent));">DAY ${day}</div>
      <h2 class="glitch" data-text="${escapeAttr(title)}">${escapeHtml(title)}</h2>
      <pre class="story-text">${escapeHtml(story)}</pre>
      <button type="button" id="begin-day">Begin Day ${day}</button>
    </div>`;
  document.body.appendChild(modal);
  document.querySelector('#begin-day').onclick = () => {
    document.body.removeChild(modal);
    sfx('enter');
  };
}

document.querySelector('#activities').onclick = () => {
  launcher.hidden = !launcher.hidden;
  netPop.hidden = true;
};
launcher.addEventListener('click', (event) => {
  const button = event.target.closest('[data-app]');
  if (!button) return;
  openApp(button.dataset.app);
  launcher.hidden = true;
});
document.querySelector('#net-chip').onclick = () => {
  netPop.hidden = !netPop.hidden;
  launcher.hidden = true;
};
setInterval(tickClock, 1000);
tickClock();

function tickClock() {
  dom.clock.textContent = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
}

function paintChrome() {
  const session = state.session;
  if (!session) return;
  dom.who.textContent = `${session.user}@${session.hostname}`;
  const saveStatus = dom.saveStatus;
  if (saveStatus) {
    saveStatus.textContent = session.saveError || 'Saved';
    saveStatus.title = session.saveError || 'Campaign progress saved locally';
    saveStatus.classList.toggle('error', Boolean(session.saveError));
    saveStatus.classList.remove('saved');
    void saveStatus.offsetWidth; // reflow
    saveStatus.classList.add('saved');
    setTimeout(() => saveStatus.classList.remove('saved'), 900);
  }
  const eth = (session.network.interfaces || []).find((iface) => iface.name === 'eth0');
  dom.netChip.textContent = eth ? `eth0 ${eth.ip}` : session.network.summary;
  netPop.innerHTML = (session.network.interfaces || []).map((iface) =>
    `<div><span>${iface.name}</span><strong>${iface.state}</strong><span>${iface.ip}</span></div>`
  ).join('') + `<div><span>Day ${session.day}</span><span>${session.packets.count} packets</span></div>`;
  refreshOpenWindows();
}

function buildIcons() {
  document.querySelector('#icons').innerHTML = ICONS.map(([id, glyph, label]) =>
    `<button class="icon-btn" type="button" data-app="${id}"><span class="glyph">${glyph}</span>${label}</button>`
  ).join('');
  document.querySelector('#icons').onclick = (event) => {
    const button = event.target.closest('[data-app]');
    if (button) openApp(button.dataset.app);
  };
}

function openApp(id) {
  if (state.windows.has(id)) {
    const win = state.windows.get(id);
    win.el.hidden = false;
    focusWindow(id);
    return;
  }
  const spec = APPS[id];
  const el = document.createElement('section');
  el.className = 'win active';
  el.style.left = spec.x + 'px';
  el.style.top = spec.y + 'px';
  el.style.width = spec.w + 'px';
  el.style.height = spec.h + 'px';
  el.innerHTML = `
    <div class="win-title"><b>${spec.title}</b><span>${spec.sub || ''}</span>
      <div class="win-acts"><button type="button" data-act="min">–</button><button type="button" data-act="close">×</button></div>
    </div>
    <div class="win-body"></div>
    <div class="resize"></div>`;
  windows.appendChild(el);
  const record = { el, spec, view: null };
  state.windows.set(id, record);
  el.querySelector('[data-act="close"]').onclick = () => closeWindow(id);
  el.querySelector('[data-act="min"]').onclick = () => { el.hidden = true; paintPills(); };
  dragWindow(el, id);
  resizeWindow(el);
  el.addEventListener('pointerdown', () => focusWindow(id));
  record.view = spec.mount(el.querySelector('.win-body'), client, state) || null;
  focusWindow(id);
  paintPills();
}

function closeWindow(id) {
  const record = state.windows.get(id);
  if (record && record.view && record.view.destroy) record.view.destroy();
  record.el.remove();
  state.windows.delete(id);
  paintPills();
}

function focusWindow(id) {
  state.z += 1;
  for (const [key, record] of state.windows) {
    record.el.classList.toggle('active', key === id);
    if (key === id) record.el.style.zIndex = String(state.z);
  }
  paintPills();
}

function paintPills() {
  pills.innerHTML = [...state.windows.entries()].map(([id, record]) =>
    `<button type="button" class="pill ${record.el.classList.contains('active') && !record.el.hidden ? 'active' : ''}" data-id="${id}">${record.spec.title}</button>`
  ).join('');
  pills.onclick = (event) => {
    const button = event.target.closest('[data-id]');
    if (!button) return;
    const record = state.windows.get(button.dataset.id);
    record.el.hidden = false;
    focusWindow(button.dataset.id);
  };
}

function refreshOpenWindows() {
  for (const record of state.windows.values()) {
    if (record.view && record.view.refresh) record.view.refresh();
  }
}

function dragWindow(el, id) {
  const title = el.querySelector('.win-title');
  let drag = null;
  title.addEventListener('pointerdown', (event) => {
    if (event.target.closest('button')) return;
    drag = { x: event.clientX, y: event.clientY, left: el.offsetLeft, top: el.offsetTop };
    title.setPointerCapture(event.pointerId);
  });
  title.addEventListener('pointermove', (event) => {
    if (!drag) return;
    el.style.left = Math.max(0, drag.left + event.clientX - drag.x) + 'px';
    el.style.top = Math.max(0, drag.top + event.clientY - drag.y) + 'px';
  });
  title.addEventListener('pointerup', () => { drag = null; focusWindow(id); });
}

function resizeWindow(el) {
  const handle = el.querySelector('.resize');
  let drag = null;
  handle.addEventListener('pointerdown', (event) => {
    drag = { x: event.clientX, y: event.clientY, w: el.offsetWidth, h: el.offsetHeight };
    handle.setPointerCapture(event.pointerId);
  });
  handle.addEventListener('pointermove', (event) => {
    if (!drag) return;
    el.style.width = Math.max(340, drag.w + event.clientX - drag.x) + 'px';
    el.style.height = Math.max(220, drag.h + event.clientY - drag.y) + 'px';
  });
  handle.addEventListener('pointerup', () => { drag = null; });
}

const APPS = {
  terminal: {
    title: 'Terminal', sub: 'player@kali', x: 70, y: 48, w: 640, h: 380,
    mount(body) {
      body.innerHTML = `<div class="term"><div class="term-log"></div><form class="term-form"><span class="prompt"></span><input aria-label="Command" autocomplete="off" spellcheck="false"></form></div>`;
      const log = body.querySelector('.term-log');
      const form = body.querySelector('form');
      const input = body.querySelector('input');
      const prompt = body.querySelector('.prompt');
      if (!state.term.started) {
        state.term.lines.push({ kind: 'out', text: state.bootText });
        state.term.started = true;
      }
      let rendered = 0;
      const paint = () => {
        prompt.textContent = state.session.prompt;
        const fragment = document.createDocumentFragment();
        for (let i = rendered; i < state.term.lines.length; i++) {
          const line = state.term.lines[i];
          const div = document.createElement('div');
          div.className = `term-line ${line.kind}`;
          div.textContent = line.text;
          fragment.appendChild(div);
        }
        if (fragment.children.length) log.appendChild(fragment);
        rendered = state.term.lines.length;
        log.scrollTop = log.scrollHeight;
      };
      form.onsubmit = async (event) => {
        event.preventDefault();
        const line = input.value;
        state.term.lines.push({ kind: 'cmd', text: state.session.prompt + line });
        state.term.history.push(line);
        state.term.cursor = state.term.history.length;
        input.value = '';
        sfx('type');
        try {
          const result = await client.command(line);
          if (result.output) state.term.lines.push({ kind: 'out', text: result.output });

          // Detect day completion from session change
          if (result.session && result.session.day > state.session.day) {
            state.session = result.session;
            paintChrome();
            setTimeout(() => { showDayComplete(result.session.day - 1); sfx('daycomplete'); }, 300);
          } else if (result.session && !result.session.mission && state.session.day === 5) {
            state.session = result.session;
            paintChrome();
            setTimeout(() => { showDayComplete(5); sfx('daycomplete'); }, 300);
          } else {
            state.session = result.session;
            paintChrome();
          }
        } catch (err) {
          state.term.lines.push({ kind: 'out', text: err.message });
          sfx('err');
        }
        paint();
      };
      input.addEventListener('keydown', (event) => {
        if (event.key === 'ArrowUp' && state.term.cursor > 0) {
          state.term.cursor -= 1;
          input.value = state.term.history[state.term.cursor];
          event.preventDefault();
        } else if (event.key === 'ArrowDown') {
          state.term.cursor = Math.min(state.term.history.length, state.term.cursor + 1);
          input.value = state.term.history[state.term.cursor] || '';
          event.preventDefault();
        }
      });
      paint();
      input.focus();
      return { refresh: paint };
    }
  },
  files: {
    title: 'Files', sub: 'Virtual filesystem', x: 120, y: 36, w: 720, h: 440,
    mount(body) {
      const view = { path: state.session.cwd, entries: state.session.listing, selected: '' };
      body.innerHTML = `<div class="files"><aside class="places"></aside><div class="file-main"><div class="toolbar"></div><div class="rows"></div></div></div>`;
      const places = body.querySelector('.places');
      const toolbar = body.querySelector('.toolbar');
      const rows = body.querySelector('.rows');
      const home = () => state.session.home;
      async function load(filePath) {
        const data = await client.files(filePath);
        view.path = data.path;
        view.entries = data.entries;
        view.selected = '';
        paint();
      }
      function paint() {
        const spots = [['Home', home()], ['/', '/'], ['/etc', '/etc'], ['/tmp', '/tmp'], ['/var', '/var'], ['/root', '/root']];
        places.innerHTML = spots.map(([label, filePath]) =>
          `<button type="button" data-path="${filePath}" class="${filePath === view.path ? 'active' : ''}">${label}</button>`
        ).join('');
        toolbar.innerHTML = `<button type="button" data-act="up">Up</button><button type="button" data-act="folder">New folder</button><button type="button" data-act="file">New file</button><button type="button" data-act="open">Open</button><button type="button" data-act="del">Delete</button><span class="path">${escapeHtml(view.path)}</span>`;
        rows.innerHTML = view.entries.map((entry) =>
          `<button type="button" class="row ${entry.name === view.selected ? 'selected' : ''}" data-name="${escapeAttr(entry.name)}" data-type="${entry.type}"><span>${entry.type === 'dir' ? '▸' : '·'} ${escapeHtml(entry.name)}</span><small>${entry.mode} ${entry.owner}</small></button>`
        ).join('') || '<p class="note">Empty directory.</p>';
      }
      places.onclick = (event) => {
        const button = event.target.closest('[data-path]');
        if (button) load(button.dataset.path);
      };
      rows.onclick = (event) => {
        const row = event.target.closest('.row');
        if (!row) return;
        view.selected = row.dataset.name;
        paint();
      };
      rows.ondblclick = (event) => {
        const row = event.target.closest('.row');
        if (!row) return;
        const next = joinPath(view.path, row.dataset.name);
        if (row.dataset.type === 'dir') load(next);
        else openEditor(next);
      };
      toolbar.onclick = async (event) => {
        const act = event.target.dataset.act;
        if (!act) return;
        try {
          if (act === 'up') await load(parentPath(view.path));
          if (act === 'folder') {
            const name = window.prompt('Folder name');
            if (!name) return;
            await client.command(mkdirLine(state.session.cwd, view.path, name));
            await load(view.path);
          }
          if (act === 'file') {
            const name = window.prompt('File name');
            if (!name) return;
            const line = view.path === state.session.cwd ? `touch ${shQuote(name)}` : `touch ${shQuote(joinPath(view.path, name))}`;
            await client.command(line);
            await load(view.path);
          }
          if (act === 'open' && view.selected) {
            const entry = view.entries.find((item) => item.name === view.selected);
            const next = joinPath(view.path, view.selected);
            if (entry && entry.type === 'dir') await load(next);
            else openEditor(next);
          }
          if (act === 'del' && view.selected) {
            const entry = view.entries.find((item) => item.name === view.selected);
            const target = shQuote(joinPath(view.path, view.selected));
            await client.command(entry && entry.type === 'dir' ? `rm -r ${target}` : `rm ${target}`);
            await load(view.path);
          }
        } catch (err) {
          window.alert(err.message);
        }
      };
      paint();
      return { refresh() { if (view.path === state.session.cwd) load(view.path); } };
    }
  },
  editor: {
    title: 'Editor', sub: 'Text', x: 180, y: 70, w: 640, h: 420,
    mount(body, apiClient, appState, filePath) {
      return mountEditor(body, filePath || (appState.session.cwd + '/notes.txt'));
    }
  },
  monitor: {
    title: 'System Monitor', sub: 'Simulated host', x: 460, y: 40, w: 560, h: 460,
    mount(body) {
      const paint = () => {
        const session = state.session;
        const ifaces = session.network.interfaces.map((iface) =>
          `<div class="kv"><span>${iface.name} · ${iface.mac}</span><span>${iface.ip} ${iface.state}</span></div>`
        ).join('');
        body.innerHTML = `
          <div class="monitor">
            <div class="grid-2">
              <div class="card"><h3>CPU</h3><div class="bars">${[8, 14, 6, 11].map((n) => `<div class="bar"><span style="width:${n}%"></span></div>`).join('')}</div><p class="note">Gauges match the simulated top output: mostly idle.</p></div>
              <div class="card"><h3>Memory</h3><div class="kv"><span>Total</span><span>2048 MiB</span></div><div class="kv"><span>Free</span><span>1536 MiB</span></div><div class="bar"><span style="width:25%"></span></div></div>
            </div>
            <div class="card"><h3>Interfaces</h3>${ifaces}</div>
            <div class="card"><h3>Routes</h3>${session.network.routes.map((route) => `<div class="kv"><span>${route.dest}/${maskBits(route.mask)}</span><span>${route.iface} via ${route.gateway}</span></div>`).join('')}</div>
          </div>`;
      };
      paint();
      return { refresh: paint };
    }
  },
  topology: {
    title: 'Network Topology', sub: 'Lab editor', x: 40, y: 24, w: 980, h: 560,
    mount(body) {
      return mountTopology(body, client);
    }
  },
  mission: {
    title: 'Mission', sub: 'Campaign', x: 740, y: 48, w: 420, h: 460,
    mount(body) {
      const paint = () => {
        const mission = state.session.mission;
        if (!mission) {
          body.innerHTML = '<div class="mission"><p>Campaign days 1–5 are complete.</p></div>';
          return;
        }
        body.innerHTML = `
          <div class="mission">
            <div class="card">
              <h3>Day ${mission.day}</h3>
              <h2 style="margin:0 0 8px">${escapeHtml(mission.title)}</h2>
              <p>${escapeHtml(mission.objective)}</p>
              <p class="note">${mission.done} / ${mission.total} tasks</p>
            </div>
            <div class="card">${mission.tasks.map((task) =>
              `<div class="task"><span class="${task.done ? 'done' : ''}">${task.done ? '✓' : '○'}</span><div><div>${escapeHtml(task.desc)}</div><code>${escapeHtml(task.cmd)}</code></div></div>`
            ).join('')}</div>
          </div>`;
      };
      paint();
      return { refresh: paint };
    }
  },
  packets: {
    title: 'Packets', sub: 'Capture', x: 220, y: 80, w: 760, h: 380,
    mount(body) {
      const paint = () => {
        const packets = state.session.packets;
        const rows = packets.recent.map((packet) =>
          `<tr><td>${packet.id}</td><td>${escapeHtml(packet.protocol)}</td><td>${escapeHtml(packet.srcIP)}</td><td>${escapeHtml(packet.dstIP)}</td><td>${packet.size}</td></tr>`
        ).join('');
        body.innerHTML = `
          <div class="packets">
            <div class="card">
              <h3>${packets.capturing ? 'Listening on eth0' : 'Capture stopped'}</h3>
              <p class="note">${packets.count} packets in the simulation buffer. Start a capture from the terminal with <code>capture start</code>, then <code>ping target.local</code>.</p>
              <table><thead><tr><th>#</th><th>Proto</th><th>Source</th><th>Destination</th><th>Bytes</th></tr></thead><tbody>${rows || '<tr><td colspan="5">No packets yet.</td></tr>'}</tbody></table>
            </div>
          </div>`;
      };
      paint();
      return { refresh: paint };
    }
  }
};

function mountEditor(body, filePath) {
  const editor = { path: filePath, dirty: false };
  body.innerHTML = `<div class="editor"><div class="editor-bar"><input aria-label="Path"><button type="button">Save</button><span class="dirty"></span></div><textarea spellcheck="false"></textarea></div>`;
  const input = body.querySelector('input');
  const area = body.querySelector('textarea');
  const dirty = body.querySelector('.dirty');
  input.value = filePath;
  async function load(nextPath) {
    editor.path = nextPath;
    input.value = nextPath;
    try {
      const data = await client.read(nextPath);
      area.value = data.content || '';
      editor.dirty = false;
      dirty.textContent = '';
    } catch (err) {
      area.value = '';
      dirty.textContent = err.message;
    }
  }
  area.oninput = () => { editor.dirty = true; dirty.textContent = 'Unsaved'; };
  body.querySelector('button').onclick = async () => {
    try {
      await client.write(input.value, area.value);
      editor.dirty = false;
      dirty.textContent = 'Saved';
    } catch (err) {
      dirty.textContent = err.message;
    }
  };
  load(filePath);
  return { refresh() {}, load };
}

function openEditor(filePath) {
  if (!state.windows.has('editor')) openApp('editor');
  const record = state.windows.get('editor');
  record.el.hidden = false;
  focusWindow('editor');
  if (record.view && record.view.load) record.view.load(filePath);
}

function joinPath(dir, name) {
  if (dir === '/') return '/' + name;
  return dir.replace(/\/$/, '') + '/' + name;
}
function parentPath(dir) {
  if (dir === '/') return '/';
  const parent = dir.replace(/\/[^/]+$/, '');
  return parent || '/';
}
function shQuote(value) {
  if (/^[A-Za-z0-9_./~-]+$/.test(value)) return value;
  return `'${value.replace(/'/g, `'\\''`)}'`;
}
function mkdirLine(cwd, view, name) {
  if (view === cwd) return `mkdir ${shQuote(name)}`;
  return `mkdir ${shQuote(joinPath(view, name))}`;
}
function maskBits(mask) {
  return mask.split('.').reduce((bits, octet) => bits + (Number(octet).toString(2).match(/1/g) || []).length, 0);
}
function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>]/g, (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[ch]));
}
function escapeAttr(value) {
  return escapeHtml(value).replace(/"/g, '&quot;');
}
