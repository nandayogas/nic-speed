import { Router } from 'express';
import { pool } from '../lib/db.js';
import { hashPassword, verifyPassword, signToken } from '../lib/auth.js';
import { requireAuth, asyncHandler } from '../lib/middleware.js';

const router = Router();
const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

const publicUser = (u) => ({ id: u.id, email: u.email, name: u.name, role: u.role });

// Akun pertama otomatis ADMIN, akun berikutnya VIEWER
router.post('/register', asyncHandler(async (req, res) => {
  const { email, name, password } = req.body ?? {};
  if (!EMAIL.test(email ?? '')) return res.status(400).json({ error: 'email_invalid' });
  if (!name?.trim()) return res.status(400).json({ error: 'name_required' });
  if (typeof password !== 'string' || password.length < 8) {
    return res.status(400).json({ error: 'password_min_8_chars' });
  }

  const count = await pool.query('SELECT COUNT(*)::int AS n FROM users');
  const role = count.rows[0].n === 0 ? 'ADMIN' : 'VIEWER';

  try {
    const { rows } = await pool.query(
      `INSERT INTO users (email, name, password_hash, role)
       VALUES ($1, $2, $3, $4) RETURNING id, email, name, role`,
      [email.toLowerCase(), name.trim(), hashPassword(password), role]
    );
    res.status(201).json({ user: publicUser(rows[0]) });
  } catch (err) {
    if (err.code === '23505') return res.status(409).json({ error: 'email_exists' });
    throw err;
  }
}));

router.post('/login', asyncHandler(async (req, res) => {
  const { email, password } = req.body ?? {};
  const { rows } = await pool.query(
    'SELECT * FROM users WHERE email = $1',
    [String(email ?? '').toLowerCase()]
  );
  const user = rows[0];
  if (!user || !verifyPassword(String(password ?? ''), user.password_hash)) {
    return res.status(401).json({ error: 'invalid_credentials' });
  }
  res.json({ token: signToken(user), user: publicUser(user) });
}));

router.get('/me', requireAuth, asyncHandler(async (req, res) => {
  const { rows } = await pool.query(
    'SELECT id, email, name, role FROM users WHERE id = $1',
    [req.user.sub]
  );
  if (!rows[0]) return res.status(404).json({ error: 'user_not_found' });
  res.json({ user: publicUser(rows[0]) });
}));

export default router;
