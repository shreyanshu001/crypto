import 'package:flutter/material.dart';

class CurrencyDropdown extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const CurrencyDropdown({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final currencies = ["USD", "EUR", "GBP", "INR", "JPY"];

    return DropdownButtonFormField<String>(
      value: selected,
      onChanged: (value) => onChanged(value!),
      items: currencies.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      decoration: const InputDecoration(border: OutlineInputBorder()),
    );
  }
}
