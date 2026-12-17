const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
const fs = require('fs');
const path = require('path');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' } });

// ==============================================================================
// 1. PERSISTENT JSON DATABASE FILE (Zero downloads needed)
// ==============================================================================
const dbFilePath = path.resolve(__dirname, 'database.json');

// Default database structure with Addis Ababa transit seeds
const defaultData = {
  bus_stops: [
    { id: "STOP_01", name: "1. Megenagna Terminal", lat: 9.0197, lng: 38.7989, order: 1 },
    { id: "STOP_02", name: "2. Haya Hulet", lat: 9.0155, lng: 38.7820, order: 2 },
    { id: "STOP_03", name: "3. Bambis / St. Urael", lat: 9.0130, lng: 38.7710, order: 3 },
    { id: "STOP_04", name: "4. Stadium (Gate 3)", lat: 9.0105, lng: 38.7578, order: 4 },
    { id: "STOP_05", name: "5. Mexico Square (Terminal)", lat: 9.0108, lng: 38.7444, order: 5 }
  ],
  fleet: {
    "ANB-1042": {
      busId: "ANB-1042",
      company: "Anbessa City Bus",
      line: "Line 4 Anbessa Express",
      route: "Megenagna ➔ Mexico Square"
    }
  },
  telemetry_logs: []
};

// Load or create the database file
function loadDB() {
  if (!fs.existsSync(dbFilePath)) {
    fs.writeFileSync(dbFilePath, JSON.stringify(defaultData, null, 2), 'utf8');
    console.log("[DATABASE INITIALIZED] Created permanent database file: database.json");
    return defaultData;
  }
  try {
    const raw = fs.readFileSync(dbFilePath, 'utf8');
    return JSON.parse(raw);
  } catch (e) {
    return defaultData;
  }
}

function saveDB(data) {
  try {
    fs.writeFileSync(dbFilePath, JSON.stringify(data, null, 2), 'utf8');
  } catch (err) {
    console.error("[DATABASE WRITE ERROR]:", err.message);
  }
}

let db = loadDB();

// ==============================================================================
// 2. KINEMATIC & DISTANCE FORMULAS
// ==============================================================================
function calculateDistanceKm(lat1, lon1, lat2, lon2) {
  const R = 6371;
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = 
    Math.sin(dLat/2) * Math.sin(dLat/2) +
    Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * 
    Math.sin(dLon/2) * Math.sin(dLon/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  return parseFloat((R * c).toFixed(2));
}

function computeETA(distanceKm, speedKmh) {
  const effectiveSpeed = speedKmh < 5.0 ? 12.0 : speedKmh;
  return Math.max(1, Math.round((distanceKm / effectiveSpeed) * 60));
}

// ==============================================================================
// 3. API ENDPOINTS: STORE & FETCH
// ==============================================================================

// STORE (WRITE): Receives telemetry and permanently writes to database.json
app.post('/api/v1/telemetry', (req, res) => {
  const { busId, lat, lng, speed, heading } = req.body;

  if (!busId || lat === undefined || lng === undefined) {
    return res.status(400).json({ error: "Invalid telemetry payload" });
  }

  const busLat = parseFloat(lat);
  const busLng = parseFloat(lng);
  const busSpeed = parseFloat(speed) || 0.0;
  const busHeading = parseFloat(heading) || 0.0;

  const distanceKm = calculateDistanceKm(busLat, busLng, 9.0108, 38.7444);
  const etaMinutes = computeETA(distanceKm, busSpeed);

  let status = "On Time";
  if (busSpeed < 5.0) status = "Heavy Congestion / Stopped";
  else if (busSpeed < 18.0) status = "Moderate Traffic";

  const newLog = {
    id: db.telemetry_logs.length + 1,
    busId,
    lat: busLat,
    lng: busLng,
    speed: busSpeed,
    heading: busHeading,
    distanceKm,
    etaMinutes,
    status,
    recordedAt: new Date().toISOString()
  };

  // Permanently save to database
  db.telemetry_logs.push(newLog);
  saveDB(db);

  const payload = {
    busId,
    currentLocation: { lat: busLat, lng: busLng },
    speedKmh: busSpeed,
    heading: busHeading,
    distanceKm,
    etaMinutes,
    status,
    nextStop: "Stadium Station (Gate 3)",
    recordedAt: newLog.recordedAt,
    logId: newLog.id
  };

  io.emit('telemetry_update', payload);

  console.log(`[STORED TO DISK] Ping #${newLog.id} for ${busId} -> ETA: ${etaMinutes} mins | Saved to database.json`);

  res.status(200).json({ status: "STORED", recordId: newLog.id, eta: etaMinutes });
});

// FETCH (READ): Query all bus stops stored in the database
app.get('/api/v1/corridor/stops', (req, res) => {
  res.json(db.bus_stops);
});

// FETCH (READ): Query latest coordinates for active buses
app.get('/api/v1/buses/live', (req, res) => {
  const logs = db.telemetry_logs;
  if (logs.length === 0) {
    return res.json([]);
  }

  const latest = logs[logs.length - 1];
  res.json([{
    busId: latest.busId,
    company: "Anbessa City Bus",
    line: "Line 4 Anbessa Express",
    route: "Megenagna ➔ Mexico Square",
    currentLocation: { lat: latest.lat, lng: latest.lng },
    speedKmh: latest.speed,
    heading: latest.heading,
    distanceKm: latest.distanceKm,
    etaMinutes: latest.etaMinutes,
    status: latest.status,
    nextStop: "Stadium Station",
    lastPing: latest.recordedAt
  }]);
});

// FETCH (READ): Query historical trip logs for analytics
app.get('/api/v1/history/:busId', (req, res) => {
  const busId = req.params.busId;
  const filtered = db.telemetry_logs.filter(l => l.busId === busId).slice(-50);
  res.json({ busId, totalLogs: filtered.length, history: filtered });
});

io.on('connection', (socket) => {
  console.log(`[CLIENT CONNECTED] ID: ${socket.id}`);
});

const PORT = process.env.PORT || 5000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`=======================================================`);
  console.log(` Addis Transit Persistent Database & Ingestion Hub   `);
  console.log(` Port: ${PORT} | Database: database.json (Active)       `);
  console.log(`=======================================================`);
});
