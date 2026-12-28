const express = require('express');
const cors = require('cors');
const http = require('http');
const { Server } = require('socket.io');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const app = express();
app.use(cors());
app.use(express.json());

const server = http.createServer(app);
const io = new Server(server, { cors: { origin: '*' } });

const dbFilePath = path.resolve(__dirname, 'database.json');
const customSheltersPath = path.resolve(__dirname, 'authorized_shelters.json');

const localLandmarks = [
  { name: "AAU 5 Kilo Campus", amharic: "አምስት ኪሎ ቴክኖሎጂ ግቢ", area: "Arada, Addis Ababa", lat: 9.0440, lng: 38.7615 },
  { name: "Arat Kilo (4 Kilo)", amharic: "አራት ኪሎ", area: "Arada, Addis Ababa", lat: 9.0328, lng: 38.7630 },
  { name: "AAU 6 Kilo (Main Campus)", amharic: "ስድስት ኪሎ ዩኒቨርሲቲ", area: "Yeka, Addis Ababa", lat: 9.0485, lng: 38.7625 },
  { name: "Shola Gebeya (Market Hub)", amharic: "ሾላ ገበያ", area: "Yeka, Addis Ababa", lat: 9.0225, lng: 38.8020 },
  { name: "Megenagna Terminal", amharic: "መገናኛ ተርሚናል", area: "Bole, Addis Ababa", lat: 9.0197, lng: 38.7989 },
  { name: "Zefmesh Grand Mall", amharic: "ዘፍመሽ ግራንድ ሞል", area: "Megenagna", lat: 9.0202, lng: 38.7995 },
  { name: "Signal Area (22 Entrance)", amharic: "ሲግናል አካባቢ", area: "Yeka, Addis Ababa", lat: 9.0185, lng: 38.7915 },
  { name: "Lem Hotel Area", amharic: "ሌም ሆቴል", area: "22 Area", lat: 9.0172, lng: 38.7920 },
  { name: "Haya Hulet (22 Mazoria)", amharic: "22 ማዞሪያ (ጎላጉል)", area: "Yeka, Addis Ababa", lat: 9.0155, lng: 38.7820 },
  { name: "Golagul Tower", amharic: "ጎላጉል ታወር", area: "22 Mazoria", lat: 9.0155, lng: 38.7830 },
  { name: "St. Urael Church", amharic: "ቅዱስ ኡራኤል", area: "Kirkos, Addis Ababa", lat: 9.0162, lng: 38.7775 },
  { name: "Bambis Supermarket", amharic: "ባምቢስ ሱፐርማርኬት", area: "Kirkos, Addis Ababa", lat: 9.0130, lng: 38.7710 },
  { name: "Kazanchis Commercial Hub", amharic: "ካዛንቺስ ንግድ ማዕከል", area: "Kirkos, Addis Ababa", lat: 9.0142, lng: 38.7700 },
  { name: "UNECA (Africa Hall)", amharic: "የተመድ አፍሪካ ኢኮኖሚክ ኮሚሽን", area: "Kazanchis", lat: 9.0145, lng: 38.7670 },
  { name: "Addis Ababa Stadium", amharic: "ስታዲየም ጌት 3", area: "Kirkos, Addis Ababa", lat: 9.0105, lng: 38.7578 },
  { name: "Meskel Square Plaza", amharic: "መስቀል አደባባይ", area: "Central Hub", lat: 9.0100, lng: 38.7600 },
  { name: "Mexico Square Terminal", amharic: "ሜክሲኮ ተርሚናል", area: "Kirkos, Addis Ababa", lat: 9.0108, lng: 38.7444 }
];

