'use strict';

function required(env, name, { secret = false } = {}) {
    const value = env[name];
    if (typeof value !== 'string' || !value.trim()) {
        throw new Error(`Missing required database configuration: ${name}`);
    }
    return secret ? value : value.trim();
}

function readDatabaseOptions(env = process.env) {
    const database = required(env, 'DB_NAME');
    const username = required(env, 'DB_USER');
    const password = required(env, 'DB_PASSWORD', { secret: true });
    const host = required(env, 'DB_HOST');
    if (!/^[A-Za-z0-9_]+$/.test(database)) {
        throw new Error('DB_NAME must contain only letters, digits, or underscores.');
    }
    if (username.toLowerCase() === 'root') {
        throw new Error('Use a dedicated MySQL application user instead of root.');
    }
    const rawPort = env.DB_PORT ?? '3306';
    if (!/^\d+$/.test(rawPort) || Number(rawPort) < 1 || Number(rawPort) > 65535) {
        throw new Error('DB_PORT must be an integer between 1 and 65535.');
    }

    const tls = env.DB_TLS ?? 'false';
    if (!['true', 'false'].includes(tls)) {
        throw new Error('DB_TLS must be true or false.');
    }
    const loopback = ['localhost', '127.0.0.1', '::1'].includes(host.toLowerCase());
    if (env.NODE_ENV === 'production' && !loopback && tls !== 'true') {
        throw new Error('Remote production MySQL connections require DB_TLS=true.');
    }
    if (env.DB_TLS_CA && tls !== 'true') {
        throw new Error('DB_TLS_CA requires DB_TLS=true.');
    }

    return {
        database,
        username,
        password,
        options: {
            host,
            port: Number(rawPort),
            dialect: 'mysql',
            logging: false,
            pool: { max: 5, min: 0, acquire: 30000, idle: 10000 },
            dialectOptions: {
                connectTimeout: 10000,
                ...(tls === 'true' ? {
                    ssl: {
                        rejectUnauthorized: true,
                        ...(env.DB_TLS_CA ? { ca: env.DB_TLS_CA } : {})
                    }
                } : {})
            }
        }
    };
}

module.exports = { readDatabaseOptions };
