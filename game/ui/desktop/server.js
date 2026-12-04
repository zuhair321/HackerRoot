// HACKER ROOT — Desktop UI backend server
// Bridges the browser-based workstation UI (game/ui/desktop/) with the
// Node.js campaign simulation (game/index.js, game/ui/DesktopSession.js).
// Single-player, offline-only. All cybersecurity activity stays in simulation.

const express = require('express');
const path = require('path');
const { DesktopSession } = require('../DesktopSession');

const app = express();
const PORT = process.env.HACKERROOT_PORT || 8070;

app.use(express.json());

const desktopDir = __dirname;

app.get('/', (req, res) => {
  res.sendFile(path.join(desktopDir, 'index.html'));
});

// Serve the desktop UI static files
app.use(express.static(desktopDir));

const session = new DesktopSession();

// Ensure the game is booted before first request
session.start().catch((err) => {
  console.error('Failed to boot game session:', err);
});

// API: create / resume a campaign session
app.post('/api/session', async (req, res) => {
  const snap = await session.start();
  res.json({ session: snap, bootText: session.bootText });
});

// API: start a new campaign (wipes save)
app.post('/api/new-campaign', async (req, res) => {
  const result = await session.newCampaign();
  res.json({ session: result.session, bootText: session.bootText });
});

// API: execute a shell command
app.post('/api/command', async (req, res) => {
  const { line } = req.body || {};
  if (line === undefined) {
    return res.status(400).json({ error: 'Missing line' });
  }
  const result = await session.command(line);
  res.json(result);
});

// API: list files in a directory
app.get('/api/files', async (req, res) => {
  const { path: filePath } = req.query;
  const data = session.files(filePath);
  res.json(data);
});

// API: read a file
app.get('/api/file', async (req, res) => {
  const { path: filePath } = req.query;
  const data = session.readFile(filePath);
  res.json(data);
});

// API: write a file
app.post('/api/file', async (req, res) => {
  const { path: filePath, content } = req.body || {};
  if (filePath === undefined) {
    return res.status(400).json({ error: 'Missing path' });
  }
  const data = session.writeFile(filePath, content);
  res.json(data);
});

// API: topology actions (add/move/connect/reset device, etc.)
app.post('/api/topology', async (req, res) => {
  const body = req.body || {};
  const result = session.topologyAction(body);
  res.json(result);
});

// Health check
app.get('/api/health', (req, res) => {
  res.json({ ok: true, day: session.game.day });
});

app.listen(PORT, () => {
  console.log(`HACKER ROOT desktop UI server listening on http://localhost:${PORT}`);
  console.log(`Open http://localhost:${PORT} in a browser to start the campaign.`);
});

module.exports = app;