const defaultAuthorizedShelters = [
  { id: "SH_01", name: "Megenagna Terminal (Gate 2)", nameAm: "መገናኛ ተርሚናል (በር 2)", lat: 9.0197, lng: 38.7989, stopType: "terminal", isAuthorized: true, hasShelter: true, servesLine4: true, servesLine4B: true, orderLine4: 1, orderLine4B: 1 },
  { id: "SH_02", name: "22 / Signal Shelter", nameAm: "ሲግናል / 22 ፌርማታ ጥላ", lat: 9.01621, lng: 38.78966, stopType: "shelter", isAuthorized: true, hasShelter: true, servesLine4: true, servesLine4B: false, orderLine4: 2, orderLine4B: null },
  { id: "SH_03", name: "Hayahulet Bypass Stop", nameAm: "22 ባይፓስ ፌርማታ", lat: 9.0180, lng: 38.7860, stopType: "bay", isAuthorized: true, hasShelter: false, servesLine4: false, servesLine4B: true, orderLine4: null, orderLine4B: 2 },
  { id: "SH_04", name: "Haya Hulet Station (22)", nameAm: "22 ማዞሪያ ፌርማታ", lat: 9.01483, lng: 38.78326, stopType: "shelter", isAuthorized: true, hasShelter: true, servesLine4: true, servesLine4B: false, orderLine4: 3, orderLine4B: null },
  { id: "SH_05", name: "St. Urael Church Stop", nameAm: "ቅዱስ ኡራኤል ፌርማታ", lat: 9.0160, lng: 38.7780, stopType: "shelter", isAuthorized: true, hasShelter: true, servesLine4: false, servesLine4B: true, orderLine4: null, orderLine4B: 3 },
  { id: "SH_06", name: "Bambis Supermarket Platform", nameAm: "ባምቢስ የተፈቀደ ፌርማታ", lat: 9.0130, lng: 38.7710, stopType: "shelter", isAuthorized: true, hasShelter: true, servesLine4: true, servesLine4B: false, orderLine4: 4, orderLine4B: null },
  { id: "SH_07", name: "Kazanchis Commercial Hub", nameAm: "ካዛንቺስ ንግድ ማዕከል ፌርማታ", lat: 9.0142, lng: 38.7700, stopType: "shelter", isAuthorized: true, hasShelter: true, servesLine4: false, servesLine4B: true, orderLine4: null, orderLine4B: 4 },
  { id: "SH_09", name: "Stadium Station (Gate 3)", nameAm: "ስታዲየም ፌርማታ (በር 3)", lat: 9.01149, lng: 38.76006, stopType: "shelter", isAuthorized: true, hasShelter: true, servesLine4: true, servesLine4B: true, orderLine4: 5, orderLine4B: 5 },
  { id: "SH_10", name: "Mexico Square Terminal", nameAm: "ሜክሲኮ አደባባይ ተርሚናል", lat: 9.0108, lng: 38.7444, stopType: "terminal", isAuthorized: true, hasShelter: true, servesLine4: true, servesLine4B: true, orderLine4: 6, orderLine4B: 6 }
];

function loadAuthorizedShelters() {
  try {
    if (fs.existsSync(customSheltersPath)) {
      const parsed = JSON.parse(fs.readFileSync(customSheltersPath, 'utf8'));
      if (Array.isArray(parsed) && parsed.length > 0) return parsed;
    }
  } catch (_) {}
  return defaultAuthorizedShelters;
}

