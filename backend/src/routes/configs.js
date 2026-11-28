import { Router } from 'express';
import { pool } from '../lib/db.js';
import { requireAuth, requireRole, asyncHandler } from '../lib/middleware.js';

const router = Router();
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// Parameter ignition tidak boleh disimpan sebelum validasi keselamatan.
const LOCKED_KEY = /ignition|timing|advance|dwell|rpm_?limit|cut_?rpm/i;

function findLockedKey(value) {
  if (value && typeof value === 'object') {
    for (const [key, inner] of Object.entries(value)) {
      if (LOCKED_KEY.test(key)) return key;
      const nested = findLockedKey(inner);
      if (nested) return nested;
    }
  }
  return null;
}

const toProfile = (p) => ({
  id: p.id,
  name: p.name,
  deviceId: p.device_id,
  locked: p.locked,
  payload: p.payload,
  createdAt: p.created_at,
});

router.get('/', requireAuth, asyncHandler(async (req, res) => {
  const deviceId = req.query.deviceId;
  if (deviceId !== undefined && !UUID.test(String(deviceId))) {
    return res.status(400).json({ error: 'device_invalid' });
  }
  const { rows } = deviceId
    ? await pool.query('SELECT * FROM config_profiles WHERE device_id = $1 ORDER BY created_at DESC', [deviceId])
    : await pool.query('SELECT * FROM config_profiles ORDER BY created_at DESC');
  res.json({ profiles: rows.map(toProfile) });
}));

router.post('/', requireAuth, requireRole('ADMIN', 'ENGINEER'), asyncHandler(async (req, res) => {
  const b = req.body ?? {};
  if (!b.name?.trim()) return res.status(400).json({ error: 'name_required' });
  if (!UUID.test(b.deviceId ?? '')) return res.status(400).json({ error: 'device_invalid' });

  const payload = b.payload ?? {};
  if (typeof payload !== 'object' || Array.isArray(payload)) {
    return res.status(400).json({ error: 'payload_invalid' });
  }
  const blocked = findLockedKey(payload);
  if (blocked) return res.status(400).json({ error: 'ignition_locked', key: blocked });

  const dev = await pool.query('SELECT id FROM devices WHERE id = $1', [b.deviceId]);
  if (!dev.rows[0]) return res.status(404).json({ error: 'device_not_found' });

  const { rows } = await pool.query(
    `INSERT INTO config_profiles (name, locked, payload, device_id)
     VALUES ($1, true, $2, $3) RETURNING *`,
    [b.name.trim(), payload, b.deviceId]
  );
  await pool.query(
    'INSERT INTO audit_logs (action, detail, user_id) VALUES ($1, $2, $3)',
    ['config.create', { name: rows[0].name, deviceId: b.deviceId }, req.user.sub]
  );
  res.status(201).json({ profile: toProfile(rows[0]) });
}));

export default router;
