const http = require('http');

// Line 4 Corridor Waypoints (Megenagna to Mexico)
const waypoints = [
  { lat: 9.0197, lng: 38.7989, name: "Megenagna" },
  { lat: 9.0180, lng: 38.7915, name: "Signal" },
  { lat: 9.0155, lng: 38.7820, name: "Haya Hulet" },
  { lat: 9.0142, lng: 38.7760, name: "Kazanchis" },
  { lat: 9.0130, lng: 38.7710, name: "Bambis" },
  { lat: 9.0115, lng: 38.7630, name: "Estifanos" },
  { lat: 9.0105, lng: 38.7578, name: "Stadium" },
  { lat: 9.0108, lng: 38.7444, name: "Mexico Square Terminal" }
];

// 3 Staggered Vehicles Running Concurrently
const fleetSimulators = [
  { busId: "ANB-1042", currentIndex: 5, baseSpeed: 24.0 }, // Near Stadium (Leader)
  { busId: "SHG-502",  currentIndex: 2, baseSpeed: 28.0 }, // Near Haya Hulet
  { busId: "ANB-1088", currentIndex: 0, baseSpeed: 21.0 }  // At Megenagna
];

console.log("==========================================================");
console.log(" Addis Transit Multi-Vehicle Fleet Simulator Online      ");
console.log(" Simulating 3 Active Vehicles along Line 4 Corridor...  ");
console.log("==========================================================");

setInterval(() => {
  fleetSimulators.forEach(bus => {
    const point = waypoints[bus.currentIndex];
    
    // Add realistic speed jitter (± 3 km/h)
    const currentSpeed = parseFloat((bus.baseSpeed + (Math.random() * 6 - 3)).toFixed(1));

    const payload = JSON.stringify({
      busId: bus.busId,
      lat: point.lat,
      lng: point.lng,
      speed: currentSpeed,
      heading: 240.0,
      sentAt: Date.now() // Used by server to compute real network latency in ms!
    });

    const req = http.request({
      hostname: 'localhost',
      port: 5000,
      path: '/api/v1/telemetry',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': payload.length
      }
    }, (res) => {
      // Keep terminal concise
    });

    req.on('error', () => {
      console.error("[SIMULATOR ERROR] Cannot connect to server.js on Port 5000");
    });

    req.write(payload);
    req.end();

    // Advance vehicle to next stop along corridor
    bus.currentIndex = (bus.currentIndex + 1) % waypoints.length;
  });

  console.log(`[DISPATCH CYCLE] Transmitted GPS pings for 3 buses (ANB-1042, SHG-502, ANB-1088)`);
}, 3000);
