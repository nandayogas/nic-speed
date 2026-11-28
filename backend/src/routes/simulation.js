import { Router } from 'express';
import { requireAuth, asyncHandler } from '../lib/middleware.js';

const router = Router();

// Data acak, tidak berasal dari controller apa pun. Selalu diberi label SIMULATION.
router.get('/telemetry', requireAuth, asyncHandler(async (_req, res) => {
  const t = Date.now() / 1000;
  const noise = () => (Math.random() - 0.5) * 40;
  res.json({
    source: 'SIMULATION',
    label: 'SIMULATION',
    timestamp: new Date().toISOString(),
    rpm: Math.round(3000 + 2000 * Math.sin(t / 4) + noise()),
    voltageV: +(12.6 + 0.3 * Math.sin(t / 7)).toFixed(2),
    temperatureC: +(78 + 4 * Math.sin(t / 15)).toFixed(1),
  });
}));

export default router;
