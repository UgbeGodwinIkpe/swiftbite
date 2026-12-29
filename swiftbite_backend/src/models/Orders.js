
const mongoose = require('mongoose');

const orderSchema = new mongoose.Schema({
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  restaurant: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'RestaurantStore',
    required: true,
  },
  deliveryPerson: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    default: null,
  },
  customerName: {
    type: String,
    required: true,
    trim: true,
  },

  phone: {
    type: String,
    required: true,
    trim: true,
  },

  address: {
    type: String,
    required: true,
    trim: true,
  },

  items: [
    {
      food: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'FoodMenu',
        required: true,
      },
      name: {
        type: String,
        required: true,
      },
      quantity: {
        type: Number,
        required: true,
        min: 1,
      },
      price: {
        type: Number,
        required: true,
      },
    },
  ],

  subtotal: {
    type: Number,
    required: true,
  },

  deliveryFee: {
    type: Number,
    default: 1000,
  },

  total: {
    type: Number,
    required: true,
  },

  paymentMethod: {
    type: String,
    enum: ['Cash on Delivery', 'Card Payment (Demo)'],
    default: 'Cash on Delivery',
  },

  paymentStatus: {
    type: String,
    default: 'Pending',
  },

  orderStatus: {
    type: String,
    default: 'Pending',
  },
}, {
  timestamps: true,
});

module.exports = mongoose.model('Orders', orderSchema);