function haversineMeters(lat1, lng1, lat2, lng2) {
  const R = 6371000;
  const toRad = (d) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function getSheltersForBus(busId) {
  const all = loadAuthorizedShelters().filter((s) => s.isAuthorized !== false);
  if (busId === 'ANB-1042') {
    return all.filter((s) => s.servesLine4).sort((a, b) => (a.orderLine4 || 99) - (b.orderLine4 || 99));
  }
  return all.filter((s) => s.servesLine4B).sort((a, b) => (a.orderLine4B || 99) - (b.orderLine4B || 99));
}

function computeRouteProgression(busId, lat, lng, speedKmh) {
  const stops = getSheltersForBus(busId);
  if (stops.length < 2) return {};

  const cosLat = Math.cos((lat * Math.PI) / 180);
  let bestSegIdx = 0;
  let bestT = 0;
  let bestPerpSq = Infinity;

  for (let i = 0; i < stops.length - 1; i++) {
    const A = stops[i];
    const B = stops[i + 1];
    const ax = A.lng * cosLat, ay = A.lat;
    const bx = B.lng * cosLat, by = B.lat;
    const px = lng * cosLat, py = lat;

    const dx = bx - ax, dy = by - ay;
    const lenSq = dx * dx + dy * dy || 1e-12;
    const t = Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / lenSq));
    const projX = ax + t * dx;
    const projY = ay + t * dy;
    const perpSq = (px - projX) ** 2 + (py - projY) ** 2;

    if (perpSq < bestPerpSq) {
      bestPerpSq = perpSq;
      bestSegIdx = i;
      bestT = t;
    }
  }

  const passed = stops.slice(0, bestSegIdx + 1);
  const approaching = stops[bestSegIdx + 1] || stops[stops.length - 1];
  const upcoming = stops.slice(bestSegIdx + 2);

  const segDistM = haversineMeters(stops[bestSegIdx].lat, stops[bestSegIdx].lng, approaching.lat, approaching.lng);
  const distanceToNextM = Math.max(0, Math.round((1 - bestT) * segDistM));

  let remainingRouteM = distanceToNextM;
  for (let k = bestSegIdx + 1; k < stops.length - 1; k++) {
    remainingRouteM += haversineMeters(stops[k].lat, stops[k].lng, stops[k + 1].lat, stops[k + 1].lng);
  }

  const effectiveSpeedKmh = Math.max(Number(speedKmh) || 15, 8);
  const computedEtaMin = Math.max(1, Math.round(((remainingRouteM / 1000) / effectiveSpeedKmh) * 60));

  let shelterNotice = { shouldMention: false, reason: null, text: null, textAm: null };
  if (distanceToNextM <= 250) {
    shelterNotice = {
      shouldMention: true,
      reason: 'APPROACHING_AUTHORIZED_SHELTER',
      shelterId: approaching.id,
      shelterName: approaching.name,
      hasShelter: Boolean(approaching.hasShelter),
      distanceM: distanceToNextM,
      text: `Approaching authorized ${approaching.hasShelter ? 'covered shelter' : 'boarding bay'}: ${approaching.name} (${distanceToNextM}m)`,
      textAm: `ወደ ተፈቀደው ፌርማታ እየቀረበ ነው፡ ${approaching.nameAm || approaching.name} (${distanceToNextM} ሜትር)`
    };
  }

  return {
    nextStop: approaching.name,
    passedStopNames: passed.map((s) => s.name),
    approachingStop: approaching,
    upcomingStopNames: upcoming.map((s) => s.name),
    distanceToNextM,
    remainingRouteM: Math.round(remainingRouteM),
    computedEtaMin,
    shelterNotice
  };
}

function enrichBusState(bus) {
  const prog = computeRouteProgression(bus.busId, bus.lat, bus.lng, bus.speedKmh);
  bus.nextStop = prog.nextStop || bus.nextStop;
  bus.passedStopNames = prog.passedStopNames || [];
  bus.approachingStop = prog.approachingStop || null;
  bus.upcomingStopNames = prog.upcomingStopNames || [];
  bus.distanceToNextM = prog.distanceToNextM ?? null;
  bus.shelterNotice = prog.shelterNotice || { shouldMention: false };

  if (!String(bus.status).startsWith('Delayed') && prog.computedEtaMin) {
    bus.etaMinutes = prog.computedEtaMin;
  }
  return bus;
}

const defaultData = {
  fleet: [
    { busId: "ANB-1042", line: "Line 4 Anbessa Express", routeType: "Arterial Express (via 22 & Bambis)", driver: "Kassahun Tadesse (ID: DR-402)", speedKmh: 24.5, capacity: "62% (44/70)", fareETB: 5.00, nextStop: "Stadium Station (Gate 3)", etaMinutes: 4, status: "On Time", lat: 9.0125, lng: 38.7660 },
    { busId: "ANB-1088", line: "Line 4B Anbessa Local", routeType: "Bypass Corridor (via Urael & Kazanchis)", driver: "Yohannes Bekele (ID: DR-883)", speedKmh: 19.0, capacity: "45% (32/70)", fareETB: 5.00, nextStop: "Kazanchis Commercial Hub", etaMinutes: 9, status: "On Time", lat: 9.0150, lng: 38.7750 }
  ],
  passengers: [],
  transactions: [
    { txId: "ANB-TX-94820", passenger: "Abebe Bikila", provider: "Telebirr", account: "0911••••42", passengerCount: 1, amount: "5.00 ETB", busId: "ANB-1042", line: "Line 4 Anbessa Express", station: "Megenagna Terminal (Gate 2)", status: "VALIDATED", time: "18:48:12" }
  ]
};

