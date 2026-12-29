const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const sequelize = require('./config/database');
require('./models'); // Ensure all models are registered
const { checkDatabase, readinessHandler } = require('./services/databaseLifecycle');
const auth = require('./middleware/auth');

// Load environment variables
dotenv.config();

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Import routes
const authRoutes = require('./routes/authRoutes');
const itemRoutes = require('./routes/itemRoutes');
const ledgerRoutes = require('./routes/ledgerRoutes');
const voucherRoutes = require('./routes/voucherRoutes');
const contactRoutes = require('./routes/contactRoutes');
const employeeRoutes = require('./routes/employeeRoutes');
const fiscalYearRoutes = require('./routes/fiscalYearRoutes');
const attendanceRoutes = require('./routes/attendanceRoutes');
const uomRoutes = require('./routes/uomRoutes');

// Import master routes
const {
    companyRoutes,
    branchRoutes,
    departmentRoutes,
    designationRoutes,
    brandRoutes,
    itemCategoryRoutes,
    taxMasterRoutes,
    inventoryGroupRoutes,
    godownRoutes,
    projectRoutes,
    costCenterRoutes,
    accountGroupRoutes,
    priceListRoutes,
    voucherConfigRoutes,
    userGroupRoutes,
    skuMasterRoutes,
    skuMappingRoutes,
    itemSkuRoutes,
    bomRoutes,
    uomConversionRoutes,
    productionRouteRoutes
} = require('./routes/masterRoutes');

// Every API route requires a user except the two calls that create the session.
app.use('/api', (req, res, next) => {
    if (req.method === 'POST' && (req.path === '/auth/login' || req.path === '/auth/register')) {
        return next();
    }
    return auth(req, res, next);
});

// Core routes
app.use('/api/auth', authRoutes);
const itemPropertyRoutes = require('./routes/itemPropertyRoutes');
const measurementPointRoutes = require('./routes/measurementPointRoutes');
const measurementPointItemRoutes = require('./routes/measurementPointItemRoutes');
app.use('/api/item-properties', itemPropertyRoutes);
app.use('/api/items/:itemId/measurement-points', measurementPointRoutes);
app.use('/api/measurement-points', measurementPointItemRoutes);
app.use('/api/items', itemRoutes);
app.use('/api/ledgers', ledgerRoutes);
app.use('/api/vouchers', voucherRoutes);
app.use('/api/contacts', contactRoutes);
app.use('/api/tailoring', require('./routes/tailoringRoutes'));
app.use('/api/employees', employeeRoutes);
app.use('/api/fiscal-years', fiscalYearRoutes);
app.use('/api/attendance', attendanceRoutes);
app.use('/api/uoms', uomRoutes);

// Master data routes
app.use('/api/companies', companyRoutes);
app.use('/api/branches', branchRoutes);
app.use('/api/departments', departmentRoutes);
app.use('/api/designations', designationRoutes);
app.use('/api/brands', brandRoutes);
app.use('/api/item-categories', itemCategoryRoutes);
app.use('/api/tax-masters', taxMasterRoutes);
app.use('/api/inventory-groups', inventoryGroupRoutes);
app.use('/api/godowns', godownRoutes);
app.use('/api/projects', projectRoutes);
app.use('/api/cost-centers', costCenterRoutes);
app.use('/api/account-groups', accountGroupRoutes);
app.use('/api/price-lists', priceListRoutes);
app.use('/api/voucher-configs', voucherConfigRoutes);
app.use('/api/user-groups', userGroupRoutes);

// Inventory routes
app.use('/api/sku-masters', skuMasterRoutes);
app.use('/api/sku-mappings', skuMappingRoutes);
app.use('/api/item-skus', itemSkuRoutes);
app.use('/api/bom', bomRoutes);
app.use('/api/uom-conversions', uomConversionRoutes);
app.use('/api/production-routes', productionRouteRoutes);

// Backward compatibility (legacy routes - can be removed later)
app.use('/api/products', itemRoutes); // Redirect old product routes to items
app.use('/api/accounts', ledgerRoutes); // Redirect old account routes to ledgers

// NEW: Transaction routes (all 17+ transaction endpoints)
const transactionRoutes = require('./routes/transactionRoutes');
app.use('/api/transactions', transactionRoutes);
const reportRoutes = require('./routes/reportRoutes');
app.use('/api/reports', reportRoutes);

// Health endpoints: readiness confirms that the configured database is reachable.
app.get('/health/live', (_req, res) => res.json({ status: 'alive' }));
app.get('/health/ready', readinessHandler(sequelize));

// Basic route
app.get('/', (req, res) => {
    res.json({
        message: 'Textile Nano ERP API',
        version: '2.0',
        schema: 'MySQL Comprehensive ERP'
    });
});

// Port configuration
const PORT = process.env.PORT || 5000;

// Database connection and server start. Runtime never changes the schema.
async function startServer() {
    await checkDatabase(sequelize);
    console.log('Database connection established.');
    return app.listen(PORT, process.env.HOST, () => {
        console.log(`Server is running on port ${PORT}`);
    });
}

if (require.main === module) {
    startServer().catch(async () => {
        console.error('Unable to start: database connection failed.');
        try {
            await sequelize.close();
        } finally {
            process.exitCode = 1;
        }
    });
}

module.exports = { app, startServer };
