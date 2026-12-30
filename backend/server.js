require('dotenv').config();
const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
const path = require('path');
const https = require('https');
const db = require('./db');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' } });

// Static assets & dashboard
app.use(express.static(__dirname));

let liveStats = {
  activeCommuters: 1,
  totalFaresCollectedETB: 125.00,
  networkLatencyMs: 24.5
};

// ==============================================================================
// 1. GEOCODER & PLACES API
// ==============================================================================
const localLandmarks = [
  { name: "AAU 5 Kilo Campus", amharic: "አምስት ኪሎ ቴክኖሎጂ ግቢ", area: "Arada, Addis Ababa", lat: 9.0440, lng: 38.7615 },
  { name: "Arat Kilo (4 Kilo)", amharic: "አራት ኪሎ", area: "Arada, Addis Ababa", lat: 9.0328, lng: 38.7630 },
  { name: "AAU 6 Kilo (Main Campus)", amharic: "ስድስት ኪሎ ዩኒቨርሲቲ", area: "Yeka, Addis Ababa", lat: 9.0485, lng: 38.7625 },
  { name: "Megenagna Terminal", amharic: "መገናኛ ተርሚናል", area: "Bole, Addis Ababa", lat: 9.0197, lng: 38.7989 },
  { name: "Haya Hulet (22 Mazoria)", amharic: "22 ማዞሪያ", area: "Yeka, Addis Ababa", lat: 9.0155, lng: 38.7820 },
  { name: "St. Urael Church", amharic: "ቅዱስ ኡራኤል", area: "Kirkos, Addis Ababa", lat: 9.0162, lng: 38.7775 },
  { name: "Bambis Supermarket", amharic: "ባምቢስ አካባቢ", area: "Kirkos, Addis Ababa", lat: 9.0130, lng: 38.7710 },
  { name: "Kazanchis Hub", amharic: "ካዛንቺስ", area: "Kirkos, Addis Ababa", lat: 9.0142, lng: 38.7700 },
  { name: "Addis Ababa Stadium", amharic: "ስታዲየም ጌት 3", area: "Kirkos, Addis Ababa", lat: 9.0105, lng: 38.7578 },
  { name: "Mexico Square Terminal", amharic: "ሜክሲኮ ተርሚናል", area: "Kirkos, Addis Ababa", lat: 9.0108, lng: 38.7444 }
];

app.get('/api/v1/places/reverse', (req, res) => {
  const lat = parseFloat(req.query.lat);
  const lng = parseFloat(req.query.lng);

  if (isNaN(lat) || isNaN(lng)) {
    return res.json({ simpleName: "AAU 5 Kilo Campus", area: "Arada, Addis Ababa" });
  }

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
    simpleName: closest.name,
    simpleNameAm: closest.amharic,
    area: closest.area,
    lat: lat,
    lng: lng
  });
});

app.get('/api/v1/places/search', (req, res) => {
  const query = (req.query.q || "").toLowerCase().trim();
  if (query.length === 0) return res.json(localLandmarks.slice(0, 8));

  const matches = localLandmarks.filter(l =>
    l.name.toLowerCase().includes(query) || l.area.toLowerCase().includes(query)
  );
  res.json(matches);
});

// ==============================================================================
// 2. LIVE FLEET & TELEMETRY (POSTGRESQL + POSTGIS)
// ==============================================================================
app.get('/api/v1/buses/live', async (req, res) => {
  try {
    const { rows } = await db.query(`
      SELECT 
        bus_id AS "busId",
        company,
        driver,
        line,
        route_type AS "routeType",
        speed_kmh AS "speedKmh",
        capacity,
        fare_etb AS "fareETB",
        next_stop AS "nextStop",
        eta_minutes AS "etaMinutes",
        status,
        lat,
        lng
      FROM fleet
      ORDER BY bus_id ASC;
    `);
    res.json(rows);
  } catch (err) {
    console.error('[DB FETCH ERROR]:', err);
    res.status(500).json({ error: 'Database read failed' });
  }
});

