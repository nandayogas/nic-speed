import 'dotenv/config';
import express from 'express';
import authRoutes from './routes/auth.js';

if (!process.env.JWT_SECRET) {
  throw new Error('JWT_SECRET belum diset di backend/.env');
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

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'internal_error' });
});

const port = Number(process.env.PORT) || 4000;
app.listen(port, () => console.log(`NIC SPEED backend berjalan di :${port}`));
