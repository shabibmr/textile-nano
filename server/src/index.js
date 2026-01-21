const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const sequelize = require('./config/database');
const models = require('./models'); // Ensure all models are registered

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

// Core routes
app.use('/api/auth', authRoutes);
app.use('/api/items', itemRoutes);
app.use('/api/ledgers', ledgerRoutes);
app.use('/api/vouchers', voucherRoutes);
app.use('/api/contacts', contactRoutes);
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

// Database connection and server start
async function startServer() {
    try {
        await sequelize.authenticate();
        console.log('Database connection has been established successfully.');

        // Sync models (in development)
        if (process.env.NODE_ENV === 'development') {
            await sequelize.sync({ alter: true });
            console.log('Database synced successfully.');
        }

        app.listen(PORT, () => {
            console.log(`Server is running on port ${PORT}`);
            console.log(`Available routes:`);
            console.log(`  - POST   /api/auth/register`);
            console.log(`  - POST   /api/auth/login`);
            console.log(`  - GET    /api/items`);
            console.log(`  - GET    /api/ledgers`);
            console.log(`  - GET    /api/vouchers`);
            console.log(`  - GET    /api/contacts`);
            console.log(`  - GET    /api/employees`);
            console.log(`  - GET    /api/fiscal-years`);
            console.log(`  - GET    /api/attendance`);
            console.log(`  - GET    /api/departments`);
            console.log(`  - ...and 20+ more endpoints`);
        });
    } catch (error) {
        console.error('Unable to connect to the database:', error);
    }
}

startServer();
