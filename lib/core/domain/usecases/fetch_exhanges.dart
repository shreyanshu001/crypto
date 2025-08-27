import 'package:crypto_assign/core/data/repository/currency_repository.dart';
import 'package:crypto_assign/core/domain/entities/currency_entity.dart';

class FetchExchangeRates {
  final CurrencyRepository repository;

  FetchExchangeRates(this.repository);

  Future<List<CurrencyEntity>> call(String baseCurrency) {
    return repository.fetchRates(baseCurrency);
  }
}
