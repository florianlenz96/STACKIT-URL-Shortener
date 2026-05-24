import express from 'express';
import cors from 'cors';
import crypto from 'crypto';
import { pool, initDb } from './db.js';
import { client as redisClient, initCache } from './cache.js';

const app = express();
const PORT = process.env.PORT || 3000;
const PUBLIC_BASE_URL = process.env.PUBLIC_BASE_URL || `http://localhost:${PORT}`;

const BASE62 = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

function generateShortCode(length = 6) {
  const bytes = crypto.randomBytes(length);
  return Array.from(bytes).map((b) => BASE62[b % 62]).join('');
}

app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use('/api', cors());

app.get('/healthz', (_req, res) => {
  res.json({ status: 'ok' });
});

app.post('/api/shorten', async (req, res) => {
  const { url } = req.body;

  if (!url || typeof url !== 'string' || (!url.startsWith('http://') && !url.startsWith('https://'))) {
    return res.status(400).json({ error: 'Invalid URL. Must start with http:// or https://' });
  }

  // Retry on the rare chance of a short-code collision (PG unique violation = 23505)
  let shortCode;
  let inserted = false;
  for (let attempt = 0; attempt < 5; attempt++) {
    shortCode = generateShortCode();
    try {
      await pool.query('INSERT INTO urls (short_code, original_url) VALUES ($1, $2)', [shortCode, url]);
      inserted = true;
      break;
    } catch (err) {
      if (err.code === '23505') continue;
      console.error(`Error inserting URL: ${err.message}`);
      return res.status(500).json({ error: 'Internal server error' });
    }
  }

  if (!inserted) {
    return res.status(500).json({ error: 'Could not generate a unique short code. Please try again.' });
  }

  // Best-effort cache write — do not let a Redis hiccup fail a successful shorten
  redisClient.set(`short:${shortCode}`, url, { EX: 3600 }).catch((err) =>
    console.log(`Cache write failed for ${shortCode}: ${err.message}`)
  );

  console.log(`Shortened: ${shortCode} → ${url}`);
  res.json({ shortCode, shortUrl: `${PUBLIC_BASE_URL}/${shortCode}` });
});

app.get('/api/stats/:code', async (req, res) => {
  const { code } = req.params;

  try {
    const result = await pool.query(
      'SELECT short_code, original_url, created_at FROM urls WHERE short_code = $1',
      [code]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Short code not found' });
    }

    const row = result.rows[0];

    // Redis may be unavailable — return 0 rather than failing the whole request
    let clicks = 0;
    try {
      clicks = parseInt(await redisClient.get(`clicks:${code}`), 10) || 0;
    } catch (err) {
      console.log(`Could not fetch click count for ${code}: ${err.message}`);
    }

    res.json({
      shortCode: row.short_code,
      url: row.original_url,
      clicks,
      createdAt: row.created_at,
    });
  } catch (err) {
    console.error(`Error fetching stats: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
});

app.get('/:code', async (req, res) => {
  const { code } = req.params;

  try {
    // Cache lookup — tolerate Redis being down
    let url = null;
    try {
      url = await redisClient.get(`short:${code}`);
    } catch (err) {
      console.log(`Cache read failed for ${code}: ${err.message}`);
    }

    if (!url) {
      const result = await pool.query(
        'SELECT original_url FROM urls WHERE short_code = $1',
        [code]
      );

      if (result.rows.length === 0) {
        return res.status(404).send('<h1>404 — Short link not found</h1>');
      }

      url = result.rows[0].original_url;

      // Best-effort cache repopulation
      redisClient.set(`short:${code}`, url, { EX: 3600 }).catch((err) =>
        console.log(`Cache repopulate failed for ${code}: ${err.message}`)
      );
    }

    // Fire-and-forget click counter; set a 30-day TTL on first click to bound Redis memory
    redisClient.incr(`clicks:${code}`).then((count) => {
      if (count === 1) redisClient.expire(`clicks:${code}`, 30 * 24 * 3600).catch(() => {});
    }).catch(() => {});

    console.log(`Redirect: ${code} → ${url}`);
    res.redirect(302, url);
  } catch (err) {
    console.error(`Error resolving short code: ${err.message}`);
    res.status(500).send('<h1>500 — Internal server error</h1>');
  }
});

async function start() {
  await initDb();
  // Connect Redis in the background — all routes tolerate Redis being unavailable
  initCache().catch((err) => console.error(`Redis init failed: ${err.message}`));

  app.listen(PORT, () => {
    console.log(`Server listening on port ${PORT}`);
  });
}

start();
