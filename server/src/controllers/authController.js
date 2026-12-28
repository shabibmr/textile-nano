const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { Op } = require('sequelize');
const { User, UserGroup, Company } = require('../models');

function jwtSecret() {
    const secret = process.env.JWT_SECRET;
    if (typeof secret !== 'string' || !secret.trim()) {
        throw new Error('JWT_SECRET is required');
    }
    return secret.trim();
}

function publicUser(user, companies) {
    const groupName = user.UserGroup?.groupName;
    return {
        id: String(user.userId),
        userId: user.userId,
        username: user.username,
        email: user.email || user.username,
        displayName: user.fullName || user.username,
        role: groupName || 'admin',
        isActive: user.isActive,
        // The users table has no company membership. Company is the business
        // boundary in this schema, so every active company is visible.
        tenants: companies.map((company) => ({
            id: String(company.companyId),
            name: company.companyName,
            logo: company.logo,
            isActive: company.isActive !== false,
            role: 'owner'
        }))
    };
}

async function activeCompanies() {
    return Company.findAll({ where: { isActive: true }, order: [['companyId', 'ASC']] });
}

async function loadUser(where, model = User) {
    return model.findOne({
        where,
        include: [{ model: UserGroup }]
    });
}

exports.register = async (req, res) => {
    try {
        const existing = await User.count();
        if (existing > 0) {
            return res.status(403).send({
                error: 'Registration is closed. Sign in with an existing user.'
            });
        }

        const email = typeof req.body.email === 'string' ? req.body.email.trim() : '';
        const username = (typeof req.body.username === 'string' && req.body.username.trim())
            || email;
        const password = req.body.password;
        if (!username || typeof password !== 'string' || password.length < 8) {
            return res.status(400).send({
                error: 'A username or email and a password of at least 8 characters are required.'
            });
        }

        const user = await User.create({
            username,
            email: email || null,
            passwordHash: await bcrypt.hash(password, 10),
            fullName: req.body.fullName || req.body.displayName || username,
            isActive: true
        });
        const saved = await loadUser({ userId: user.userId });
        const token = jwt.sign({ id: saved.userId }, jwtSecret(), { expiresIn: '24h' });
        res.status(201).send({ user: publicUser(saved, await activeCompanies()), token });
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.login = async (req, res) => {
    try {
        const key = (req.body.username || req.body.email || '').trim();
        const password = req.body.password;
        if (!key || typeof password !== 'string') {
            return res.status(400).send({ error: 'Email and password are required.' });
        }

        const user = await loadUser({
            [Op.or]: [{ email: key }, { username: key }]
        }, User.scope('withPassword'));
        if (!user || user.isActive === false || !(await bcrypt.compare(password, user.passwordHash))) {
            return res.status(401).send({ error: 'Login failed. Check authentication credentials.' });
        }

        const token = jwt.sign({ id: user.userId }, jwtSecret(), { expiresIn: '24h' });
        res.send({ user: publicUser(user, await activeCompanies()), token });
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.me = async (req, res) => {
    try {
        const user = await loadUser({ userId: req.user.userId });
        if (!user) return res.status(401).send({ error: 'Please authenticate.' });
        res.send(publicUser(user, await activeCompanies()));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};
