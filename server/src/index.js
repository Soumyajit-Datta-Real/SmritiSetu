import express from 'express';
import cors from 'cors';
import compression from 'compression';
import path from 'path';
import fs from 'fs';
import { initDatabase } from './db/init.js';
import authRoutes from './routes/auth.js';
import patientRoutes from './routes/patients.js';
import gameRoutes from './routes/games.js';
import medicationRoutes from './routes/medications.js';
import messageRoutes from './routes/messages.js';
import emergencyRoutes from './routes/emergencies.js';
import syncRoutes from './routes/sync.js';
import dashboardRoutes from './routes/dashboard.js';
import ritualRoutes from './routes/ritual.js';
import familyRoutes from './routes/family.js';
import notesRoutes from './routes/notes.js';

const app = express();
const PORT = process.env.PORT || 3000;
const publicPath = path.join(process.cwd(), 'public');

initDatabase();

app.use(cors());
app.use(compression());
app.use(express.json({ limit: '2mb' }));

// Serve static web build if present in server/public
app.use(express.static(publicPath));

app.get('/health', (_req, res) => {
  res.json({ status: 'ok', service: 'smriti-setu-api', time: new Date().toISOString() });
});

app.use('/api/auth', authRoutes);
app.use('/api/patients', patientRoutes);
app.use('/api/games', gameRoutes);
app.use('/api/medications', medicationRoutes);
app.use('/api/messages', messageRoutes);
app.use('/api/emergencies', emergencyRoutes);
app.use('/api/sync', syncRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/ritual', ritualRoutes);
app.use('/api/family', familyRoutes);
app.use('/api/notes', notesRoutes);

// SPA fallback for frontend routing
app.get('*', (req, res, next) => {
  if (req.path.startsWith('/api') || req.path === '/health') {
    return next();
  }
  const indexPath = path.join(publicPath, 'index.html');
  if (fs.existsSync(indexPath)) {
    return res.sendFile(indexPath);
  }
  next();
});

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'internal', message: 'An unexpected error occurred' });
});

app.listen(PORT, () => {
  console.log(`Smriti Setu API running on http://localhost:${PORT}`);
});
