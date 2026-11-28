import express from 'express';
import authRoutes from './routes/auth.js';
import controllerRoutes from './routes/controllers.js';
import simulationRoutes from './routes/simulation.js';
import deviceRoutes from './routes/devices.js';
import configRoutes from './routes/configs.js';
import diagnosticRoutes from './routes/diagnostics.js';

if (!process.env.JWT_SECRET) {
  throw new Error('JWT_SECRET belum diset');
}

const app = express();
app.use(express.json());

app.get('/api/health', (_req, res) => {
  res.json({
    service: 'nic-speed-backend',
    status: 'ok',
    mode: 'DEMO / SIMULATION',
    time: new Date().toISOString(),
  });
});

app.use('/api/auth', authRoutes);
app.use('/api/controllers', controllerRoutes);
app.use('/api/simulation', simulationRoutes);
app.use('/api/devices', deviceRoutes);
app.use('/api/configs', configRoutes);
app.use('/api/diagnostics', diagnosticRoutes);

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'internal_error' });
});

export default app;
