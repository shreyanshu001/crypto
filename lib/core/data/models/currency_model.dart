import 'package:crypto_assign/core/domain/entities/currency_entity.dart';

class CurrencyModel extends CurrencyEntity {
  CurrencyModel({required super.currencyCode, required super.rate});

  factory CurrencyModel.fromJson(String code, double rate) {
    return CurrencyModel(currencyCode: code, rate: rate);
  }
}
