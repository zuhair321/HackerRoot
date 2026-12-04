// Visual workstation server. Serves the desktop client and forwards
// actions into one local campaign session. Does not touch the host shell.

const http = require('http');
const fs = require('fs');
const path = require('path');
const { DesktopSession } = require('./DesktopSession');

const PORT = Number(process.env.PORT) || 4173;
const HOST = '127.0.0.1';
const ROOT = path.resolve(__dirname, 'desktop');
const session = new DesktopSession();

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.json': 'application/json; charset=utf-8'
};

function send(res, status, body, type) {
  const payload = Buffer.isBuffer(body) ? body : Buffer.from(body);
  res.writeHead(status, {
    'Content-Type': type || 'application/json; charset=utf-8',
    'Content-Length': payload.length,
    'Cache-Control': 'no-store'
  });
  res.end(payload);
}

function sendJson(res, status, data) {
  send(res, status, JSON.stringify(data));
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    const chunks = [];
    let size = 0;
    req.on('data', (chunk) => {
      size += chunk.length;
      if (size > 1_000_000) {
        reject(Object.assign(new Error('Request too large'), { status: 413 }));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => {
      if (!chunks.length) return resolve({});
      try {
        resolve(JSON.parse(Buffer.concat(chunks).toString('utf8')));
      } catch (err) {
        reject(Object.assign(new Error('Invalid JSON'), { status: 400 }));
      }
    });
    req.on('error', reject);
  });
}

function staticFile(urlPath) {
  const clean = decodeURIComponent(urlPath.split('?')[0]);
  const rel = clean === '/' ? 'index.html' : clean.replace(/^\/+/, '');
  const file = path.resolve(ROOT, rel);
  if (file !== ROOT && !file.startsWith(ROOT + path.sep)) return null;
  if (!fs.existsSync(file) || !fs.statSync(file).isFile()) return null;
  return file;
}

const server = http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url, `http://${HOST}`);
    if (url.pathname.startsWith('/api/')) {
      await session.start();
      if (req.method === 'GET' && url.pathname === '/api/session') {
        return sendJson(res, 200, { bootText: session.bootText, session: session.snapshot() });
      }
      if (req.method === 'POST' && url.pathname === '/api/new-campaign') {
        return sendJson(res, 200, await session.newCampaign());
      }
      if (req.method === 'GET' && url.pathname === '/api/files') {
        return sendJson(res, 200, session.files(url.searchParams.get('path') || ''));
      }
      if (req.method === 'GET' && url.pathname === '/api/file') {
        return sendJson(res, 200, session.readFile(url.searchParams.get('path') || ''));
      }
      const body = req.method === 'POST' ? await readBody(req) : {};
      if (req.method === 'POST' && url.pathname === '/api/command') {
        return sendJson(res, 200, await session.command(body.line || ''));
      }
      if (req.method === 'POST' && url.pathname === '/api/file') {
        return sendJson(res, 200, session.writeFile(body.path || '', body.content));
      }
      if (req.method === 'POST' && url.pathname === '/api/topology') {
        return sendJson(res, 200, session.topologyAction(body));
      }
      return sendJson(res, 404, { error: 'Unknown API route' });
    }

    const file = staticFile(url.pathname);
    if (!file) return send(res, 404, 'Not found', 'text/plain; charset=utf-8');
    return send(res, 200, fs.readFileSync(file), TYPES[path.extname(file)] || 'application/octet-stream');
  } catch (err) {
    sendJson(res, err.status || 500, { error: err.message || 'Server error' });
  }
});

server.listen(PORT, HOST, () => {
  console.log(`HACKER ROOT desktop  http://${HOST}:${PORT}`);
});
