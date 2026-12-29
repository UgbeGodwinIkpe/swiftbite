
const express = require('express');
const FoodMenu = require('../models/Foods');

const router = express.Router();

// Get Foodss belonging to a restaurant
router.get('/:restaurantId', async (req, res) => {
  try {
    const { restaurantId } = req.params;

    if (!/^[0-9a-fA-F]{24}$/.test(restaurantId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid restaurant ID',
      });
    }

    const foods = await FoodMenu.find({
      restaurant: restaurantId,
      isAvailable: true,
    }).populate('restaurant', 'name');

    res.status(200).json({
      success: true,
      count: foods.length,
      data: foods,
    });
  } catch (error) {
    console.log(error)
    res.status(500).json({
      success: false,
      message: 'Failed to fetch Foodss',
    });
  }
});

module.exports = router;
