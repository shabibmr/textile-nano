'use strict';

const { Sequelize } = require('sequelize');
const { readDatabaseOptions } = require('./databaseOptions');
require('dotenv').config();

const { database, username, password, options } = readDatabaseOptions(process.env);
module.exports = new Sequelize(database, username, password, options);
