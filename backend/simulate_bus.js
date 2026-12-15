const http = require('http');

// Real coordinates along the corridor: Megenagna -> Haya Hulet -> Stadium -> Mexico
const coordinates = [
  { lat: 9.0197, lng: 38.7989, speed: 22.0 }, // Megenagna Terminal
  { lat: 9.0185, lng: 38.7930, speed: 26.5 },
  { lat: 9.0155, lng: 38.7820, speed: 18.0 }, // Haya Hulet
  { lat: 9.0140, lng: 38.7750, speed: 24.0 },
  { lat: 9.0130, lng: 38.7710, speed: 12.0 }, // Bambis (Traffic slowdown)
  { lat: 9.0105, lng: 38.7578, speed: 28.0 }, // Stadium Station
  { lat: 9.0108, lng: 38.7444, speed: 0.0  }  // Mexico Square Terminal
];

let index = 0;

console.log("[SIMULATOR ONLINE] Anbessa Bus #1042 engine started...");

setInterval(() => {
  const point = coordinates[index];
  const payload = JSON.stringify({
    busId: "ANB-1042",
    lat: point.lat,
    lng: point.lng,
    speed: point.speed,
    heading: 240.0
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
    console.log(`[BUS DISPATCH] Point ${index + 1}/${coordinates.length} (Lat: ${point.lat}, Lng: ${point.lng}) -> Server ACK: ${res.statusCode}`);
  });

  req.on('error', (error) => {
    console.error("[SIMULATOR ERROR] Could not connect to server.js. Is it running on Port 5000?");
  });

  req.write(payload);
  req.end();

  // Move to next coordinate, loop back when reaching Mexico
  index = (index + 1) % coordinates.length;
}, 3000);
