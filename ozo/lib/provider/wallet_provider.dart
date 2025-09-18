import 'package:e_warranty/models/wallet_allocation_model.dart';
import 'package:e_warranty/services/wallet/wallet_service.dart';
import 'package:flutter/material.dart';
import '../models/wallet_history_model.dart';

class KeyHistoryProvider with ChangeNotifier {
  final WalletHistoryService _service = WalletHistoryService();

  List<HistoryItem> _historyList = [];
  bool _isLoading = false;
  bool _hasLoadedOnce = false;
  String _currentFilter = 'ALL';

  List<HistoryItem> get historyList => _historyList;
  bool get isLoading => _isLoading;
  bool get hasLoadedOnce => _hasLoadedOnce;
  String get currentFilter => _currentFilter;

  Future<void> getKeyHistory({bool showLoader = true}) async {
    await getKeyHistoryWithFilter('ALL', showLoader: showLoader);
  }

  Future<void> getKeyHistoryWithFilter(String filter, {bool showLoader = true}) async {

    if (showLoader) {
      _isLoading = true;
      notifyListeners();
    }

    _currentFilter = filter;
    
    try {
      final response = await _service.fetchWalletHistory(transactionType: filter);
      _historyList = response.data.history;
      _hasLoadedOnce = true;
    } catch (e) {
      _historyList = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshInBackground() async {
    try {
      final response = await _service.fetchWalletHistory(transactionType: _currentFilter);
      _historyList = response.data.history;
      notifyListeners();
    } catch (e) {
    }
  }
}

class KeyTransferProvider with ChangeNotifier {
  WalletRecord? _keyRecord;
  bool _isLoading = false;
  String? _error;
  WalletAllocationSummary? _previewSummary;

  WalletRecord? get keyRecord => _keyRecord;
  bool get isLoading => _isLoading;
  String? get error => _error;
  WalletAllocationSummary? get previewSummary => _previewSummary;

  Future<bool> transferKeys(String toUserId, int keyCount) async {
    return await _performWalletAction(toUserId, keyCount, preview: false);
  }

  Future<bool> previewTransfer(String toUserId, int keyCount) async {
    return await _performWalletAction(toUserId, keyCount, preview: true);
  }

  Future<bool> _performWalletAction(String toUserId, int keyCount, {required bool preview}) async {
  
  _isLoading = true;
  _error = null;
  if (!preview) _previewSummary = null;
  notifyListeners();

  try {
    final response = await WalletAllocationService.allocateWallet(
      toUserId: toUserId,
      walletAmount: keyCount,
      preview: preview,
    );

    if (response == null) {
      _error = 'No response from server';
      return false;
    }

    if (response.success) {
      if (preview && response.summary != null) {
        _previewSummary = response.summary;
      } else if (!preview) {
        if (response.walletRecord != null) {
          _keyRecord = response.walletRecord;
        } else {
        }
      } else if (preview && response.summary == null) {
        _error = 'Preview response missing summary data';
        return false;
      }
      notifyListeners();
      return true;
    } else {
      _error = response.message.isNotEmpty ? response.message : 'Operation failed';
      return false;
    }
  } catch (e) {
    _error = 'Exception: ${e.toString()}';
    return false;
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}
}

