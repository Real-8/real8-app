// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// Tests for the Real8 finance calculator: the amortization payment and the
// affordability band mirror the Angular source formulas.

import 'package:flutter_test/flutter_test.dart';
import 'package:real8_app/domain/finance.dart';

void main() {
  group('FinanceSettings', () {
    test('derives the monthly rate, term in months and minimum fraction', () {
      const settings = FinanceSettings();
      expect(settings.monthlyRate, closeTo(2.7 / 1200, 1e-9));
      expect(settings.termMonths, 300);
      expect(settings.minimumFraction, closeTo(0.10, 1e-9));
    });

    test('round-trips through JSON', () {
      const settings = FinanceSettings(
        upfront: 50000,
        monthly: 2500,
        rate: 4.2,
        term: 30,
        minimum: 20,
      );
      final decoded = FinanceSettings.fromJson(settings.toJson());
      expect(decoded.upfront, 50000);
      expect(decoded.monthly, 2500);
      expect(decoded.rate, 4.2);
      expect(decoded.term, 30);
      expect(decoded.minimum, 20);
    });
  });

  group('FinanceCalculator.monthlyPayment', () {
    test('a 500,000 loan at 2.7% over 25 years is about 2,293', () {
      const settings = FinanceSettings();
      final payment = FinanceCalculator.monthlyPayment(500000, settings);
      expect(payment, closeTo(2293.0, 2.0));
    });

    test('an interest-free loan pays the principal over the term', () {
      const settings = FinanceSettings(rate: 0, term: 10);
      final payment = FinanceCalculator.monthlyPayment(24000, settings);
      expect(payment, closeTo(200, 1e-9));
    });

    test('a zero or negative principal pays nothing', () {
      const settings = FinanceSettings();
      expect(FinanceCalculator.monthlyPayment(0, settings), 0);
      expect(FinanceCalculator.monthlyPayment(-100, settings), 0);
    });
  });

  group('FinanceCalculator.affordable', () {
    const settings = FinanceSettings(upfront: 100000, minimum: 10);

    test('a sale listing above the minimum reports the carrying cost added',
        () {
      final result = FinanceCalculator.affordable(
        price: 500000,
        isSale: true,
        settings: settings,
        annualTax: 6000,
        maintenance: 500,
      );
      expect(result.eligible, isTrue);
      expect(result.requiredUpfront, 50000);
      final base = FinanceCalculator.monthlyPayment(400000, settings);
      expect(result.monthlyPayment, (base + 1000).floor());
    });

    test('a listing that is not a sale is not eligible', () {
      final result = FinanceCalculator.affordable(
        price: 500000,
        isSale: false,
        settings: settings,
      );
      expect(result.eligible, isFalse);
      expect(result.monthlyPayment, 0);
    });

    test('a price at or below the down payment is not eligible', () {
      final result = FinanceCalculator.affordable(
        price: 100000,
        isSale: true,
        settings: settings,
      );
      expect(result.eligible, isFalse);
    });

    test('a down payment below the minimum fraction is not eligible', () {
      final result = FinanceCalculator.affordable(
        price: 2000000,
        isSale: true,
        settings: settings,
      );
      expect(result.eligible, isFalse);
      expect(result.requiredUpfront, 200000);
    });

    test('fits compares the payment to the monthly budget', () {
      final result = FinanceCalculator.affordable(
        price: 300000,
        isSale: true,
        settings: settings,
      );
      expect(result.fits(5000), isTrue);
      expect(result.fits(100), isFalse);
      expect(result.fits(0), isFalse);
    });
  });
}
