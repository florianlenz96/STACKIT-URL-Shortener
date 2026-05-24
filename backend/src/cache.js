import { createClient } from 'redis';

const redisUrl = process.env.REDIS_URL || 'redis://localhost:6379';

const client = createClient({
  url: redisUrl,
  socket: redisUrl.startsWith('rediss://') ? { tls: true, rejectUnauthorized: false } : {},
});

client.on('error', (err) => console.log(`Redis error: ${err.message}`));

async function initCache(retries = 5, delayMs = 2000) {
  for (let attempt = 1; attempt <= retries; attempt++) {
    try {
      await client.connect();
      console.log('Redis connected');
      return;
    } catch (err) {
      console.log(`Redis connection attempt ${attempt}/${retries} failed: ${err.message}`);
      if (attempt === retries) {
        console.warn('Could not connect to Redis. Continuing without cache.');
        return;
      }
      await new Promise((resolve) => setTimeout(resolve, delayMs));
    }
  }
}

export { client, initCache };
