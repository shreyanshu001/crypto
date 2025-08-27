import 'package:crypto_assign/core/presentation/views/widgets/currency_dropdown.dart';
import 'package:crypto_assign/core/presentation/views/widgets/rates_list.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/currency_viewmodel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String selectedCurrency = "USD";
  final TextEditingController controller = TextEditingController(text: "1");

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(currencyViewModelProvider.notifier).loadRates(selectedCurrency));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(currencyViewModelProvider);
    if (kDebugMode) {
      print("state: $state");
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Currency Converter")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CurrencyDropdown(
              selected: selectedCurrency,
              onChanged: (value) {
                setState(() => selectedCurrency = value);
                ref
                    .read(currencyViewModelProvider.notifier)
                    .loadRates(selectedCurrency);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Enter Amount",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) {
                ref
                    .read(currencyViewModelProvider.notifier)
                    .loadRates(selectedCurrency);
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: state.when(
                data: (rates) {
                  final amount = double.tryParse(controller.text) ?? 1.0;
                  return RatesList(rates: rates, multiplier: amount);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text(err.toString())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
