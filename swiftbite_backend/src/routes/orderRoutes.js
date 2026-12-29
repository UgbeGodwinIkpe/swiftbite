
const express = require('express');
const mongoose = require('mongoose');

const Order = require('../models/Orders');
const Food = require('../models/Foods');
const Restaurant = require('../models/Restaurants');
const User = require('../models/User');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// POST /api/orders
router.post('/', authMiddleware, async (req, res) => {
  try {
    const {
      customerName,
      phone,
      address,
      items,
      paymentMethod,
      restaurantId,
    } = req.body;

    // Validate customer details
    if (
      !customerName?.trim() ||
      !phone?.trim() ||
      !address?.trim()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Please provide all delivery details.',
      });
    }

    if (!mongoose.Types.ObjectId.isValid(restaurantId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid restaurant.',
      });
    }

    const restaurantExists = await Restaurant.findById(restaurantId);

    if (!restaurantExists) {
      return res.status(404).json({
        success: false,
        message: 'Restaurant not found.',
      });
    }

    // Validate order items
    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Your order must contain at least one food item.',
      });
    }

    // Validate payment method
    const allowedMethods = [
      'Cash on Delivery',
      'Card Payment (Demo)',
    ];

    if (!allowedMethods.includes(paymentMethod)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid payment method.',
      });
    }

    // Validate food IDs and quantities
    for (const item of items) {
      if (
        !mongoose.Types.ObjectId.isValid(item.foodId) ||
        !Number.isInteger(item.quantity) ||
        item.quantity < 1 ||
        item.quantity > 99
      ) {
        return res.status(400).json({
          success: false,
          message: 'Invalid food item or quantity.',
        });
      }
    }

    // Fetch real food prices from MongoDB
    const foodIds = [...new Set(items.map(item => item.foodId))];

    const foods = await Food.find({
      _id: { $in: foodIds },
      restaurant: restaurantId,
      isAvailable: true,
    });

    if (foods.length !== foodIds.length) {
      return res.status(400).json({
        success: false,
        message: 'One or more food items are unavailable.',
      });
    }

    // Calculate prices using database values
    const orderItems = items.map(item => {
      const food = foods.find(
        f => f._id.toString() === item.foodId
      );

      return {
        food: food._id,
        name: food.name,
        quantity: item.quantity,
        price: food.price,
      };
    });

    const subtotal = orderItems.reduce(
      (sum, item) => sum + item.price * item.quantity,
      0
    );

    const deliveryFee = 1000;
    const total = subtotal + deliveryFee;

    // Save order
    const order = await Order.create({
      user: req.user._id,
      restaurant: restaurantId,
      customerName: customerName.trim(),
      phone: phone.trim(),
      address: address.trim(),
      items: orderItems,
      subtotal,
      deliveryFee,
      total,
      paymentMethod,
    });

    return res.status(201).json({
      success: true,
      message: 'Order placed successfully!',
      data: order,
    });

  } catch (error) {
    console.error('Order creation error:', error);

    return res.status(500).json({
      success: false,
      message: 'Something went wrong while placing your order.',
    });
  }
});


// GET /api/orders
// router.get('/', async (req, res) => {
//   try {
//     console.log(req)
//     const orders = await Order.find()
//       .sort({ createdAt: -1 })
//       .populate('items.food', 'name image');
//     console.log(orders)
//     return res.status(200).json({
//       success: true,
//       count: orders.length,
//       data: orders,
//     });
//   } catch (error) {
//     console.error('Fetch orders error:', error);

//     return res.status(500).json({
//       success: false,
//       message: 'Failed to fetch orders.',
//     });
//   }
// });
// GET /api/orders
router.get('/', authMiddleware, async (req, res) => {
  try {
    const orders = await Order.find({
      user: req.user._id,
    })
      .sort({ createdAt: -1 })
      .populate('items.food', 'name image');

    return res.status(200).json({
      success: true,
      count: orders.length,
      data: orders,
    });
  } catch (error) {
    console.error('Fetch orders error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to fetch orders.',
    });
  }
});

// PATCH /api/orders/:orderId/status

router.patch('/:orderId/status', authMiddleware, async (req, res) => {
  try {
    const { orderId } = req.params;
    const { orderStatus } = req.body;

    if (req.user.role !== 'delivery') {
      return res.status(403).json({
        success: false,
        message: 'Only delivery riders can update delivery status.',
      });
    }

    if (!mongoose.Types.ObjectId.isValid(orderId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid order ID.',
      });
    }

    if (!['On the way', 'Delivered'].includes(orderStatus)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid delivery status.',
      });
    }

    const order = await Order.findOne({
      _id: orderId,
      deliveryPerson: req.user._id,
    });

    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Assigned order not found.',
      });
    }

    if (
      orderStatus === 'On the way' &&
      order.orderStatus !== 'Preparing'
    ) {
      return res.status(400).json({
        success: false,
        message: 'Order must be Preparing before delivery.',
      });
    }

    if (
      orderStatus === 'Delivered' &&
      order.orderStatus !== 'On the way'
    ) {
      return res.status(400).json({
        success: false,
        message: 'Order must be On the way before completion.',
      });
    }

    order.orderStatus = orderStatus;
    await order.save();

    return res.status(200).json({
      success: true,
      message: 'Delivery status updated successfully.',
      data: order,
    });

  } catch (error) {
    console.error('Order status update error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to update delivery status.',
    });
  }
});

router.get('/rider/assigned', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'delivery') {
      return res.status(403).json({
        success: false,
        message: 'Only delivery riders can view assigned orders.',
      });
    }

    const orders = await Order.find({
      deliveryPerson: req.user._id,
    })
      .sort({ createdAt: -1 })
      .populate('items.food', 'name image')
      .populate('restaurant', 'name');

    return res.status(200).json({
      success: true,
      count: orders.length,
      data: orders,
    });
  } catch (error) {
    console.error('Fetch assigned deliveries error:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to fetch assigned deliveries.',
    });
  }
});

router.patch('/:orderId/assign', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({
        success: false,
        message: 'Only administrators can assign deliveries.',
      });
    }

    const { orderId } = req.params;
    const { riderId } = req.body;

    if (
      !mongoose.Types.ObjectId.isValid(orderId) ||
      !mongoose.Types.ObjectId.isValid(riderId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid order ID or rider ID.',
      });
    }

    const rider = await User.findOne({
      _id: riderId,
      role: 'delivery',
    });

    if (!rider) {
      return res.status(404).json({
        success: false,
        message: 'Delivery rider not found.',
      });
    }

    const order = await Order.findById(orderId);

    if (!order) {
      return res.status(404).json({
        success: false,
        message: 'Order not found.',
      });
    }

    if (order.orderStatus !== 'Preparing') {
      return res.status(400).json({
        success: false,
        message: 'Only Preparing orders can be assigned.',
      });
    }

    order.deliveryPerson = rider._id;
    await order.save();

    return res.status(200).json({
      success: true,
      message: 'Delivery assigned successfully.',
      data: order,
    });
  } catch (error) {
    console.error('Assign delivery error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to assign delivery.',
    });
  }
});



module.exports = router;
