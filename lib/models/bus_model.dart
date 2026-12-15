import 'package:flutter/material.dart';

class BusModel {
  final String id;
  final String company;
  final String routeNumber;
  final String routeDescription;
  final String destination;
  final int etaMinutes;
  final double distanceKm;
  final double speedKmh;
  final String status;
  final Color brandColor;
  final List<String> stops;

  BusModel({
    required this.id,
    required this.company,
    required this.routeNumber,
    required this.routeDescription,
    required this.destination,
    required this.etaMinutes,
    required this.distanceKm,
    required this.speedKmh,
    required this.status,
    required this.brandColor,
    required this.stops,
  });

  static List<BusModel> getSampleBuses() {
    List<BusModel> buses = [
      BusModel(
        id: "ANB-1042",
        company: "Anbessa City Bus",
        routeNumber: "Route 4",
        routeDescription: "Megenagna ➔ Haya Hulet ➔ Mexico",
        destination: "Mexico Square",
        etaMinutes: 4,
        distanceKm: 0.9,
        speedKmh: 24.0,
        status: "On Time",
        brandColor: const Color(0xFFD4A017),
        stops: ["Megenagna Terminal", "Haya Hulet", "Bambis", "Stadium", "Mexico Square"],
      ),
      BusModel(
        id: "SHG-502",
        company: "Sheger Express",
        routeNumber: "Route 8",
        routeDescription: "Megenagna ➔ Express ➔ Mexico",
        destination: "Mexico Square",
        etaMinutes: 9,
        distanceKm: 2.1,
        speedKmh: 28.5,
        status: "Moderate Traffic",
        brandColor: const Color(0xFF1E874B),
        stops: ["Megenagna Terminal", "Bole Medhanialem", "Meskel Square", "Mexico Square"],
      ),
      BusModel(
        id: "ANB-1088",
        company: "Anbessa City Bus",
        routeNumber: "Route 4B",
        routeDescription: "Megenagna ➔ Urael ➔ Mexico",
        destination: "Mexico Square",
        etaMinutes: 14,
        distanceKm: 3.5,
        speedKmh: 21.0,
        status: "On Time",
        brandColor: const Color(0xFFD4A017),
        stops: ["Megenagna Terminal", "Urael Church", "Stadium", "Mexico Square"],
      ),
    ];

    buses.sort((a, b) => a.etaMinutes.compareTo(b.etaMinutes));
    return buses;
  }
}