function loadDB() {
  if (!fs.existsSync(dbFilePath)) {
    defaultData.fleet.forEach(enrichBusState);
    fs.writeFileSync(dbFilePath, JSON.stringify(defaultData, null, 2), 'utf8');
    return defaultData;
  }
  try {
    let parsed = JSON.parse(fs.readFileSync(dbFilePath, 'utf8'));
    if (!Array.isArray(parsed.fleet) || parsed.fleet.length !== 2) {
      parsed.fleet = defaultData.fleet;
    }
    if (!Array.isArray(parsed.passengers)) parsed.passengers = [];
    if (!Array.isArray(parsed.transactions)) parsed.transactions = defaultData.transactions;
    parsed.fleet.forEach(enrichBusState);
    fs.writeFileSync(dbFilePath, JSON.stringify(parsed, null, 2), 'utf8');
    return parsed;
  } catch (e) {
    defaultData.fleet.forEach(enrichBusState);
    return defaultData;
  }
}

function saveDB(data) {
  try {
    fs.writeFileSync(dbFilePath, JSON.stringify(data, null, 2), 'utf8');
  } catch (err) {}
}

function normalizePhone(phone) {
  return String(phone || '').replace(/[\s\-()]/g, '');
}

function maskPhone(phone) {
  const clean = normalizePhone(phone);
  return clean.length >= 6 ? `${clean.slice(0, 4)}••••${clean.slice(-2)}` : '0911••••42';
}

function hashPin(phone, pin) {
  return crypto.createHash('sha256').update(`${normalizePhone(phone)}::${String(pin)}`).digest('hex');
}

let db = loadDB();
let liveStats = { activeCommuters: 1, totalFaresCollectedETB: 125.00, networkLatencyMs: 24.5 };
const pendingOtps = new Map();

app.post('/api/v1/auth/request-otp', (req, res) => {
  const phone = normalizePhone(req.body.phone);
  const simSlot = req.body.simSlot || 'SIM 1';
  if (phone.length < 9) {
    return res.status(400).json({ error: 'Enter a valid Ethiopian mobile number' });
  }
  const otp = String(Math.floor(1000 + Math.random() * 9000));
  pendingOtps.set(phone, { otp, expiresAt: Date.now() + 5 * 60 * 1000 });
  console.log(`[OTP] ${phone} (${simSlot}) -> Verification Code: ${otp}`);
  res.json({ status: 'OTP_SENT', phone, simSlot, demoOtp: otp });
});

app.post('/api/v1/auth/register', (req, res) => {
  const name = String(req.body.name || '').trim();
  const phone = normalizePhone(req.body.phone);
  const simSlot = String(req.body.simSlot || 'SIM 1');
  const otp = String(req.body.otp || '').trim();
  const pin = String(req.body.pin || '').trim();

  if (name.length < 2 || phone.length < 9) {
    return res.status(400).json({ error: 'Full name and valid phone number are required' });
  }
  if (!/^\d{4}$/.test(pin)) {
    return res.status(400).json({ error: 'Payment PIN must be exactly 4 digits' });
  }

  const record = pendingOtps.get(phone);
  if (!record || record.expiresAt < Date.now() || record.otp !== otp) {
    return res.status(401).json({ error: 'Invalid or expired OTP verification code' });
  }
  pendingOtps.delete(phone);

  const pinHash = hashPin(phone, pin);
  let passenger = db.passengers.find((p) => p.phone === phone);
  if (passenger) {
    passenger.name = name;
    passenger.simSlot = simSlot;
    passenger.pinHash = pinHash;
  } else {
    passenger = {
      id: `USR-${Date.now().toString().slice(-5)}`,
      name,
      phone,
      maskedPhone: maskPhone(phone),
      simSlot,
      pinHash,
      verifiedAt: new Date().toISOString()
    };
    db.passengers.push(passenger);
  }
  saveDB(db);
  res.json({
    status: 'VERIFIED',
    passenger: { id: passenger.id, name: passenger.name, phone: passenger.phone, maskedPhone: passenger.maskedPhone, simSlot: passenger.simSlot }
  });
});

app.get('/api/v1/shelters', (req, res) => {
  res.json(loadAuthorizedShelters());
});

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

app.get('/api/v1/buses/live', (req, res) => {
  db.fleet.forEach(enrichBusState);
  res.json(db.fleet);
});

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
    enrichBusState(bus);
    saveDB(db);
    io.emit('telemetry_update', bus);
  }
  res.status(200).json({ status: "ACK", busId });
});

