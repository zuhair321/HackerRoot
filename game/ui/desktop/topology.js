const TYPES = [
  ['pc', 'PC'],
  ['laptop', 'Laptop'],
  ['server', 'Server'],
  ['switch', 'Switch'],
  ['router', 'Router'],
  ['firewall', 'Firewall'],
  ['ap', 'Access point'],
  ['printer', 'Printer'],
  ['cloud', 'Cloud']
];

const COLORS = {
  pc: '#4da3ff', laptop: '#8bb6ff', server: '#3ddc97', switch: '#ffb020',
  router: '#ff5d73', firewall: '#ff8a4c', ap: '#c084fc', printer: '#94a3b8', cloud: '#67e8f9'
};

export function mountTopology(root, api) {
  root.innerHTML = `
    <div class="topology">
      <aside class="palette">
        <h3>Devices</h3>
        <div id="palette"></div>
        <p class="note">Drag a device onto the grid. Cable joins two devices. Live nodes keep the campaign addresses.</p>
      </aside>
      <div class="canvas-wrap">
        <div class="topo-tools">
          <button type="button" id="tool-select" class="active">Select</button>
          <button type="button" id="tool-cable">Cable</button>
          <button type="button" id="tool-reset">Reset lab</button>
        </div>
        <svg id="topo-svg" viewBox="0 0 1200 720"></svg>
      </div>
      <aside class="inspector" id="inspector"></aside>
    </div>`;

  const state = { tool: 'select', cableFrom: null, selected: null, drag: null, lastPing: '' };
  const svg = root.querySelector('#topo-svg');
  const palette = root.querySelector('#palette');
  palette.innerHTML = TYPES.map(([type, label]) =>
    `<button type="button" class="device-tool" draggable="true" data-type="${type}">${label}</button>`
  ).join('');

  palette.addEventListener('dragstart', (event) => {
    event.dataTransfer.setData('text/device-type', event.target.dataset.type || '');
  });
  svg.addEventListener('dragover', (event) => event.preventDefault());
  svg.addEventListener('drop', async (event) => {
    event.preventDefault();
    const type = event.dataTransfer.getData('text/device-type');
    if (!type) return;
    const point = pointFromEvent(svg, event);
    await api.topology({ op: 'add', type, x: point.x, y: point.y });
    draw();
  });

  root.querySelector('#tool-select').onclick = () => setTool('select');
  root.querySelector('#tool-cable').onclick = () => setTool('cable');
  root.querySelector('#tool-reset').onclick = async () => {
    state.selected = null;
    state.cableFrom = null;
    await api.topology({ op: 'reset' });
    draw();
  };

  svg.addEventListener('pointerdown', onPointerDown);
  window.addEventListener('pointermove', onPointerMove);
  window.addEventListener('pointerup', onPointerUp);

  function setTool(tool) {
    state.tool = tool;
    state.cableFrom = null;
    root.querySelector('#tool-select').classList.toggle('active', tool === 'select');
    root.querySelector('#tool-cable').classList.toggle('active', tool === 'cable');
    draw();
  }

  function model() {
    return api.session().topology;
  }

  function draw() {
    const { devices, links, issues } = model();
    const linkMarkup = links.map((link) => {
      const a = devices.find((device) => device.id === link.a);
      const b = devices.find((device) => device.id === link.b);
      if (!a || !b) return '';
      const color = link.status === 'up' ? '#3ddc97' : '#ff5d73';
      const selected = state.selected && state.selected.kind === 'link' && state.selected.id === link.id;
      return `<line data-link="${link.id}" x1="${a.x}" y1="${a.y}" x2="${b.x}" y2="${b.y}" stroke="${color}" stroke-width="${selected ? 5 : 3}" stroke-dasharray="${link.status === 'up' ? '' : '7 5'}" />`;
    }).join('');
    const nodeMarkup = devices.map((device) => deviceMarkup(device, state)).join('');
    svg.innerHTML = `<g>${linkMarkup}${nodeMarkup}</g>`;
    renderInspector(root.querySelector('#inspector'), model(), state, api, draw);
    const issueBox = root.querySelector('#inspector .issues');
    if (issueBox) issueBox.textContent = issues.length ? issues.join(' ') : '';
  }

  function onPointerDown(event) {
    const link = event.target.closest('[data-link]');
    const node = event.target.closest('[data-device]');
    if (link && state.tool === 'select') {
      state.selected = { kind: 'link', id: link.dataset.link };
      draw();
      return;
    }
    if (!node) {
      if (event.target === svg || event.target.tagName === 'svg') {
        state.selected = null;
        state.cableFrom = null;
        draw();
      }
      return;
    }
    const id = node.dataset.device;
    if (state.tool === 'cable') {
      if (!state.cableFrom) state.cableFrom = id;
      else if (state.cableFrom !== id) {
        const from = state.cableFrom;
        state.cableFrom = null;
        api.topology({ op: 'connect', a: from, b: id }).then(draw).catch((err) => window.alert(err.message));
      }
      draw();
      return;
    }
    state.selected = { kind: 'device', id };
    const device = model().devices.find((item) => item.id === id);
    state.drag = { id, dx: event.clientX, dy: event.clientY, x: device.x, y: device.y, pointer: event.pointerId };
    svg.setPointerCapture(event.pointerId);
    draw();
  }

  function onPointerMove(event) {
    if (!state.drag) return;
    const device = model().devices.find((item) => item.id === state.drag.id);
    if (!device) return;
    const scale = svg.getBoundingClientRect().width / 1200;
    device.x = Math.round(state.drag.x + (event.clientX - state.drag.dx) / (scale || 1));
    device.y = Math.round(state.drag.y + (event.clientY - state.drag.dy) / ((svg.getBoundingClientRect().height / 720) || 1));
    const group = svg.querySelector(`[data-device="${device.id}"]`);
    if (group) group.setAttribute('transform', `translate(${device.x} ${device.y})`);
    const lines = svg.querySelectorAll(`[data-link]`);
    const links = model().links;
    lines.forEach((line) => {
      const link = links.find((item) => item.id === line.dataset.link);
      if (!link) return;
      const a = model().devices.find((item) => item.id === link.a);
      const b = model().devices.find((item) => item.id === link.b);
      if (!a || !b) return;
      line.setAttribute('x1', a.x);
      line.setAttribute('y1', a.y);
      line.setAttribute('x2', b.x);
      line.setAttribute('y2', b.y);
    });
  }

  async function onPointerUp() {
    if (!state.drag) return;
    const device = model().devices.find((item) => item.id === state.drag.id);
    const moved = { id: state.drag.id, x: device.x, y: device.y };
    state.drag = null;
    await api.topology({ op: 'move', ...moved });
    draw();
  }

  draw();
  return { refresh: draw, destroy() {
    window.removeEventListener('pointermove', onPointerMove);
    window.removeEventListener('pointerup', onPointerUp);
  } };
}

