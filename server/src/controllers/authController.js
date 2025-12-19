const { User, Tenant } = require('../models');
const jwt = require('jsonwebtoken');

const generateToken = (id) => {
    return jwt.sign({ id }, process.env.JWT_SECRET || 'your_jwt_secret_key_here', {
        expiresIn: '24h'
    });
};

exports.register = async (req, res) => {
    try {
        const { email, password, displayName, tenantName } = req.body;

        // Create Tenant first if tenantName is provided
        let tenant;
        if (tenantName) {
            tenant = await Tenant.create({ name: tenantName });
        }

        const user = await User.create({
            email,
            password,
            displayName,
            role: 'admin'
        });

        if (tenant) {
            await user.addTenant(tenant);
        }

        const token = generateToken(user.id);
        res.status(201).send({ user, token });
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;
        const user = await User.findOne({
            where: { email },
            include: [{ model: Tenant, as: 'tenants' }]
        });

        if (!user || !(await user.comparePassword(password))) {
            return res.status(401).send({ error: 'Login failed! Check authentication credentials' });
        }

        const token = generateToken(user.id);
        res.send({ user, token });
    } catch (error) {
        res.status(400).send(error);
    }
};

exports.me = async (req, res) => {
    const user = await User.findByPk(req.user.id, {
        include: [{ model: Tenant, as: 'tenants' }]
    });
    res.send(user);
};
