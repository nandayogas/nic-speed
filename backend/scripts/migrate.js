import 'dotenv/config';
import { readdir, readFile } from 'node:fs/promises';
import { join } from 'node:path';
import pg from 'pg';

const client = new pg.Client({ connectionString: process.env.DATABASE_URL });
await client.connect();

const dir = join(import.meta.dirname, '..', 'db', 'migrations');
const files = (await readdir(dir)).filter((f) => f.endsWith('.sql')).sort();

for (const file of files) {
  const sql = await readFile(join(dir, file), 'utf8');
  await client.query(sql);
  console.log(`Migrasi dijalankan: ${file}`);
}

await client.end();
console.log('Selesai.');
