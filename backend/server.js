const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
const fs = require('fs');
const path = require('path');
const https = require('https');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' } });

const dbFilePath = path.resolve(__dirname, 'database.json');

// Real Addis Ababa landmarks including AAU 4 Kilo, 5 Kilo & 6 Kilo
const localLandmarks = [
  // AAU & University Campuses
  { name: "AAU 5 Kilo Campus (Technology)", subcity: "5 Kilo, Arada Subcity", lat: 9.0440, lng: 38.7615 },
  { name: "Arat Kilo (4 Kilo Monument)", subcity: "4 Kilo, Arada Subcity", lat: 9.0328, lng: 38.7630 },
  { name: "AAU 6 Kilo (Main Campus)", subcity: "6 Kilo, Yeka Subcity", lat: 9.0485, lng: 38.7625 },
  { name: "Menelik II Palace / 4 Kilo", subcity: "Arat Kilo", lat: 9.0280, lng: 38.7640 },

  // Megenagna - Mexico Corridor
  { name: "Megenagna Terminal", subcity: "Bole Subcity", lat: 9.0197, lng: 38.7989 },
  { name: "Zefmesh Grand Mall", subcity: "Megenagna", lat: 9.0202, lng: 38.7995 },
  { name: "Century Mall", subcity: "Gurd Shola", lat: 9.0180, lng: 38.8010 },
  { name: "Lem Hotel Area", subcity: "22 Bypass", lat: 9.0172, lng: 38.7920 },
  { name: "Haya Hulet (22 Mazoria)", subcity: "Yeka Subcity", lat: 9.0155, lng: 38.7820 },
  { name: "Golagul Tower", subcity: "22 Mazoria", lat: 9.0155, lng: 38.7830 },
  { name: "Axum Hotel", subcity: "22 Area", lat: 9.0150, lng: 38.7810 },
  { name: "Capital Hotel & Spa", subcity: "Yeka", lat: 9.0140, lng: 38.7790 },
  { name: "St. Urael Church", subcity: "Kirkos Subcity", lat: 9.0162, lng: 38.7775 },
  { name: "Bambis Supermarket", subcity: "Kirkos Subcity", lat: 9.0130, lng: 38.7710 },
  { name: "Kazanchis Commercial Hub", subcity: "Kirkos Subcity", lat: 9.0142, lng: 38.7700 },
  { name: "UNECA (Africa Hall)", subcity: "Kazanchis", lat: 9.0145, lng: 38.7670 },
  { name: "Radisson Blu Hotel", subcity: "Kazanchis", lat: 9.0152, lng: 38.7695 },
  { name: "Addis Ababa Stadium", subcity: "Kirkos", lat: 9.0105, lng: 38.7578 },
  { name: "Meskel Square Plaza", subcity: "Central Hub", lat: 9.0100, lng: 38.7600 },
  { name: "Legehar Train Station", subcity: "Kirkos", lat: 9.0110, lng: 38.7525 },
  { name: "AAU School of Commerce", subcity: "Sengatera", lat: 9.0108, lng: 38.7460 },
  { name: "Mexico Square Terminal", subcity: "Kirkos Subcity", lat: 9.0108, lng: 38.7444 },
  { name: "Piassa Churchill Avenue", subcity: "Arada Subcity", lat: 9.0300, lng: 38.7500 },
  { name: "Black Lion Hospital", subcity: "Lideta Subcity", lat: 9.0200, lng: 38.7450 }
];

const defaultData = {
  fleet: [
    { busId: "ANB-1042", line: "Line 4 Anbessa Express", routeType: "Arterial Express (via 22 & Bambis)", driver: "Kassahun Tadesse (ID: DR-402)", speedKmh: 24.5, capacity: "62% (44/70)", fareETB: 5.00, nextStop: "Stadium Station (Gate 3)", etaMinutes: 4, status: "On Time", lat: 9.0125, lng: 38.7660 },
    { busId: "ANB-1088", line: "Line 4B Anbessa Local", routeType: "Bypass Corridor (via Urael & Kazanchis)", driver: "Yohannes Bekele (ID: DR-883)", speedKmh: 19.0, capacity: "45% (32/70)", fareETB: 5.00, nextStop: "Kazanchis Commercial Hub", etaMinutes: 9, status: "On Time", lat: 9.0150, lng: 38.7750 }
  ],
  transactions: [
    { txId: "TX-94820", passenger: "Abebe Bikila", provider: "Telebirr", account: "0911••••42", amount: "5.00 ETB", busId: "ANB-1042", station: "Megenagna Gate 2", time: "18:48:12" }
  ]
};

