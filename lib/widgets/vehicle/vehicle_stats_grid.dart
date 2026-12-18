import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/vehicle.dart';
import '../../repository/currency_repository.dart';
import '../../repository/exchange_rate_repository.dart';

class VehicleStatsGrid extends StatelessWidget {
  final Vehicle vehicle;

  const VehicleStatsGrid({super.key, required this.vehicle});

  String get formattedMarketValue {
    final selected = CurrencyRepository.currentCurrency;

    final currency = ExchangeRateRepository.getRate(selected) != null
        ? selected
        : 'EUR';

    final amount =
        ExchangeRateRepository.fromEuro(vehicle.marketValue, currency) ??
        vehicle.marketValue;

    final symbol = switch (currency) {
      'USD' => '\$',
      'GBP' => '\u00A3',
      _ => '\u20AC',
    };

    final formatted = amount
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

    return '$symbol$formatted';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        CurrencyRepository.currency,
        ExchangeRateRepository.changes,
      ]),
      builder: (context, child) {
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.4,
          children: [
            _StatCard("Year", vehicle.year.toString()),
            _StatCard("Engine", vehicle.engine),
            _StatCard("Power", "${vehicle.horsepower} HP"),
            _StatCard("Mileage", "${vehicle.mileage} km"),
            _StatCard("Colour", vehicle.colour),
            _StatCard("Originality", "${vehicle.originality}%"),
            _StatCard("Market Value", formattedMarketValue, highlighted: true),
            _StatCard(
              "Service Records",
              vehicle.serviceHistory.length.toString(),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final bool highlighted;

  const _StatCard(this.title, this.value, {this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: highlighted ? Border.all(color: const Color(0xFFD4AF37)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: highlighted ? const Color(0xFFD4AF37) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