// Telemetry from Simulator or ESP32
app.post('/api/v1/telemetry', async (req, res) => {
  const { busId, lat, lng, speed, heading, sentAt } = req.body;
  if (!busId) return res.status(400).json({ error: "Missing busId" });

  const pLat = parseFloat(lat);
  const pLng = parseFloat(lng);
  const pSpeed = parseFloat(speed) || 0.0;
  const pHeading = parseFloat(heading) || 0.0;
  const latencyMs = sentAt ? Math.max(8, Date.now() - parseInt(sentAt)) : 20;

  liveStats.networkLatencyMs = latencyMs;

  try {
    // 1. Update fleet current position in PostgreSQL
    const updateResult = await db.query(`
      UPDATE fleet
      SET lat = $1, lng = $2, speed_kmh = $3, last_updated = CURRENT_TIMESTAMP
      WHERE bus_id = $4
      RETURNING 
        bus_id AS "busId", company, driver, line, route_type AS "routeType",
        speed_kmh AS "speedKmh", capacity, fare_etb AS "fareETB",
        next_stop AS "nextStop", eta_minutes AS "etaMinutes", status, lat, lng;
    `, [pLat, pLng, pSpeed, busId]);

    // 2. Insert into permanent historical telemetry log
    await db.query(`
      INSERT INTO telemetry_logs (bus_id, lat, lng, speed, heading, latency_ms)
      VALUES ($1, $2, $3, $4, $5, $6);
    `, [busId, pLat, pLng, pSpeed, pHeading, latencyMs]);

    if (updateResult.rows.length > 0) {
      const updatedBus = updateResult.rows[0];
      io.emit('telemetry_update', updatedBus);
    }

    res.status(200).json({ status: "ACK", busId });
  } catch (err) {
    console.error('[TELEMETRY DB ERROR]:', err);
    res.status(500).json({ error: "Database write error" });
  }
});

// ==============================================================================
// 3. FARE TRANSACTIONS (TELEBIRR / CBE)
// ==============================================================================
app.get('/api/v1/transactions', async (req, res) => {
  try {
    const { rows } = await db.query(`
      SELECT 
        tx_id AS "txId",
        passenger,
        provider,
        account,
        amount,
        bus_id AS "busId",
        station,
        TO_CHAR(created_at, 'HH24:MI:SS') AS "time"
      FROM transactions
      ORDER BY created_at DESC
      LIMIT 50;
    `);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: "Failed to fetch transactions" });
  }
});

app.post('/api/v1/fare/pay', async (req, res) => {
  const { amount, busId, commuterLocation } = req.body;
  const fare = parseFloat(amount) || 5.00;
  liveStats.totalFaresCollectedETB += fare;

  const txId = "TX-" + Date.now().toString().slice(-5);
  const passenger = "Commuter " + Math.floor(100 + Math.random() * 900);
  const account = "0911••••42";
  const formattedAmount = `${fare.toFixed(2)} ETB`;
  const station = commuterLocation || "Megenagna Terminal";
  const timeStr = new Date().toLocaleTimeString();

  try {
    await db.query(`
      INSERT INTO transactions (tx_id, passenger, provider, account, amount, bus_id, station)
      VALUES ($1, $2, 'Telebirr', $3, $4, $5, $6);
    `, [txId, passenger, account, formattedAmount, busId || "ANB-1042", station]);

    const tx = { txId, passenger, provider: "Telebirr", account, amount: formattedAmount, busId: busId || "ANB-1042", station, time: timeStr };

    io.emit('live_ticket_sale', tx);
    io.emit('stats_update', liveStats);

    res.json({ status: "SUCCESS", tx });
  } catch (err) {
    console.error('[FARE DB ERROR]:', err);
    res.status(500).json({ error: "Payment recording failed" });
  }
});