function loadDB() {
  if (!fs.existsSync(dbFilePath)) {
    fs.writeFileSync(dbFilePath, JSON.stringify(defaultData, null, 2), 'utf8');
    return defaultData;
  }
  try {
    return JSON.parse(fs.readFileSync(dbFilePath, 'utf8'));
  } catch (e) {
    return defaultData;
  }
}

function saveDB(data) {
  try {
    fs.writeFileSync(dbFilePath, JSON.stringify(data, null, 2), 'utf8');
  } catch (err) {}
}

let db = loadDB();
let liveStats = { activeCommuters: 1, totalFaresCollectedETB: 125.00, networkLatencyMs: 24.5 };

// ==============================================================================
// HIGH-PRECISION REVERSE GEOCODER
// ==============================================================================
app.get('/api/v1/places/reverse', (req, res) => {
  const lat = parseFloat(req.query.lat);
  const lng = parseFloat(req.query.lng);

  if (isNaN(lat) || isNaN(lng)) {
    return res.json({ name: "AAU 5 Kilo / 4 Kilo Area", subcity: "Arada Subcity, Addis Ababa", lat: 9.0440, lng: 38.7615 });
  }

  // Precise mathematical nearest neighbor search
  let closest = localLandmarks[0];
  let minDistanceSq = 999999;

  for (let l of localLandmarks) {
    let dLat = lat - l.lat;
    let dLng = lng - l.lng;
    let distSq = (dLat * dLat) + (dLng * dLng);
    if (distSq < minDistanceSq) {
      minDistanceSq = distSq;
      closest = l;
    }
  }

  res.json({
    name: closest.name,
    subcity: closest.subcity,
    full: `${closest.name}, ${closest.subcity}`,
    lat: lat,
    lng: lng
  });
});

app.get('/api/v1/places/search', (req, res) => {
  const query = (req.query.q || "").toLowerCase().trim();
  if (query.length === 0) return res.json(localLandmarks.slice(0, 8));

  const matches = localLandmarks.filter(l =>
    l.name.toLowerCase().includes(query) || l.subcity.toLowerCase().includes(query)
  );
  res.json(matches);
});

// Telemetry from Bus Hardware or Simulator
app.post('/api/v1/telemetry', (req, res) => {
  const { busId, lat, lng, speed, heading, sentAt } = req.body;
  if (!busId) return res.status(400).json({ error: "Missing busId" });

  if (sentAt) liveStats.networkLatencyMs = Math.max(8, Date.now() - parseInt(sentAt));

  const bus = db.fleet.find(b => b.busId === busId);
  if (bus) {
    bus.lat = parseFloat(lat);
    bus.lng = parseFloat(lng);
    bus.speedKmh = parseFloat(speed);
    bus.heading = parseFloat(heading) || 0.0;
    saveDB(db);

    io.emit('telemetry_update', bus);
  }
  res.status(200).json({ status: "ACK", busId });
});

// Fare Payment
app.post('/api/v1/fare/pay', (req, res) => {
  const { amount, busId, commuterLocation } = req.body;
  const fare = parseFloat(amount) || 5.00;
  liveStats.totalFaresCollectedETB += fare;

  const tx = {
    txId: "TX-" + Date.now().toString().slice(-5),
    passenger: "Commuter " + Math.floor(100 + Math.random() * 900),
    provider: "Telebirr",
    account: "0911••••42",
    amount: `${fare.toFixed(2)} ETB`,
    busId: busId || "ANB-1042",
    station: commuterLocation || "Megenagna Gate 2",
    time: new Date().toLocaleTimeString()
  };

  db.transactions.unshift(tx);
  saveDB(db);

  io.emit('live_ticket_sale', tx);
  io.emit('stats_update', liveStats);
  res.json({ status: "SUCCESS", tx });
});

app.get('/api/v1/buses/live', (req, res) => res.json(db.fleet));
app.get('/api/v1/transactions', (req, res) => res.json(db.transactions || []));

const dashboardPath = path.resolve(__dirname, 'dashboard.html');
app.get('/', (req, res) => res.sendFile(dashboardPath));
app.get('/dashboard', (req, res) => res.sendFile(dashboardPath));

io.on('connection', (socket) => {
  socket.emit('fleet_full_state', db.fleet);
  socket.emit('transactions_state', db.transactions || []);
  socket.emit('stats_update', liveStats);

  socket.on('disconnect', () => {
    liveStats.activeCommuters = Math.max(1, liveStats.activeCommuters - 1);
    io.emit('stats_update', liveStats);
  });
});

const PORT = 5000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`=======================================================`);
  console.log(` Addis Transit Hub with 4 Kilo & 5 Kilo Geocoding      `);
  console.log(` Port: ${PORT} | Dashboard: http://localhost:5000/dashboard `);
  console.log(`=======================================================`);
});
