import 'package:crypto_assign/core/domain/entities/currency_entity.dart';
import 'package:flutter/material.dart';

class RatesList extends StatelessWidget {
  final List<CurrencyEntity> rates;
  final double multiplier;

  const RatesList({super.key, required this.rates, required this.multiplier});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: rates.length,
      itemBuilder: (context, index) {
        final rate = rates[index];
        final converted = (rate.rate * multiplier).toStringAsFixed(2);
        return ListTile(
          title: Text(rate.currencyCode),
          trailing: Text(converted),
        );
      },
    );
  }
}
