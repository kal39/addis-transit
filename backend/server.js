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
// 1. DATABASE & INITIAL SEEDS
// ==============================================================================
const dbFilePath = path.resolve(__dirname, 'database.json');

const initialFleetArray = [
  {
    busId: "ANB-1042",
    company: "Anbessa City Bus",
    driver: "Kassahun Tadesse (ID: DR-402)",
    line: "Line 4 Anbessa Express",
    route: "Megenagna ➔ Mexico",
    category: "On Time",
    speedKmh: 24.5,
    capacity: "62% (48/70)",
    nextStop: "Stadium Station (Gate 3)",
    etaMinutes: 4,
    lat: 9.0125,
    lng: 38.7660
  },
  {
    busId: "SHG-502",
    company: "Sheger Express",
    driver: "Almaz Kebede (ID: DR-118)",
    line: "Line 12 Sheger",
    route: "Bole ➔ Mexico",
    category: "On Time",
    speedKmh: 28.0,
    capacity: "45% (32/70)",
    nextStop: "Haya Hulet",
    etaMinutes: 9,
    lat: 9.0155,
    lng: 38.7820
  },
  {
    busId: "ANB-1088",
    company: "Anbessa City Bus",
    driver: "Yohannes Bekele (ID: DR-883)",
    line: "Line 4B Anbessa",
    route: "Megenagna ➔ Stadium",
    category: "Delayed",
    speedKmh: 8.5,
    capacity: "88% (62/70)",
    nextStop: "Bambis Traffic Crawl",
    etaMinutes: 14,
    lat: 9.0130,
    lng: 38.7710
  },
  {
    busId: "ANB-1015",
    company: "Anbessa City Bus",
    driver: "Mulugeta Haile (ID: DR-209)",
    line: "Line 22 Anbessa",
    route: "Shiromeda ➔ Stadium",
    category: "Standby",
    speedKmh: 0.0,
    capacity: "0% (Empty)",
    nextStop: "Megenagna Depot Bay 4",
    etaMinutes: 0,
    lat: 9.0197,
    lng: 38.7989
  }
];

const defaultData = {
  bus_stops: [
    { id: "STOP_01", name: "1. Megenagna Terminal", lat: 9.0197, lng: 38.7989, order: 1 },
    { id: "STOP_02", name: "2. Haya Hulet", lat: 9.0155, lng: 38.7820, order: 2 },
    { id: "STOP_03", name: "3. Bambis / St. Urael", lat: 9.0130, lng: 38.7710, order: 3 },
    { id: "STOP_04", name: "4. Stadium (Gate 3)", lat: 9.0105, lng: 38.7578, order: 4 },
    { id: "STOP_05", name: "5. Mexico Square (Terminal)", lat: 9.0108, lng: 38.7444, order: 5 }
  ],
  fleet: initialFleetArray,
  transactions: [
    { txId: "TX-94820", passenger: "Abebe Bikila", provider: "Telebirr", account: "0911••••42", amount: "5.00 ETB", busId: "ANB-1042", station: "Megenagna Gate 2", time: "18:48:12" },
    { txId: "TX-94819", passenger: "Tigist Assefa", provider: "CBE Birr", account: "1000••••89", amount: "7.50 ETB", busId: "SHG-502", station: "Haya Hulet", time: "18:47:05" },
    { txId: "TX-94818", passenger: "Dawit Mengistu", provider: "Telebirr", account: "0923••••67", amount: "5.00 ETB", busId: "ANB-1042", station: "Bambis Stop", time: "18:45:30" }
  ],
  active_delays: []
};

