function getRedisUrl() {
  const value = process.env.REDIS_URL;
  if (!value) {
    throw new Error("REDIS_URL is required");
  }

  let url;
  try {
    url = new URL(value);
  } catch {
    throw new Error("REDIS_URL must be a valid redis:// or rediss:// URL");
  }

  if (!["redis:", "rediss:"].includes(url.protocol) || !url.hostname) {
    throw new Error("REDIS_URL must be a valid redis:// or rediss:// URL");
  }

  return value;
}

// Call this after environment variables have been loaded.
export function getRedisConfig() {
  return {
    url: getRedisUrl(),
    producerOptions: {
      lazyConnect: true,
      connectTimeout: 5000,
      enableOfflineQueue: false,
      maxRetriesPerRequest: 1,
    },
    workerOptions: {
      lazyConnect: true,
      connectTimeout: 5000,
      maxRetriesPerRequest: null,
    },
  };
}
