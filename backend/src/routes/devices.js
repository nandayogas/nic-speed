import { Router } from 'express';
import { pool } from '../lib/db.js';
import { requireAuth, requireRole, asyncHandler } from '../lib/middleware.js';

const router = Router();

const toDevice = (d) => ({
  id: d.id,
  nickname: d.nickname,
  connectionType: d.connection_type,
  authorized: d.authorized,
  isSimulated: d.is_simulated,
  createdAt: d.created_at,
});

router.get('/', requireAuth, asyncHandler(async (_req, res) => {
  const { rows } = await pool.query('SELECT * FROM devices ORDER BY created_at DESC');
  res.json({ devices: rows.map(toDevice) });
}));

// Saat ini hanya perangkat simulasi yang bisa dibuat.
// Koneksi nyata (BLE, Wi-Fi, USB, CAN, UART) menyusul di Tahap 3 dan 5.
router.post('/', requireAuth, requireRole('ADMIN', 'ENGINEER'), asyncHandler(async (req, res) => {
  const b = req.body ?? {};
  if (!b.nickname?.trim()) return res.status(400).json({ error: 'nickname_required' });
  if ((b.connectionType ?? 'SIMULATION') !== 'SIMULATION') {
    return res.status(400).json({ error: 'real_connection_not_implemented' });
  }

  const { rows } = await pool.query(
    `INSERT INTO devices (nickname, connection_type, authorized, is_simulated)
     VALUES ($1, 'SIMULATION', true, true) RETURNING *`,
    [b.nickname.trim()]
  );
  await pool.query(
    'INSERT INTO audit_logs (action, detail, user_id) VALUES ($1, $2, $3)',
    ['device.create', { nickname: rows[0].nickname }, req.user.sub]
  );
  res.status(201).json({ device: toDevice(rows[0]) });
}));

export default router;
