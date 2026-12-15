const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' } });

// ==============================================================================
// 1. FIXED MUNICIPAL TRANSIT INFRASTRUCTURE (Line 4: Megenagna to Mexico)
// ==============================================================================
const STOPS = [
  { id: "STOP_01", name: "1. Megenagna Terminal", lat: 9.0197, lng: 38.7989, order: 1 },
  { id: "STOP_02", name: "2. Haya Hulet", lat: 9.0155, lng: 38.7820, order: 2 },
  { id: "STOP_03", name: "3. Bambis / St. Urael", lat: 9.0130, lng: 38.7710, order: 3 },
  { id: "STOP_04", name: "4. Stadium (Gate 3)", lat: 9.0105, lng: 38.7578, order: 4 },
  { id: "STOP_05", name: "5. Mexico Square (Terminal)", lat: 9.0108, lng: 38.7444, order: 5 }
];

// Active Fleet Registry (Persists in memory / syncs with DB)
let activeBuses = {
  "ANB-1042": {
    busId: "ANB-1042",
    line: "Line 4 Anbessa Express",
    route: "Megenagna ➔ Mexico Square",
    currentLocation: { lat: 9.0190, lng: 38.7950 },
    speedKmh: 24.0,
    heading: 245.0, // Heading in degrees
    nextStop: "2. Haya Hulet",
    targetStop: "5. Mexico Square (Terminal)",
    distanceKm: 4.8,
    etaMinutes: 12,
    status: "On Time",
    lastPing: new Date().toISOString()
  }
};

// ==============================================================================
// 2. KINEMATIC & GEODETIC UTILITIES
// ==============================================================================

// Great-circle distance between two GPS points using Haversine Formula
function calculateDistanceKm(lat1, lon1, lat2, lon2) {
  const R = 6371; // Earth radius in km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = 
    Math.sin(dLat/2) * Math.sin(dLat/2) +
    Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * 
    Math.sin(dLon/2) * Math.sin(dLon/2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
  return parseFloat((R * c).toFixed(2));
}

// Compute Estimated Time of Arrival (ETA) in minutes
function computeETA(distanceKm, speedKmh) {
  // If stopped or in heavy traffic, assume standard city crawl (12 km/h)
  const effectiveSpeed = speedKmh < 5.0 ? 12.0 : speedKmh;
  const timeHours = distanceKm / effectiveSpeed;
  return Math.max(1, Math.round(timeHours * 60));
}

// Find closest upcoming stop along the transit corridor
function determineNextStop(busLat, busLng) {
  let closestStop = STOPS[0];
  let minDistance = 9999;

  for (const stop of STOPS) {
    const dist = calculateDistanceKm(busLat, busLng, stop.lat, stop.lng);
    if (dist < minDistance) {
      minDistance = dist;
      closestStop = stop;
    }
  }
  return closestStop;
}

// ==============================================================================
// 3. REST API ENDPOINTS
// ==============================================================================

// Endpoint called by physical ESP32 on the bus every 2-3 seconds
app.post('/api/v1/telemetry', (req, res) => {
  const { busId, lat, lng, speed, heading } = req.body;

  if (!busId || lat === undefined || lng === undefined) {
    return res.status(400).json({ error: "Invalid telemetry payload" });
  }

  const busLat = parseFloat(lat);
  const busLng = parseFloat(lng);
  const busSpeed = parseFloat(speed) || 0.0;

  // Calculate remaining distance to Mexico Square
  const distanceToTerminal = calculateDistanceKm(busLat, busLng, STOPS[4].lat, STOPS[4].lng);
  const nextStop = determineNextStop(busLat, busLng);
  const etaMinutes = computeETA(distanceToTerminal, busSpeed);

  // Status heuristics
  let status = "On Time";
  if (busSpeed < 5.0) status = "Heavy Congestion / Stopped";
  else if (busSpeed < 18.0) status = "Moderate Traffic";

  const updatedBus = {
    busId: busId,
    line: "Line 4 Anbessa Express",
    route: "Megenagna ➔ Mexico Square",
    currentLocation: { lat: busLat, lng: busLng },
    speedKmh: busSpeed,
    heading: parseFloat(heading) || 0.0,
    nextStop: nextStop.name,
    targetStop: STOPS[4].name,
    distanceKm: distanceToTerminal,
    etaMinutes: etaMinutes,
    status: status,
    lastPing: new Date().toISOString()
  };

  activeBuses[busId] = updatedBus;

  // Real-Time Broadcast to all Flutter apps via WebSocket
  io.emit('telemetry_update', updatedBus);

  res.status(200).json({
    status: "ACK",
    assignedStop: nextStop.name,
    computedETA: etaMinutes
  });
});

// Initial API fetch for mobile app on startup
app.get('/api/v1/buses/live', (req, res) => {
  res.json(Object.values(activeBuses));
});

// Fixed corridor stop definitions
app.get('/api/v1/corridor/stops', (req, res) => {
  res.json(STOPS);
});

// ==============================================================================
// 4. WEBSOCKET REAL-TIME CONNECTION
// ==============================================================================
io.on('connection', (socket) => {
  console.log(`[CONNECTED] Mobile Client listening: ${socket.id}`);
  // Immediately send the latest fleet telemetry
  socket.emit('initial_state', Object.values(activeBuses));

  socket.on('disconnect', () => {
    console.log(`[DISCONNECTED] Client: ${socket.id}`);
  });
});

const PORT = process.env.PORT || 5000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`=======================================================`);
  console.log(` Addis Transit Real-Time Ingestion Hub Online `);
  console.log(` Port: ${PORT} | Mode: High-Concurrency WebSocket/REST `);
  console.log(`=======================================================`);
});
