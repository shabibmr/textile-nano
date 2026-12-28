const jwt = require('jsonwebtoken');
const { User } = require('../models');

const auth = async (req, res, next) => {
    try {
        const token = req.header('Authorization')?.replace('Bearer ', '');

        if (!token) {
            throw new Error();
        }

        const secret = process.env.JWT_SECRET;
        if (typeof secret !== 'string' || !secret.trim()) {
            throw new Error();
        }
        const decoded = jwt.verify(token, secret.trim());
        const user = await User.findByPk(decoded.id);

        if (!user || user.isActive === false) {
            throw new Error();
        }

        req.token = token;
        req.user = user;
        req.user.id = user.userId;
        next();
    } catch (error) {
        res.status(401).send({ error: 'Please authenticate.' });
    }
};

module.exports = auth;
