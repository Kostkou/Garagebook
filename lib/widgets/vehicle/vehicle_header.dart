import 'package:flutter/material.dart';
import '../../models/vehicle.dart';

class VehicleHeader extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleHeader({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 330,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2C3138), Color(0xFF181B20)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Icon(
                vehicle.favourite
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                color: Colors.amber,
                size: 30,
              ),
            ),

            const Spacer(),

            Text(
              vehicle.fullName,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              "${vehicle.year} • ${vehicle.engine}",
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),

            const SizedBox(height: 28),

            Row(
              children: [
                Expanded(
                  child: _Stat(
                    title: "Mileage",
                    value: "${vehicle.mileage} km",
                  ),
                ),
                Expanded(
                  child: _Stat(
                    title: "Market Value",
                    value: "£${vehicle.marketValue.toStringAsFixed(0)}",
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () {},
              icon: const Icon(Icons.photo_library),
              label: const Text("Open Gallery"),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String title;
  final String value;

  const _Stat({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ],
    );
  }
}
