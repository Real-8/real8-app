// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The Real8 finance calculator: the mortgage payment and the monthly
// affordability of a listing from its price, tax, maintenance and utility
// costs.
//
// The Angular source carried the same math in `MLSService`
// (`calcMortagePayment` and `calcAffordable`, with the `_mortgage` settings
// derived from the finance settings row: the rate divided by 1200 and the
// term multiplied by 12). The formula is a pure function so a test asserts
// the payment and the affordability band without a database.
//
// The vertical-specific arithmetic lives in the app; the shared Sentin8 SDK
// stays vertical-neutral.

/// The finance settings a person saves through real8-valuation.
class FinanceSettings {
  /// Down payment amount in dollars.
  final double upfront;

  /// Monthly payment amount in dollars (the amount the person can afford).
  final double monthly;

  /// Annual interest rate as a percentage (e.g. `2.7`).
  final double rate;

  /// The amortization term in years.
  final int term;

  /// The minimum down payment percentage (e.g. `10`).
  final double minimum;

  const FinanceSettings({
    this.upfront = 0,
    this.monthly = 0,
    this.rate = 2.7,
    this.term = 25,
    this.minimum = 10,
  });

  /// The terms the form offers.
  static const List<int> termOptions = <int>[5, 10, 15, 20, 25, 30];

  /// The minimum down payment percentages the form offers.
  static const List<double> minimumOptions = <double>[
    5,
    10,
    15,
    20,
    25,
    30,
  ];

  /// The monthly interest rate (annual percentage divided by 1200).
  double get monthlyRate => rate / 1200;

  /// The amortization term in months.
  int get termMonths => term * 12;

  /// The minimum down payment as a fraction of the price.
  double get minimumFraction => minimum / 100;

  /// A copy with the requested values.
  FinanceSettings copyWith({
    double? upfront,
    double? monthly,
    double? rate,
    int? term,
    double? minimum,
  }) =>
      FinanceSettings(
        upfront: upfront ?? this.upfront,
        monthly: monthly ?? this.monthly,
        rate: rate ?? this.rate,
        term: term ?? this.term,
        minimum: minimum ?? this.minimum,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'upfront': upfront,
        'monthly': monthly,
        'rate': rate,
        'term': term,
        'minimum': minimum,
      };

  static FinanceSettings fromJson(Object? value) {
    if (value is! Map) return const FinanceSettings();
    final map = value.map((k, v) => MapEntry(k.toString(), v));
    return FinanceSettings(
      upfront: (map['upfront'] as num?)?.toDouble() ?? 0,
      monthly: (map['monthly'] as num?)?.toDouble() ?? 0,
      rate: (map['rate'] as num?)?.toDouble() ?? 2.7,
      term: (map['term'] as num?)?.toInt() ?? 25,
      minimum: (map['minimum'] as num?)?.toDouble() ?? 10,
    );
  }
}

/// The affordability result for one listing.
class Affordability {
  /// The estimated monthly payment, or `0` when the listing is not eligible.
  final int monthlyPayment;

  /// Whether the listing passes the eligibility rules.
  final bool eligible;

  /// The down payment the minimum requires, in dollars.
  final double requiredUpfront;

  const Affordability({
    required this.monthlyPayment,
    required this.eligible,
    required this.requiredUpfront,
  });

  /// Whether the monthly payment fits the person's monthly budget.
  bool fits(double monthlyBudget) =>
      eligible && monthlyBudget > 0 && monthlyPayment <= monthlyBudget;
}

/// The finance calculator.
class FinanceCalculator {
  FinanceCalculator._();

  /// The monthly payment on a loan of [principal] at the settings' rate and
  /// term.
  static double monthlyPayment(double principal, FinanceSettings settings) {
    if (principal <= 0) return 0;
    final rate = settings.monthlyRate;
    final term = settings.termMonths;
    if (term <= 0) return 0;
    if (rate <= 0) return principal / term;
    var factor = 1.0;
    for (var i = 0; i < term; i++) {
      factor *= 1 + rate;
    }
    return principal * (rate * factor) / (factor - 1);
  }

  /// The affordability of a listing.
  ///
  /// Mirrors the Angular `calcAffordable`: a listing that is not a sale, is
  /// priced at or below the down payment, or whose minimum down payment
  /// exceeds the down payment is not eligible and reports a zero payment.
  static Affordability affordable({
    required double price,
    required bool isSale,
    required FinanceSettings settings,
    double annualTax = 0,
    double maintenance = 0,
    double monthlyHeat = 0,
    double monthlyHydro = 0,
    double monthlyWater = 0,
  }) {
    final requiredUpfront = price * settings.minimumFraction;
    final eligible = isSale &&
        price > settings.upfront &&
        requiredUpfront <= settings.upfront;
    if (!eligible) {
      return Affordability(
        monthlyPayment: 0,
        eligible: false,
        requiredUpfront: requiredUpfront,
      );
    }
    final carrying = annualTax / 12 +
        maintenance +
        monthlyHeat +
        monthlyHydro +
        monthlyWater;
    final payment =
        monthlyPayment(price - settings.upfront, settings) + carrying;
    return Affordability(
      monthlyPayment: payment.floor(),
      eligible: true,
      requiredUpfront: requiredUpfront,
    );
  }
}