// ==============================================================================
// 4. DISPATCH DELAY BROADCASTS
// ==============================================================================
app.post('/api/v1/dispatch/route-delay', async (req, res) => {
  const { line, delayMinutes, cause } = req.body;
  const addedMinutes = parseInt(delayMinutes) || 10;
  const dlyId = "DLY-" + Date.now().toString().slice(-4);

  try {
    await db.query(`
      INSERT INTO active_delays (id, line, delay_minutes, cause, location)
      VALUES ($1, $2, $3, $4, 'Line 4 Corridor');
    `, [dlyId, line, addedMinutes, cause || 'Traffic congestion']);

    await db.query(`
      UPDATE fleet
      SET eta_minutes = eta_minutes + $1, status = $2
      WHERE line LIKE '%' || $3 || '%';
    `, [addedMinutes, `Delayed (+${addedMinutes}m)`, (line || '').split(' ')[1] || 'Line']);

    const { rows: fullFleet } = await db.query(`
      SELECT 
        bus_id AS "busId", company, driver, line, route_type AS "routeType",
        speed_kmh AS "speedKmh", capacity, fare_etb AS "fareETB",
        next_stop AS "nextStop", eta_minutes AS "etaMinutes", status, lat, lng
      FROM fleet ORDER BY bus_id ASC;
    `);

    io.emit('route_delay_broadcast', { line, delayMinutes: addedMinutes, cause: cause || "Traffic congestion on arterial road" });
    io.emit('fleet_full_state', fullFleet);

    res.json({ status: "BROADCAST_SENT" });
  } catch (err) {
    res.status(500).json({ error: "Delay broadcast failed" });
  }
});

app.post('/api/v1/dispatch/clear-delay', async (req, res) => {
  try {
    await db.query(`DELETE FROM active_delays;`);
    await db.query(`
      UPDATE fleet
      SET eta_minutes = CASE WHEN bus_id = 'ANB-1042' THEN 4 ELSE 9 END,
          status = 'On Time';
    `);

    const { rows: fullFleet } = await db.query(`
      SELECT 
        bus_id AS "busId", company, driver, line, route_type AS "routeType",
        speed_kmh AS "speedKmh", capacity, fare_etb AS "fareETB",
        next_stop AS "nextStop", eta_minutes AS "etaMinutes", status, lat, lng
      FROM fleet ORDER BY bus_id ASC;
    `);

    io.emit('route_delay_cleared', {});
    io.emit('fleet_full_state', fullFleet);
    res.json({ status: "DELAYS_CLEARED" });
  } catch (err) {
    res.status(500).json({ error: "Failed to clear delays" });
  }
});

// Dashboard Routes
const dashboardPath = path.resolve(__dirname, 'dashboard.html');
app.get('/', (req, res) => res.sendFile(dashboardPath));
app.get('/dashboard', (req, res) => res.sendFile(dashboardPath));

io.on('connection', async (socket) => {
  try {
    const { rows: fleet } = await db.query(`
      SELECT 
        bus_id AS "busId", company, driver, line, route_type AS "routeType",
        speed_kmh AS "speedKmh", capacity, fare_etb AS "fareETB",
        next_stop AS "nextStop", eta_minutes AS "etaMinutes", status, lat, lng
      FROM fleet ORDER BY bus_id ASC;
    `);
    const { rows: txs } = await db.query(`
      SELECT 
        tx_id AS "txId", passenger, provider, account, amount, bus_id AS "busId", station,
        TO_CHAR(created_at, 'HH24:MI:SS') AS "time"
      FROM transactions ORDER BY created_at DESC LIMIT 50;
    `);
    socket.emit('fleet_full_state', fleet);
    socket.emit('transactions_state', txs);
    socket.emit('stats_update', liveStats);
  } catch (_) {}

  socket.on('disconnect', () => {
    liveStats.activeCommuters = Math.max(1, liveStats.activeCommuters - 1);
    io.emit('stats_update', liveStats);
  });
});

const PORT = process.env.PORT || 5000;
server.listen(PORT, '0.0.0.0', () => {
  console.log(`=======================================================`);
  console.log(` Addis Transit Backend: POSTGRESQL + POSTGIS ACTIVE    `);
  console.log(` Database: addis_transit_db (Connected via pg pool)    `);
  console.log(` Dashboard: http://localhost:5000/dashboard           `);
  console.log(`=======================================================`);
});
