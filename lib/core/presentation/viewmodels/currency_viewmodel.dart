import 'package:crypto_assign/core/data/repository/currency_repository.dart';
import 'package:crypto_assign/core/domain/entities/currency_entity.dart';
import 'package:crypto_assign/core/domain/usecases/fetch_exhanges.dart';
import 'package:crypto_assign/core/network/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final currencyViewModelProvider =
    StateNotifierProvider<CurrencyViewModel, AsyncValue<List<CurrencyEntity>>>(
      (ref) => CurrencyViewModel(ref),
    );

class CurrencyViewModel
    extends StateNotifier<AsyncValue<List<CurrencyEntity>>> {
  final Ref _ref;
  late FetchExchangeRates _fetchExchangeRates;

  CurrencyViewModel(this._ref) : super(const AsyncValue.loading()) {
    _fetchExchangeRates = FetchExchangeRates(
      _ref.read(currencyRepositoryProvider),
    );
  }

  Future<void> loadRates(String baseCurrency) async {
    state = const AsyncValue.loading();
    try {
      final rates = await _fetchExchangeRates(baseCurrency);
      state = AsyncValue.data(rates);
    } catch (error, stackTrace) {
      if (kDebugMode) {
        print("error: $error");
      }
      state = AsyncValue.error(error, stackTrace);
    }
  }

  // Optional: Add method to refresh rates
  Future<void> refreshRates(String baseCurrency) async {
    // Keep current state while loading
    final previousState = state;
    try {
      final rates = await _fetchExchangeRates(baseCurrency);
      state = AsyncValue.data(rates);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      // Could optionally restore previous state on error
    }
  }

  // Optional: Add method to clear state
  void clearRates() {
    state = const AsyncValue.loading();
  }
}

// Provider for repository
final currencyRepositoryProvider = Provider<CurrencyRepository>((ref) {
  final apiClient = ref.read(apiClientProvider);
  return CurrencyRepository(apiClient);
});

// Provider for API client
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(http.Client());
});

// Optional: Provider for base currency selection
final baseCurrencyProvider = StateProvider<String>((ref) => 'USD');

// Optional: Auto-loading provider that watches base currency changes
final autoLoadingCurrencyProvider = FutureProvider<List<CurrencyEntity>>((
  ref,
) async {
  final baseCurrency = ref.watch(baseCurrencyProvider);
  final fetchExchangeRates = FetchExchangeRates(
    ref.read(currencyRepositoryProvider),
  );
  return fetchExchangeRates(baseCurrency);
});
