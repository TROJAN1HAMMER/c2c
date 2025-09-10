import express from "express";
import cors from "cors";

const app = express();
const port = 3000;

// Store latest data from all ESP32s
let espData = {};

// Middleware
app.use(cors());
app.use(express.json());

// Endpoint: ESP32s send data here
app.post("/update", (req, res) => {
  try {
    const { id, heartRate, speed, calories } = req.body;

  if (!id) return res.status(400).send("Missing device ID");

  espData[id] = {
    heartRate,
    speed,
    calories,
    timestamp: new Date()
  };

  console.log(`Data received from ${id}:`, espData[id]);
  res.send("Data received successfully");
  } catch (error) {
    console.log(error);
  }
});

// Endpoint: Flutter fetches all ESP32 data here
app.get("/data", (req, res) => {
  res.json(espData);
});

// Start server and listen on all interfaces
app.listen(port, "0.0.0.0", () => {
  console.log("Server running");
});