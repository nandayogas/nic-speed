import { Router } from 'express';
import { pool } from '../lib/db.js';
import { requireAuth, requireRole, asyncHandler } from '../lib/middleware.js';

const router = Router();
const COMPAT = ['VERIFIED', 'PARTIAL', 'NOT_TESTED', 'UNSUPPORTED'];

const toController = (c) => ({
  id: c.id,
  name: c.name,
  manufacturer: c.manufacturer,
  model: c.model,
  processorFamily: c.processor_family,
  compatibility: c.compatibility,
  protocolVersion: c.protocol_version,
  documentation: c.documentation,
});

router.get('/', requireAuth, asyncHandler(async (_req, res) => {
  const { rows } = await pool.query('SELECT * FROM controllers ORDER BY name');
  res.json({ controllers: rows.map(toController) });
}));

// Hanya ADMIN dan ENGINEER yang boleh menambah entri library
router.post('/', requireAuth, requireRole('ADMIN', 'ENGINEER'), asyncHandler(async (req, res) => {
  const b = req.body ?? {};
  if (!b.name?.trim()) return res.status(400).json({ error: 'name_required' });
  const compatibility = b.compatibility ?? 'NOT_TESTED';
  if (!COMPAT.includes(compatibility)) return res.status(400).json({ error: 'compatibility_invalid' });

  const { rows } = await pool.query(
    `INSERT INTO controllers (name, manufacturer, model, processor_family, compatibility, protocol_version, documentation)
     VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *`,
    [b.name.trim(), b.manufacturer ?? null, b.model ?? null, b.processorFamily ?? null,
     compatibility, b.protocolVersion ?? null, b.documentation ?? null]
  );
  res.status(201).json({ controller: toController(rows[0]) });
}));

export default router;
