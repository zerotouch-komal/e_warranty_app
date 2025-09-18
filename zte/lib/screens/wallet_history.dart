import 'package:e_warranty/provider/wallet_provider.dart';
import 'package:e_warranty/utils/pixelutil.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wallet_history_model.dart';
import 'package:intl/intl.dart';

class WalletHistory extends StatefulWidget {
  const WalletHistory({super.key});
  @override
  State<WalletHistory> createState() => _WalletHistoryState();
}

class _WalletHistoryState extends State<WalletHistory> {
  String _selectedFilter = 'ALL';
  bool _isFilterLoading = false;

  String _getDisplayName(String value) {
    switch (value) {
      case 'ALLOCATION':
        return 'Credit';
      case 'WARRANTY_USAGE':
        return 'Debit';
      case 'ALL':
        return 'All';
      default:
        return value.replaceAll('_', ' ');
    }
  }

  String _getTransactionDisplayType(String walletTransactionType) {
    switch (walletTransactionType.toLowerCase()) {
      case 'allocation':
        return 'Credit';
      case 'warranty_usage':
        return 'Debit';
      default:
        return walletTransactionType.replaceAll('_', ' ');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<KeyHistoryProvider>(context, listen: false);
      if (!provider.hasLoadedOnce) {
        provider.getKeyHistory();
      } else {
        provider.refreshInBackground();
      }
    });
  }

  void _onFilterChanged(String filter) async {
    setState(() {
      _selectedFilter = filter;
      _isFilterLoading = true;
    });
    try {
      final provider = Provider.of<KeyHistoryProvider>(context, listen: false);
      await provider.getKeyHistoryWithFilter(filter);
    } finally {
      if (mounted) {
        setState(() {
          _isFilterLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "Wallet History",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Color(0xFFdccf7b),
        elevation: 0,
        shadowColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
            decoration: BoxDecoration(
              color: Colors.black,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Filter",
                  style: TextStyle(
                    fontSize: ScreenUtil.unitHeight * 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFdccf7b),
                  ),
                ),
                SizedBox(height: ScreenUtil.unitHeight * 15),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenUtil.unitHeight * 16,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFF202020),
                    border: Border.all(
                      color: Color(0xFFdccf7b),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButton<String>(
                          value: _selectedFilter,
                          isExpanded: true,
                          underline: SizedBox(),
                          icon: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFFdccf7b),
                          ),
                          dropdownColor: Color(0xFF202020),
                          items: ['ALL', 'ALLOCATION', 'WARRANTY_USAGE'].map((
                            String value,
                          ) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(
                                _getDisplayName(value),
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  color: value == _selectedFilter
                                      ? Color(0xFFdccf7b)
                                      : Colors.white,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: _isFilterLoading
                              ? null
                              : (String? newValue) {
                                  if (newValue != null) {
                                    _onFilterChanged(newValue);
                                  }
                                },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<KeyHistoryProvider>(
              builder: (context, provider, child) {
                if ((provider.isLoading && !provider.hasLoadedOnce) ||
                    _isFilterLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFFdccf7b),
                          ),
                          strokeWidth: 3,
                        ),
                        SizedBox(height: ScreenUtil.unitHeight * 20),
                        Text(
                          _isFilterLoading ? "Loading..." : "Loading history...",
                          style: TextStyle(
                            color: Color(0xFFdccf7b),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                if (provider.historyList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
                          decoration: BoxDecoration(
                            color: Color(0xFF202020),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.history,
                            size: 48,
                            color: Color(0xFFdccf7b),
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          "No history available",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFdccf7b),
                          ),
                        ),
                        SizedBox(height: ScreenUtil.unitHeight * 20),
                        Text(
                          _selectedFilter == 'ALL'
                              ? "Your key transactions will appear here"
                              : "No ${_getDisplayName(_selectedFilter).toLowerCase()} transactions found", // Use display name here
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    await provider.getKeyHistoryWithFilter(_selectedFilter);
                  },
                  color: const Color(0xFFdccf7b),
                  child: ListView.builder(
                    padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
                    itemCount: provider.historyList.length,
                    itemBuilder: (context, index) {
                      HistoryItem item = provider.historyList[index];
                      String formattedDate = DateFormat(
                        'MMM dd, yyyy • hh:mm a',
                      ).format(DateTime.parse(item.transactionDate).toLocal());

                      bool hasBonus = item.bonusAmount != null && 
                                     item.bonusAmount! > 0;
                      
                      return AnimatedContainer(
                        duration: Duration(milliseconds: 300 + (index * 100)),
                        curve: Curves.easeOutBack,
                        child: Container(
                          margin: EdgeInsets.only(
                            bottom: ScreenUtil.unitHeight * 20,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF202020),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.06),
                                blurRadius: 12,
                                offset: const Offset(4, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {},
                              child: Padding(
                                padding: EdgeInsets.all(
                                  ScreenUtil.unitHeight * 20,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(
                                            ScreenUtil.unitHeight * 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFFFFF)
                                                .withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Icon(
                                            Icons.history,
                                            color: const Color(0xFFdccf7b),
                                            size: 20,
                                          ),
                                        ),
                                        SizedBox(
                                          width: ScreenUtil.unitHeight * 20,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                "Date",
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.white,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              SizedBox(
                                                height:
                                                    ScreenUtil.unitHeight * 5,
                                              ),
                                              Text(
                                                formattedDate,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: ScreenUtil.unitHeight * 20,
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(
                                        ScreenUtil.unitHeight * 20,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Color(0xFF202020),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "TYPE",
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                    letterSpacing: 0.8,
                                                  ),
                                                ),
                                                SizedBox(
                                                  height:
                                                      ScreenUtil.unitHeight * 5,
                                                ),
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal:
                                                        ScreenUtil.unitHeight * 8,
                                                    vertical:
                                                        ScreenUtil.unitHeight * 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _getTypeColor(
                                                      item.walletTransactionType,
                                                    ).withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    _getTransactionDisplayType(item.walletTransactionType), // Use display name here
                                                    style: TextStyle(
                                                      fontSize:
                                                          ScreenUtil.unitHeight *
                                                              12,
                                                      fontWeight: FontWeight.w600,
                                                      color: _getTypeColor(
                                                        item.walletTransactionType,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            width: ScreenUtil.unitHeight * 20,
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "BASE AMOUNT",
                                                  style: TextStyle(
                                                    fontSize:
                                                        ScreenUtil.unitHeight * 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                    letterSpacing: 0.8,
                                                  ),
                                                ),
                                                SizedBox(height: 4),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.all(
                                                        ScreenUtil.unitHeight * 6,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFF059669)
                                                            .withOpacity(0.1),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: Icon(
                                                        Icons.currency_rupee_sharp,
                                                        color: Color(0xFF059669),
                                                        size: ScreenUtil.unitHeight * 12,
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: ScreenUtil.unitHeight * 8,
                                                    ),
                                                    Text(
                                                      item.amount.toString(),
                                                      style: TextStyle(
                                                        fontSize: ScreenUtil.unitHeight * 14,
                                                        fontWeight: FontWeight.w600,
                                                        color: Color(0xFFdccf7b),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (hasBonus) ...[
                                      SizedBox(height: ScreenUtil.unitHeight * 15),
                                      Container(
                                        padding: EdgeInsets.all(
                                          ScreenUtil.unitHeight * 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Color(0xFF1a4d3a),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Color(0xFF059669).withOpacity(0.3),
                                            width: 1,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        "BONUS AMOUNT",
                                                        style: TextStyle(
                                                          fontSize:
                                                              ScreenUtil.unitHeight * 11,
                                                          fontWeight: FontWeight.w600,
                                                          color: Color(0xFF059669),
                                                          letterSpacing: 0.8,
                                                        ),
                                                      ),
                                                      SizedBox(height: 4),
                                                      Row(
                                                        children: [
                                                          Container(
                                                            padding: EdgeInsets.all(
                                                              ScreenUtil.unitHeight * 6,
                                                            ),
                                                            decoration: BoxDecoration(
                                                              color: Color(0xFF059669)
                                                                  .withOpacity(0.2),
                                                              shape: BoxShape.circle,
                                                            ),
                                                            child: Icon(
                                                              Icons.currency_rupee_sharp,
                                                              color: Color(0xFF059669),
                                                              size: ScreenUtil.unitHeight * 12,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            width: ScreenUtil.unitHeight * 8,
                                                          ),
                                                          Text(
                                                            item.bonusAmount.toString(),
                                                            style: TextStyle(
                                                              fontSize: ScreenUtil.unitHeight * 14,
                                                              fontWeight: FontWeight.w600,
                                                              color: Color(0xFF059669),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(width: ScreenUtil.unitHeight * 20),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      "MARGIN %",
                                                      style: TextStyle(
                                                        fontSize:
                                                            ScreenUtil.unitHeight * 11,
                                                        fontWeight: FontWeight.w600,
                                                        color: Color(0xFF059669),
                                                        letterSpacing: 0.8,
                                                      ),
                                                    ),
                                                    SizedBox(height: 4),
                                                    Container(
                                                      padding: EdgeInsets.symmetric(
                                                        horizontal: ScreenUtil.unitHeight * 8,
                                                        vertical: ScreenUtil.unitHeight * 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: Color(0xFF059669),
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Text(
                                                        "${item.bonusPercentage}%",
                                                        style: TextStyle(
                                                          fontSize: ScreenUtil.unitHeight * 12,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: ScreenUtil.unitHeight * 12),
                                            Container(
                                              width: double.infinity,
                                              padding: EdgeInsets.symmetric(
                                                vertical: ScreenUtil.unitHeight * 8,
                                                horizontal: ScreenUtil.unitHeight * 12,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Color(0xFF059669).withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "Total Received: ",
                                                    style: TextStyle(
                                                      fontSize: ScreenUtil.unitHeight * 12,
                                                      fontWeight: FontWeight.w500,
                                                      color: Colors.white70,
                                                    ),
                                                  ),
                                                  Icon(
                                                    Icons.currency_rupee_sharp,
                                                    color: Color(0xFFdccf7b),
                                                    size: ScreenUtil.unitHeight * 12,
                                                  ),
                                                  Text(
                                                    "${item.amount + item.bonusAmount!}",
                                                    style: TextStyle(
                                                      fontSize: ScreenUtil.unitHeight * 14,
                                                      fontWeight: FontWeight.bold,
                                                      color: Color(0xFFdccf7b),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    SizedBox(
                                      height: ScreenUtil.unitHeight * 20,
                                    ),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.vpn_key,
                                          size: ScreenUtil.unitHeight * 16,
                                          color: Color(0xFFdccf7b),
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          item.walletTransactionId,
                                          style: TextStyle(
                                            fontSize: ScreenUtil.unitHeight * 14,
                                            color: Color(0xFFdccf7b),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(String walletTransactionType) {
    switch (walletTransactionType.toLowerCase()) {
      case 'allocation':
        return Colors.green;
      case 'warranty_usage':
        return Colors.red;
      default:
        return const Color(0xFF6B7280);
    }
  }
}