app.post('/api/v1/dispatch/route-delay', (req, res) => {
  const { line, delayMinutes, cause } = req.body;
  const addedMinutes = parseInt(delayMinutes) || 10;

  db.fleet.forEach(b => {
    if (b.line.includes(line.split(' ')[1])) {
      b.etaMinutes += addedMinutes;
      b.status = `Delayed (+${addedMinutes}m)`;
    }
  });
  saveDB(db);

  io.emit('route_delay_broadcast', { line, delayMinutes: addedMinutes, cause: cause || "Traffic congestion on arterial road" });
  io.emit('fleet_full_state', db.fleet);
  res.json({ status: "BROADCAST_SENT" });
});

app.post('/api/v1/dispatch/clear-delay', (req, res) => {
  db.fleet.forEach((b) => {
    b.status = "On Time";
    enrichBusState(b);
  });
  saveDB(db);
  io.emit('route_delay_cleared', {});
  io.emit('fleet_full_state', db.fleet);
  res.json({ status: "DELAYS_CLEARED" });
});

app.post('/api/v1/fare/pay', (req, res) => {
  const {
    amount,
    busId,
    line,
    commuterLocation,
    boardingStop,
    destination,
    passengerName,
    passengerPhone,
    passengerCount,
    simSlot,
    pin,
    txId
  } = req.body;

  const cleanPhone = normalizePhone(passengerPhone);
  const cleanPin = String(pin || '').trim();
  if (!/^\d{4}$/.test(cleanPin)) {
    return res.status(401).json({ error: '4-digit Payment PIN is required' });
  }

  const registered = db.passengers.find((p) => p.phone === cleanPhone);
  if (registered && registered.pinHash !== hashPin(cleanPhone, cleanPin)) {
    return res.status(401).json({ error: 'Incorrect 4-digit Payment PIN' });
  }

  const riders = Math.max(1, Math.min(5, parseInt(passengerCount, 10) || 1));
  const fare = Number.isFinite(parseFloat(amount)) ? parseFloat(amount) : riders * 5.00;
  liveStats.totalFaresCollectedETB += fare;

  const cleanName = (registered?.name || passengerName || '').toString().trim() || 'Verified Commuter';
  const maskedPhone = registered?.maskedPhone || maskPhone(cleanPhone);

  const finalTxId = (txId && String(txId).trim())
    ? String(txId).trim()
    : `ANB-TX-${Date.now().toString().slice(-6)}`;

  const resolvedBusId = busId || 'ANB-1042';
  const resolvedLine = line || (resolvedBusId === 'ANB-1088' ? 'Line 4B Anbessa Local' : 'Line 4 Anbessa Express');
  const resolvedStop = boardingStop || commuterLocation || 'Megenagna Gate 2';
  const nowTime = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });

  const tx = {
    txId: finalTxId,
    passenger: cleanName,
    provider: 'Telebirr',
    account: `${maskedPhone} (${simSlot || registered?.simSlot || 'SIM 1'})`,
    passengerCount: riders,
    amount: `${fare.toFixed(2)} ETB`,
    busId: resolvedBusId,
    line: resolvedLine,
    station: resolvedStop,
    destination: destination || 'Mexico Square Terminal',
    status: 'VALIDATED',
    time: nowTime
  };

  db.transactions.unshift(tx);
  saveDB(db);
  io.emit('live_ticket_sale', tx);
  io.emit('stats_update', liveStats);
  res.json({ status: 'SUCCESS', tx });
});

app.get('/api/v1/transactions', (req, res) => res.json(db.transactions || []));

const dashboardPath = path.resolve(__dirname, 'dashboard.html');
app.get('/', (req, res) => res.sendFile(dashboardPath));
app.get('/dashboard', (req, res) => res.sendFile(dashboardPath));

io.on('connection', (socket) => {
  db.fleet.forEach(enrichBusState);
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
  console.log(` Anbessa Corridor Operations Hub Online on Port ${PORT} `);
  console.log(` Dashboard: http://localhost:5000/dashboard           `);
  console.log(` Shelters API: http://localhost:5000/api/v1/shelters  `);
  console.log(`=======================================================`);
});