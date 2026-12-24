const { fromSchemaBody, schemaJson } = require('./genericController');

function presentItem(item) {
    return schemaJson(item, 'both');
}
const { Item, ItemBatch, InventoryGroup, ItemCategory, Brand, Uom, TaxMaster } = require('../models');

exports.create = async (req, res) => {
    try {
        const item = await Item.create(fromSchemaBody(Item, req.body));
        res.status(201).send(presentItem(item));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.findAll = async (req, res) => {
    try {
        const items = await Item.findAll({
            include: [
                { model: InventoryGroup, as: 'group' },
                { model: ItemCategory, as: 'category' },
                { model: Brand, as: 'brand' },
                { model: Uom, as: 'defaultUom' },
                { model: TaxMaster, as: 'tax' }
            ]
        });
        res.send(items.map(presentItem));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findOne = async (req, res) => {
    try {
        const item = await Item.findByPk(req.params.id, {
            include: [
                { model: InventoryGroup, as: 'group' },
                { model: ItemCategory, as: 'category' },
                { model: Brand, as: 'brand' },
                { model: Uom, as: 'defaultUom' },
                { model: TaxMaster, as: 'tax' },
                { model: ItemBatch, as: 'batches' }
            ]
        });
        if (!item) return res.status(404).send({ error: 'Item not found' });
        res.send(presentItem(item));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const item = await Item.findByPk(req.params.id);
        if (!item) return res.status(404).send({ error: 'Item not found' });

        await item.update(fromSchemaBody(Item, req.body));
        res.send(presentItem(item));
    } catch (error) {
        res.status(400).send({ error: error.message });
    }
};

exports.delete = async (req, res) => {
    try {
        const deleted = await Item.destroy({
            where: { itemId: req.params.id }
        });
        if (!deleted) return res.status(404).send({ error: 'Item not found' });
        res.send({ message: 'Item deleted successfully' });
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.findByCategory = async (req, res) => {
    try {
        const items = await Item.findAll({
            where: { categoryId: req.params.categoryId },
            include: [
                { model: Brand, as: 'brand' },
                { model: Uom, as: 'defaultUom' }
            ]
        });
        res.send(items.map(presentItem));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.searchByName = async (req, res) => {
    try {
        const { query } = req.query;
        const items = await Item.findAll({
            where: {
                itemName: {
                    [require('sequelize').Op.like]: `%${query}%`
                }
            },
            limit: 20
        });
        res.send(items.map(presentItem));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
