import express from "express";
import cors from "cors";
import admin from "firebase-admin";
import { readFileSync } from "fs";

const app = express();
const port = 3000;

// 🔹 Initialize Firebase Admin
const serviceAccount = JSON.parse(readFileSync("./serviceAccountKey.json", "utf8"));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

// Store latest data from all ESP32s in memory
let espData = {};

app.use(cors());
app.use(express.json());

// Endpoint: ESP32s send data here
app.post("/update", async (req, res) => {
  try {
    const { id, heartRate, speed, calories } = req.body;

    if (!id) return res.status(400).send("Missing device ID");

    const newData = {
      heartRate,
      speed,
      calories,
      timestamp: new Date(),
    };

    // 1️⃣ Save latest in memory
    espData[id] = newData;

    // 2️⃣ Save history in Firestore
    await db.collection("espDevices").doc(id).collection("history").add({
      ...newData,
      timestamp: admin.firestore.FieldValue.serverTimestamp(), // server time
    });

    console.log(`✅ Data received from ${id}:`, newData);

    res.send("Data stored successfully");
  } catch (error) {
    console.error("❌ Error saving data:", error);
    res.status(500).send("Error saving data");
  }
});

// Endpoint: Flutter fetches latest data (fast)
app.get("/data", (req, res) => {
  res.json(espData);
});

// Endpoint: Flutter fetches full history (for analytics)
app.get("/history/:id", async (req, res) => {
  try {
    const { id } = req.params;

    const snapshot = await db
      .collection("espDevices")
      .doc(id)
      .collection("history")
      .orderBy("timestamp", "desc")
      .limit(100) // latest 100 readings
      .get();

    const history = snapshot.docs.map(doc => doc.data());

    res.json(history);
  } catch (error) {
    console.error("❌ Error fetching history:", error);
    res.status(500).send("Error fetching history");
  }
});

// Start server
app.listen(port, "0.0.0.0", () => {
  console.log(`🚀 Server running on http://0.0.0.0:${port}`);
});