function pointFromEvent(svg, event) {
  const rect = svg.getBoundingClientRect();
  return {
    x: Math.round(((event.clientX - rect.left) / rect.width) * 1200),
    y: Math.round(((event.clientY - rect.top) / rect.height) * 720)
  };
}

function deviceMarkup(device, state) {
  const color = COLORS[device.type] || '#9fb4c9';
  const selected = state.selected && state.selected.kind === 'device' && state.selected.id === device.id;
  const cable = state.cableFrom === device.id;
  return `
    <g data-device="${device.id}" transform="translate(${device.x} ${device.y})" style="cursor:grab">
      <rect x="-28" y="-28" width="56" height="56" rx="10" fill="#121a26" stroke="${cable ? '#fff' : color}" stroke-width="${selected ? 3 : 2}"/>
      ${icon(device.type, color)}
      <text class="node-label" y="46" text-anchor="middle">${escapeXml(device.name)}</text>
      <text class="node-label" y="62" text-anchor="middle" fill="#93a4b8" font-size="11">${escapeXml(device.ip || device.type)}</text>
    </g>`;
}

function icon(type, color) {
  const common = `fill="none" stroke="${color}" stroke-width="2"`;
  if (type === 'server') return `<rect x="-12" y="-16" width="24" height="8" rx="1" ${common}/><rect x="-12" y="-6" width="24" height="8" rx="1" ${common}/><rect x="-12" y="4" width="24" height="8" rx="1" ${common}/>`;
  if (type === 'switch') return `<rect x="-16" y="-8" width="32" height="16" rx="2" ${common}/><path d="M-10 0h4M-2 0h4M6 0h4" stroke="${color}" stroke-width="2"/>`;
  if (type === 'router') return `<circle cx="0" cy="2" r="10" ${common}/><path d="M0 -16 v6M-8 -12 l4 6M8 -12 l-4 6" stroke="${color}" stroke-width="2"/>`;
  if (type === 'firewall') return `<path d="M0 -16 l14 6 v10 c0 10 -14 16 -14 16s-14-6 -14-16v-10z" ${common}/>`;
  if (type === 'ap') return `<path d="M-12 6c4-10 20-10 24 0M-6 6c2-5 10-5 12 0" stroke="${color}" stroke-width="2" fill="none"/><circle cx="0" cy="8" r="2" fill="${color}"/>`;
  if (type === 'printer') return `<rect x="-14" y="-4" width="28" height="16" rx="2" ${common}/><path d="M-8 -4 v-8 h16 v8" ${common}/>`;
  if (type === 'cloud') return `<ellipse cx="0" cy="0" rx="16" ry="10" ${common}/>`;
  if (type === 'laptop') return `<rect x="-14" y="-10" width="28" height="16" rx="2" ${common}/><path d="M-18 10 h36" stroke="${color}" stroke-width="2"/>`;
  return `<rect x="-14" y="-12" width="28" height="18" rx="2" ${common}/><path d="M-8 12 h16" stroke="${color}" stroke-width="2"/>`;
}

