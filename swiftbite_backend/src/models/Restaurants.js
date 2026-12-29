
const mongoose = require('mongoose');

const restaurantSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    trim: true,
  },
  owner: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    default: null,
  },
  description: {
    type: String,
    default: '',
  },
  image: {
    type: String,
    default: '',
  },
  rating: {
    type: Number,
    default: 0,
  },
  deliveryTime: {
    type: String,
    default: '25-35 min',
  },
  deliveryFee: {
    type: Number,
    default: 1000,
  },
  category: {
    type: String,
    default: 'Restaurants',
  },
  isOpen: {
    type: Boolean,
    default: true,
  },
}, { timestamps: true });

module.exports = mongoose.model('RestaurantStore', restaurantSchema);