function loadDB() {
  if (!fs.existsSync(dbFilePath)) {
    fs.writeFileSync(dbFilePath, JSON.stringify(defaultData, null, 2), 'utf8');
    return defaultData;
  }
  try {
    let parsed = JSON.parse(fs.readFileSync(dbFilePath, 'utf8'));
    // Auto-fix if fleet is an Object instead of Array
    if (!Array.isArray(parsed.fleet)) {
      parsed.fleet = initialFleetArray;
      fs.writeFileSync(dbFilePath, JSON.stringify(parsed, null, 2), 'utf8');
    }
    return parsed;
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
// 2. TELEMETRY & ROUTE DELAY ENGINE
// ==============================================================================
app.post('/api/v1/telemetry', (req, res) => {
  const { busId, lat, lng, speed, heading, sentAt } = req.body;
  if (!busId) return res.status(400).json({ error: "Missing busId" });

  if (sentAt) liveStats.networkLatencyMs = Math.max(8, Date.now() - parseInt(sentAt));

  // Safe search regardless of array format
  let fleetList = Array.isArray(db.fleet) ? db.fleet : Object.values(db.fleet);
  let bus = fleetList.find(b => b.busId === busId);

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

// Route Delay Broadcast
app.post('/api/v1/dispatch/route-delay', (req, res) => {
  const { line, delayMinutes, cause } = req.body;
  const addedMinutes = parseInt(delayMinutes) || 10;

  let fleetList = Array.isArray(db.fleet) ? db.fleet : Object.values(db.fleet);
  fleetList.forEach(b => {
    if (b.line && b.line.includes(line.split(' ')[0])) {
      b.etaMinutes += addedMinutes;
      b.category = "Delayed";
    }
  });

  saveDB(db);

  io.emit('route_delay_broadcast', {
    line: line || "Line 4 Anbessa Express",
    delayMinutes: addedMinutes,
    cause: cause || "Heavy Traffic Congestion"
  });
  io.emit('fleet_full_state', fleetList);

  res.json({ status: "BROADCAST_SENT" });
});

// Clear Delays
app.post('/api/v1/dispatch/clear-delay', (req, res) => {
  let fleetList = Array.isArray(db.fleet) ? db.fleet : Object.values(db.fleet);
  fleetList.forEach(b => {
    if (b.speedKmh > 10.0) b.category = "On Time";
  });
  saveDB(db);

  io.emit('route_delay_cleared', {});
  io.emit('fleet_full_state', fleetList);
  res.json({ status: "DELAYS_CLEARED" });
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
    account: "09" + Math.floor(10 + Math.random() * 89) + "••••" + Math.floor(10 + Math.random() * 89),
    amount: `${fare.toFixed(2)} ETB`,
    busId: busId || "ANB-1042",
    station: commuterLocation || "Megenagna Station",
    time: new Date().toLocaleTimeString()
  };

  if (!Array.isArray(db.transactions)) db.transactions = [];
  db.transactions.unshift(tx);
  if (db.transactions.length > 50) db.transactions.pop();
  saveDB(db);

  io.emit('live_ticket_sale', tx);
  io.emit('stats_update', liveStats);
  res.json({ status: "SUCCESS", tx });
});

app.get('/api/v1/buses/live', (req, res) => {
  const fleetList = Array.isArray(db.fleet) ? db.fleet : Object.values(db.fleet);
  res.json(fleetList);
});

app.get('/api/v1/transactions', (req, res) => res.json(db.transactions || []));

const dashboardPath = path.resolve(__dirname, 'dashboard.html');
app.get('/', (req, res) => res.sendFile(dashboardPath));
app.get('/dashboard', (req, res) => res.sendFile(dashboardPath));

io.on('connection', (socket) => {
  const fleetList = Array.isArray(db.fleet) ? db.fleet : Object.values(db.fleet);
  socket.emit('fleet_full_state', fleetList);
  socket.emit('transactions_state', db.transactions || []);
  socket.emit('stats_update', liveStats);
});

const PORT = 5000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`=======================================================`);
  console.log(` Addis Transit Dispatcher Hub (Bug Fixed & Stable)    `);
  console.log(` Dashboard: http://localhost:5000/dashboard           `);
  console.log(`=======================================================`);
});
