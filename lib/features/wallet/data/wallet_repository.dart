import '../../../core/network/sunvine_api_client.dart';

class WalletLedgerEntry {
  const WalletLedgerEntry({
    required this.id,
    required this.entryType,
    required this.amountPaise,
    required this.balanceAfterPaise,
    required this.referenceType,
    required this.createdAt,
  });

  final String id;
  final String entryType;
  final int amountPaise;
  final int balanceAfterPaise;
  final String referenceType;
  final String createdAt;

  factory WalletLedgerEntry.fromJson(Map<String, dynamic> json) {
    return WalletLedgerEntry(
      id: json['id']?.toString() ?? '',
      entryType: json['entry_type']?.toString() ?? '',
      amountPaise: (json['amount_paise'] as num?)?.toInt() ?? 0,
      balanceAfterPaise: (json['balance_after_paise'] as num?)?.toInt() ?? 0,
      referenceType: json['reference_type']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class WalletSummary {
  const WalletSummary({
    required this.availablePaise,
    required this.heldPaise,
    required this.transactions,
  });

  final int availablePaise;
  final int heldPaise;
  final List<WalletLedgerEntry> transactions;

  double get availableRupees => availablePaise / 100.0;
  double get heldRupees => heldPaise / 100.0;
}

class TopupOrderResult {
  const TopupOrderResult({
    required this.gatewayOrderId,
    required this.amountPaise,
    required this.provider,
    this.keyId,
  });

  final String gatewayOrderId;
  final int amountPaise;
  final String provider;
  final String? keyId;
}

class WalletRepository {
  WalletRepository({SunvineApiClient? apiClient})
    : _api = apiClient ?? SunvineApiClient();

  final SunvineApiClient _api;

  Future<WalletSummary> getWallet() async {
    final res = await _api.getJson('/v1/wallet');
    final account = res['account'] as Map<String, dynamic>? ?? {};
    final txList = res['transactions'] as List<dynamic>? ?? const [];
    return WalletSummary(
      availablePaise: (account['availablePaise'] as num?)?.toInt() ?? 0,
      heldPaise: (account['heldPaise'] as num?)?.toInt() ?? 0,
      transactions: txList
          .whereType<Map<String, dynamic>>()
          .map(WalletLedgerEntry.fromJson)
          .toList(),
    );
  }

  Future<TopupOrderResult> createTopupOrder(int amountPaise) async {
    final res = await _api.postJson('/v1/wallet/topup/order', {
      'amountPaise': amountPaise,
    });
    return TopupOrderResult(
      gatewayOrderId: res['gatewayOrderId']?.toString() ?? '',
      amountPaise: (res['amountPaise'] as num?)?.toInt() ?? amountPaise,
      provider: res['provider']?.toString() ?? 'unknown',
      keyId: res['keyId']?.toString(),
    );
  }

  Future<void> verifyRazorpayTopup({
    required String gatewayOrderId,
    required String gatewayPaymentId,
    required String razorpaySignature,
  }) async {
    await _api.postJson('/v1/wallet/topup/verify', {
      'gatewayOrderId': gatewayOrderId,
      'gatewayPaymentId': gatewayPaymentId,
      'razorpaySignature': razorpaySignature,
    });
  }

  Future<void> completeMockTopup(String gatewayOrderId) async {
    await _api.postJson('/v1/wallet/topup/mock-complete', {
      'gatewayOrderId': gatewayOrderId,
    });
  }
}
