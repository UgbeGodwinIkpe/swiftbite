
const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");
const restaurantRoutes = require('./routes/restaurantRoutes');
const foodRoutes = require('./routes/foodRoutes');
const orderRoutes = require('./routes/orderRoutes');
const authRoutes = require('./routes/authRoutes');

require("dotenv").config();

const app = express();

app.use(cors());
app.use(express.json());
app.use('/api/auth', authRoutes);
app.use('/api/restaurants', restaurantRoutes);
app.use('/api/foods', foodRoutes);
app.use('/api/orders', orderRoutes);


mongoose.connect(process.env.MONGO_URI)
.then(() => console.log("MongoDB connected"))
.catch(err => console.error(err));

const Restaurant = mongoose.model("Restaurant", {
  name: String,
  description: String,
  image: String,
  rating: Number,
  deliveryTime: String,
  category: String,
  isOpen: { type: Boolean, default: true }
});

const Food = mongoose.model("Food", {
  restaurantId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: "Restaurant"
  },
  name: String,
  description: String,
  price: Number,
  image: String,
  category: String
});

const Order = mongoose.model("Order", {
  items: Array,
  customerName: String,
  deliveryAddress: String,
  total: Number,
  status: {
    type: String,
    default: "confirmed"
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Health check
app.get("/", (req, res) => {
  res.json({ message: "SwiftBite API is running" });
});

// Get restaurants
app.get("/api/restaurants", async (req, res) => {
  try {
    const restaurants = await Restaurant.find();
    res.json(restaurants);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Get food menu
app.get("/api/foods/:restaurantId", async (req, res) => {
  try {
    const foods = await Food.find({
      restaurantId: req.params.restaurantId
    });
    res.json(foods);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
});

// Place an order (demo checkout)
app.post("/api/orders", async (req, res) => {
  try {
    const order = await Order.create(req.body);
    res.status(201).json({
      message: "Order placed successfully",
      order
    });
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
});

// Get order status
app.get("/api/orders/:id", async (req, res) => {
  try {
    const order = await Order.findById(req.params.id);

    if (!order) {
      return res.status(404).json({
        message: "Order not found"
      });
    }

    res.json(order);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
});

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`SwiftBite API running on port ${PORT}`);
});
