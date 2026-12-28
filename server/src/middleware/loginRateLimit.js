'use strict';

const WINDOW_MS = 60 * 1000;
const MAX_ATTEMPTS = 10;

// Bounds password guessing and bcrypt work, per client address.
module.exports = ({ now = Date.now } = {}) => {
    const clients = new Map();

    return (req, res, next) => {
        const time = now();
        for (const [ip, client] of clients) {
            if (time >= client.resetAt) clients.delete(ip);
        }
        const client = clients.get(req.ip) || { attempts: 0, resetAt: time + WINDOW_MS };
        clients.set(req.ip, client);
        if (client.attempts >= MAX_ATTEMPTS) {
            res.set('Retry-After', String(Math.ceil((client.resetAt - time) / 1000)));
            return res.status(429).send({ error: 'Too many login attempts. Try again shortly.' });
        }
        client.attempts++;
        return next();
    };
};
