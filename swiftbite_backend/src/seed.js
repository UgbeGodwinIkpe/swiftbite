
require('dotenv').config();
const mongoose = require('mongoose');
const Restaurants = require('./models/Restaurants');

const restaurants = [
  {
    name: 'The Burger House',
    description: 'Delicious burgers made fresh every day.',
    image: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd',
    rating: 4.8,
    deliveryTime: '20-30 min',
    deliveryFee: 1000,
    category: 'Burgers',
    isOpen: true,
  },
  {
    name: 'Pizza Palace',
    description: 'Freshly baked pizza with delicious toppings.',
    image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591',
    rating: 4.7,
    deliveryTime: '25-35 min',
    deliveryFee: 1200,
    category: 'Pizza',
    isOpen: true,
  },
  {
    name: 'Chicken Republic',
    description: 'Tasty chicken meals for every occasion.',
    image: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec',
    rating: 4.6,
    deliveryTime: '20-35 min',
    deliveryFee: 1000,
    category: 'Chicken',
    isOpen: true,
  },
];

async function seedDatabase() {
  try {
    await mongoose.connect(process.env.MONGO_URI);

    await Restaurants.deleteMany({});
    await Restaurants.insertMany(restaurants);

    console.log('Restaurants added successfully!');
  } catch (error) {
    console.error('Seeding error:', error);
  } finally {
    await mongoose.disconnect();
  }
}

seedDatabase();
