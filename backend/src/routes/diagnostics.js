import { Router } from 'express';
import { pool } from '../lib/db.js';
import { requireAuth, requireRole, asyncHandler } from '../lib/middleware.js';

const router = Router();
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const SEVERITY = ['INFO', 'WARNING', 'ERROR'];

const toEvent = (e) => ({
  id: e.id,
  severity: e.severity,
  code: e.code,
  message: e.message,
  deviceId: e.device_id,
  deviceNickname: e.device_nickname ?? null,
  createdAt: e.created_at,
});

router.get('/', requireAuth, asyncHandler(async (_req, res) => {
  const { rows } = await pool.query(
    `SELECT e.*, d.nickname AS device_nickname
     FROM diagnostic_events e
     JOIN devices d ON d.id = e.device_id
     ORDER BY e.created_at DESC
     LIMIT 100`
  );
  res.json({ events: rows.map(toEvent) });
}));

router.post('/', requireAuth, requireRole('ADMIN', 'ENGINEER'), asyncHandler(async (req, res) => {
  const b = req.body ?? {};
  if (!UUID.test(b.deviceId ?? '')) return res.status(400).json({ error: 'device_invalid' });
  if (!SEVERITY.includes(b.severity)) return res.status(400).json({ error: 'severity_invalid' });
  if (!b.code?.trim() || !b.message?.trim()) return res.status(400).json({ error: 'code_message_required' });

  const dev = await pool.query('SELECT id FROM devices WHERE id = $1', [b.deviceId]);
  if (!dev.rows[0]) return res.status(404).json({ error: 'device_not_found' });

  const { rows } = await pool.query(
    `INSERT INTO diagnostic_events (severity, code, message, device_id)
     VALUES ($1, $2, $3, $4) RETURNING *`,
    [b.severity, b.code.trim(), b.message.trim(), b.deviceId]
  );
  res.status(201).json({ event: toEvent(rows[0]) });
}));

export default router;
