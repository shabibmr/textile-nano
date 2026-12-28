'use strict';

const reportService = require('../services/reportService');

function show(name) {
    return async (req, res) => {
        try {
            res.send(await reportService.build(name, req.query));
        } catch (error) {
            res.status(error.status || 500).send({ error: error.message });
        }
    };
}

module.exports = { show };
