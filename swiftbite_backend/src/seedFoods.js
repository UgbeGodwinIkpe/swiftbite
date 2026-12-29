
require('dotenv').config();

const mongoose = require('mongoose');
const Restaurants = require('./models/Restaurants');
const Foods = require('./models/Foods');

async function seedFoods() {
  try {
    await mongoose.connect(process.env.MONGO_URI);

    const restaurants = await Restaurants.find();

    const burgerHouse = restaurants.find(
      r => r.name === 'The Burger House'
    );

    const pizzaPalace = restaurants.find(
      r => r.name === 'Pizza Palace'
    );

    const chickenRepublic = restaurants.find(
      r => r.name === 'Chicken Republic'
    );

    if (!burgerHouse || !pizzaPalace || !chickenRepublic) {
      throw new Error('Please seed restaurants first.');
    }

    await Foods.deleteMany({});

    const foods = [
      {
        restaurant: burgerHouse._id,
        name: 'Classic Beef Burger',
        description: 'Juicy beef patty with fresh vegetables.',
        image: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd',
        price: 4500,
        category: 'Burgers',
      },
      {
        restaurant: burgerHouse._id,
        name: 'Chicken Burger',
        description: 'Crispy chicken with fresh lettuce.',
        image: 'https://images.unsplash.com/photo-1606755962773-d324e0a13086',
        price: 3800,
        category: 'Burgers',
      },
      {
        restaurant: pizzaPalace._id,
        name: 'Pepperoni Pizza',
        description: 'Classic pizza topped with pepperoni.',
        image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591',
        price: 8500,
        category: 'Pizza',
      },
      {
        restaurant: chickenRepublic._id,
        name: 'Grilled Chicken',
        description: 'Delicious grilled chicken meal.',
        image: 'https://images.unsplash.com/photo-1532550907401-a500c9a57435',
        price: 6500,
        category: 'Chicken',
      },
    ];

    await Foods.insertMany(foods);

    console.log('Food items added successfully!');
  } catch (error) {
    console.error('Food seeding error:', error);
  } finally {
    await mongoose.disconnect();
  }
}

seedFoods();