function renderInspector(host, topology, state, api, draw) {
  const device = state.selected && state.selected.kind === 'device'
    ? topology.devices.find((item) => item.id === state.selected.id) : null;
  const link = state.selected && state.selected.kind === 'link'
    ? topology.links.find((item) => item.id === state.selected.id) : null;
  if (link) {
    const a = topology.devices.find((item) => item.id === link.a);
    const b = topology.devices.find((item) => item.id === link.b);
    host.innerHTML = `
      <h3>Cable</h3>
      <p>${escapeHtml(a ? a.name : '?')} ↔ ${escapeHtml(b ? b.name : '?')}</p>
      <p>Status <span class="badge">${link.status}</span></p>
      <button type="button" id="flip">${link.status === 'up' ? 'Mark down' : 'Mark up'}</button>
      <button type="button" id="drop">Remove cable</button>
      <div class="issues"></div>
      <div class="legend"><span>Green up</span><span>Red down</span></div>`;
    host.querySelector('#flip').onclick = async () => {
      await api.topology({ op: 'link', id: link.id, status: link.status === 'up' ? 'down' : 'up' });
      draw();
    };
    host.querySelector('#drop').onclick = async () => {
      await api.topology({ op: 'disconnect', id: link.id });
      state.selected = null;
      draw();
    };
    return;
  }
  if (!device) {
    host.innerHTML = `<h3>Inspector</h3><p class="note">Select a device or cable. The starter map is the campaign LAN: kali, the gateway, scanme, and target.</p><div class="issues"></div>`;
    return;
  }
  const services = servicesFor(api.session(), device.ip);
  host.innerHTML = `
    <h3>${escapeHtml(device.type)} ${device.live ? '<span class="badge">live</span>' : ''}</h3>
    <label>Name <input id="dev-name" value="${escapeAttr(device.name)}"></label>
    <label>IPv4 <input id="dev-ip" value="${escapeAttr(device.ip)}" ${device.live ? 'readonly' : ''}></label>
    <label>MAC <input id="dev-mac" value="${escapeAttr(device.mac)}" ${device.live ? 'readonly' : ''}></label>
    <label>Notes <textarea id="dev-notes">${escapeHtml(device.notes || '')}</textarea></label>
    <p class="note">${services || 'No simulated listeners on this address.'}</p>
    <button type="button" id="save-dev">Apply</button>
    <button type="button" id="ping-dev">Ping</button>
    <button type="button" id="del-dev">Remove</button>
    <pre id="ping-out" class="note">${escapeHtml(state.lastPing || '')}</pre>
    <div class="issues"></div>`;
  host.querySelector('#save-dev').onclick = async () => {
    await api.topology({
      op: 'update',
      id: device.id,
      name: host.querySelector('#dev-name').value,
      ip: host.querySelector('#dev-ip').value,
      mac: host.querySelector('#dev-mac').value,
      notes: host.querySelector('#dev-notes').value
    });
    draw();
  };
  host.querySelector('#ping-dev').onclick = async () => {
    const target = device.pingTarget || device.ip || device.name;
    const result = await api.command(`ping ${target}`);
    state.lastPing = result.output || '';
    draw();
  };
  host.querySelector('#del-dev').onclick = async () => {
    await api.topology({ op: 'remove', id: device.id });
    state.selected = null;
    draw();
  };
}

function servicesFor(session, ip) {
  if (!ip) return '';
  const rows = (session.network.sockets || []).filter((socket) => socket.localAddress === ip);
  if (!rows.length) return '';
  return 'Listeners: ' + rows.map((socket) => `${socket.process}:${socket.localPort}`).join(', ');
}

function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>]/g, (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[ch]));
}
function escapeAttr(value) {
  return escapeHtml(value).replace(/"/g, '&quot;');
}
function escapeXml(value) {
  return escapeHtml(value);
}
