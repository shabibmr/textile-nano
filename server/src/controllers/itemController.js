const { fromSchemaBody, schemaJson } = require('./genericController');
const stockService = require('../services/stockService');

function presentItem(item) {
    return schemaJson(item, 'both');
}
const { Item, ItemBatch, InventoryGroup, ItemCategory, Brand, Uom, TaxMaster } = require('../models');

async function withOnHand(item) {
    const [quantity] = await stockService.onHandFor([item]);
    const json = presentItem(item);
    json.quantityOnHand = quantity;
    json.quantity_on_hand = quantity;
    return json;
}

async function withOnHandList(items) {
    const quantities = await stockService.onHandFor(items);
    return items.map((item, index) => {
        const json = presentItem(item);
        json.quantityOnHand = quantities[index];
        json.quantity_on_hand = quantities[index];
        return json;
    });
}

exports.create = async (req, res) => {
    try {
        const item = await Item.create(fromSchemaBody(Item, req.body));
        res.status(201).send(await withOnHand(item));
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
        res.send(await withOnHandList(items));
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
        res.send(await withOnHand(item));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};

exports.update = async (req, res) => {
    try {
        const item = await Item.findByPk(req.params.id);
        if (!item) return res.status(404).send({ error: 'Item not found' });

        await item.update(fromSchemaBody(Item, req.body));
        res.send(await withOnHand(item));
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
        res.send(await withOnHandList(items));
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
        res.send(await withOnHandList(items));
    } catch (error) {
        res.status(500).send({ error: error.message });
    }
};
