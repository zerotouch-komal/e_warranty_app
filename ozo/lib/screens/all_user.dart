import 'package:e_warranty/models/wallet_allocation_model.dart';
import 'package:e_warranty/provider/all_user_provider.dart';
import 'package:e_warranty/provider/wallet_provider.dart';
import 'package:e_warranty/screens/single_user.dart';
import 'package:e_warranty/utils/pixelutil.dart';
import 'package:e_warranty/utils/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserListScreen extends StatefulWidget {
  final String? userType;

  const UserListScreen({super.key, this.userType});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  final ScrollController _scrollController = ScrollController();

  static const Map<String, List<String>> hierarchyValidation = {
    "MAIN_OWNER": ["WHITELABEL_OWNER"],
    "WHITELABEL_OWNER": ["SUPER_STOCKIST", "DISTRIBUTOR", "MINI_DISTRIBUTOR"],
    "WHITELABEL_EMPLOYEE": ["SUPER_STOCKIST", "DISTRIBUTOR", "MINI_DISTRIBUTOR"],
    "SUPER_STOCKIST": ["DISTRIBUTOR", "SALES_EXECUTIVE", "RETAILER"],
    "DISTRIBUTOR": ["MINI_DISTRIBUTOR", "SALES_EXECUTIVE", "RETAILER"],
    "MINI_DISTRIBUTOR": ["SALES_EXECUTIVE", "RETAILER"],
    "SALES_EXECUTIVE": ["MINI_DISTRIBUTOR", "DISTRIBUTOR", "SALES_EXECUTIVE", "RETAILER"],
    "RETAILER": []
  };

  List<String> _availableUserTypes = [];
  String? _currentUserType;
  String _selectedUserType = 'ALL';

  @override
  void initState() {
    super.initState();
    _loadCurrentUserType();
    if (widget.userType != null) {
      _selectedUserType = widget.userType!;
    }
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadCurrentUserType() async {
    try {
      _currentUserType = SharedPreferenceHelper.instance.getString('userType');
      _setAvailableUserTypes();
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<UserProvider>().fetchAllUsers(userType: _selectedUserType);
      });
    } catch (e) {
      _availableUserTypes = [];
    }
    setState(() {});
  }

  void _setAvailableUserTypes() {
    _availableUserTypes = ['ALL'];
    
    if (_currentUserType != null && hierarchyValidation.containsKey(_currentUserType)) {
      List<String> allowedTypes = hierarchyValidation[_currentUserType!] ?? [];
      _availableUserTypes.addAll(allowedTypes);
    } else {
      _availableUserTypes.addAll([
        'TSM',
        'ASM',
        'SALES_EXECUTIVE',
        'SUPER_STOCKIST',
        'DISTRIBUTOR',
        'NATIONAL_DISTRIBUTOR',
        'MINI_DISTRIBUTOR',
        'RETAILER',
      ]);
    }
  }

  void _onScroll() {
    final userProvider = context.read<UserProvider>();
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent * 0.6 &&
        !userProvider.isFetchingMore) {
      userProvider.fetchMoreUsers();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  isError ? Icons.error_outline : Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                SizedBox(width: ScreenUtil.unitHeight * 20),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor:
                isError ? Colors.red.shade600 : Colors.green.shade600,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
            elevation: 6,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final users = userProvider.users;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          "User Management",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Color(0xFFdccf7b),
          ),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Color(0xFFdccf7b),
        elevation: 0,
        shadowColor: Colors.black12,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.black),
        ),
      ),
      body: Column(
        children: [
          _buildFilterSection(),
          Expanded(
            child: _buildBody(users, userProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<dynamic> users, UserProvider userProvider) {
    if (userProvider.isLoading) {
      return _buildLoadingState();
    }
    
    if (users.isEmpty) {
      return _buildEmptyState();
    }
    
    return _buildUserList(users, userProvider);
  }

  Widget _buildFilterSection() {
    return Container(
      padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
      decoration: BoxDecoration(
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader("Filter by User Type", Icons.filter_list),
          SizedBox(height: ScreenUtil.unitHeight * 16),
          _buildUserTypeDropdown(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Color(0xFFdccf7b)),
        SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFFdccf7b),
          ),
        ),
      ],
    );
  }

  Widget _buildUserTypeDropdown() {

    if (_availableUserTypes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.orange.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(12),
          color: Colors.orange.withOpacity(0.1),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.orange, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "No user types available to view based on your role.",
                style: TextStyle(
                  color: Colors.orange.shade700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: ScreenUtil.unitHeight * 20,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFdccf7b).withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
        color: Color(0xFF202020),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedUserType,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Color(0xFFdccf7b)),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          dropdownColor: Color(0xFF202020),
          items: _availableUserTypes.map((String userType) {
            return DropdownMenuItem<String>(
              value: userType,
              child: Text(
                userType == 'ALL'
                    ? 'All Users'
                    : userType.replaceAll('_', ' '),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: userType == _selectedUserType
                      ? Color(0xFFdccf7b)
                      : Colors.white,
                ),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null && newValue != _selectedUserType) {
              setState(() {
                _selectedUserType = newValue;
              });
              _applyFilter();
            }
          },
        ),
      ),
    );
  }

  void _applyFilter() {
    context.read<UserProvider>().fetchAllUsers(userType: _selectedUserType);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Color(0xFFdccf7b)),
          SizedBox(height: ScreenUtil.unitHeight * 20),
          Text(
            'No users found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFFdccf7b),
            ),
          ),
          SizedBox(height: ScreenUtil.unitHeight * 10),
          Text(
            _selectedUserType == 'ALL'
                ? 'No users available at the moment'
                : 'No ${_selectedUserType.replaceAll('_', ' ')} users found',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFdccf7b)),
          ),
          SizedBox(height: ScreenUtil.unitHeight * 20),
          Text(
            _selectedUserType == 'ALL' 
                ? 'Loading users...' 
                : 'Loading ${_selectedUserType.replaceAll('_', ' ')} users...',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList(List<dynamic> users, UserProvider userProvider) {
    return RefreshIndicator(
      onRefresh: () => userProvider.fetchAllUsers(userType: _selectedUserType),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
        itemCount: users.length + (userProvider.isFetchingMore ? 1 : 0),
        itemBuilder: (context, index) =>
            index < users.length
                ? _buildUserCard(
                    users[index],
                    userProvider.getCreatorLabel(users[index]),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFdccf7b),
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildUserCard(dynamic user, String creator) {
  return GestureDetector(
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UserDetailsScreen(userId: user.userId),
      ),
    ),
    child: Container(
      margin: EdgeInsets.only(bottom: ScreenUtil.unitHeight * 20),
      decoration: BoxDecoration(
        color: Color(0xFF202020),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserHeader(user),
            SizedBox(height: ScreenUtil.unitHeight * 20),
            _buildCreatorInfo(creator),
            SizedBox(height: ScreenUtil.unitHeight * 20),
            _buildWalletSection(user),
            SizedBox(height: ScreenUtil.unitHeight * 20),
            if (_canTransferToUser(user.userType))
              _buildTransferButton(user.userId),
          ],
        ),
      ),
    ),
  );
}

bool _canTransferToUser(String targetUserType) {
  if (_currentUserType == null) return false;
  
  List<String> allowedTypes = hierarchyValidation[_currentUserType] ?? [];
  
  return allowedTypes.contains(targetUserType.toUpperCase());
}

  Widget _buildUserHeader(dynamic user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Color(0xFFdccf7b).withOpacity(0.1),
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFFdccf7b),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: ScreenUtil.unitHeight * 5),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenUtil.unitHeight * 8,
                  vertical: ScreenUtil.unitHeight * 4,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFFdccf7b).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  user.userType.replaceAll('_', ' '),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFdccf7b),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCreatorInfo(String creator) {
    return Row(
      children: [
        Icon(Icons.person_outline, size: 16, color: Color(0xFFdccf7b)),
        const SizedBox(width: 8),
        Text(
          "Created by: ",
          style: TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          creator,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildWalletSection(dynamic user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Wallet Balance",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: ScreenUtil.unitHeight * 12),
        _buildKeyStatCard(
          title: "Available Amount",
          value: user.walletBalance.remainingAmount.toStringAsFixed(2),
          icon: Icons.account_balance_wallet_outlined,
          color: Colors.teal,
        ),
      ],
    );
  }

  Widget _buildKeyStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 20, color: color),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferButton(String userId) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _handleTransferKey(context, userId),
        icon: const Icon(Icons.swap_horiz, size: 18),
        label: const Text(
          "Transfer Amount",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF202020),
          foregroundColor: Color(0xFFdccf7b),
          elevation: 0,
          side: BorderSide(color: Color(0xFFdccf7b).withOpacity(0.3), width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtil.unitHeight * 20,
            vertical: ScreenUtil.unitHeight * 12,
          ),
        ),
      ),
    );
  }

  void _handleTransferKey(BuildContext context, String userId) async {
    final controller = TextEditingController();
    final keyProvider = Provider.of<KeyTransferProvider>(
      context,
      listen: false,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Color(0xFF202020),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDialogHeader(),
              SizedBox(height: ScreenUtil.unitHeight * 20),
              _buildAmountField(controller),
              SizedBox(height: ScreenUtil.unitHeight * 20),
              _buildDialogActions(controller, keyProvider, userId),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogHeader() {
  return Row(
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Color(0xFFdccf7b).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.wallet, color: Color(0xFFdccf7b), size: 24),
      ),
      SizedBox(width: ScreenUtil.unitHeight * 16),
      const Expanded(
        child: Text(
          "Transfer Amount",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.close, color: Colors.white, size: 24),
        style: IconButton.styleFrom(
          backgroundColor: Colors.red.withOpacity(0.1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    ],
  );
}


  Widget _buildAmountField(TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Number of Amount",
          style: TextStyle(fontWeight: FontWeight.w500, color: Colors.white),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter number of amount to transfer",
            hintStyle: TextStyle(color: Colors.grey.shade600),
            filled: true,
            fillColor: Color(0xFF202020),
            border: _buildInputBorder(Color(0xFFdccf7b).withOpacity(0.3)),
            enabledBorder: _buildInputBorder(Color(0xFFdccf7b).withOpacity(0.3)),
            focusedBorder: _buildInputBorder(Color(0xFFdccf7b), 2),
            contentPadding: EdgeInsets.symmetric(
              horizontal: ScreenUtil.unitHeight * 16,
              vertical: ScreenUtil.unitHeight * 16,
            ),
            prefixIcon: Icon(
              Icons.numbers_rounded,
              color: Color(0xFFdccf7b).withOpacity(0.7),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _buildInputBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

Widget _buildDialogActions(
  TextEditingController controller,
  KeyTransferProvider keyProvider,
  String userId,
) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      Expanded(
        child: ElevatedButton(
          onPressed: () => _processPreview(controller, keyProvider, userId),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              vertical: ScreenUtil.unitHeight * 12,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.preview, size: 18),
              SizedBox(width: 8),
              Text("Preview", style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
      SizedBox(width: ScreenUtil.unitHeight * 12),
      Expanded(
        child: ElevatedButton(
          onPressed: () => _processTransfer(controller, keyProvider, userId),
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFdccf7b),
            foregroundColor: Colors.black,
            padding: EdgeInsets.symmetric(
              vertical: ScreenUtil.unitHeight * 12,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.send_rounded, size: 18),
              SizedBox(width: 8),
              Text("Transfer", style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    ],
  );
}

void _processPreview(
  TextEditingController controller,
  KeyTransferProvider keyProvider,
  String userId,
) async {
  final count = int.tryParse(controller.text);
  if (count == null || count <= 0) {
    _showSnackBar(
      "Please enter a valid number",
      isError: true,
    );
    return;
  }

  _showLoadingDialog();
  final success = await keyProvider.previewTransfer(userId, count);
  Navigator.of(context).pop();
  
  if (mounted) {
    Navigator.of(context).pop();
    if (success && keyProvider.previewSummary != null) {
      _showPreviewPopup(keyProvider.previewSummary!, userId, count);
    } else {
      _showSnackBar(
        keyProvider.error ?? "Failed to get preview",
        isError: true,
      );
    }
  }
}

void _showPreviewPopup(WalletAllocationSummary summary, String userId, int amount) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Color(0xFF202020),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreviewPopupHeader(),
            SizedBox(height: ScreenUtil.unitHeight * 20),
            _buildPreviewSummaryContent(summary),
            SizedBox(height: ScreenUtil.unitHeight * 20),
            _buildPreviewPopupActions(userId, amount),
          ],
        ),
      ),
    ),
  );
}

Widget _buildPreviewPopupHeader() {
  return Row(
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.check_circle, color: Colors.green, size: 24),
      ),
      SizedBox(width: ScreenUtil.unitHeight * 16),
      const Expanded(
        child: Text(
          "Transfer Preview",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    ],
  );
}

Widget _buildPreviewSummaryContent(WalletAllocationSummary summary) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Color(0xFF1a1a1a),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.green.withOpacity(0.2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Allocation Summary",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: ScreenUtil.unitHeight * 16),
        _buildSummaryRow("Base Amount", "₹${summary.baseAmount}"),
        _buildSummaryRow("Bonus Amount", "₹${summary.bonusAmount}"),
        _buildSummaryRow("Bonus Percentage", "${summary.bonusPercentage}%"),
        Divider(color: Colors.grey.withOpacity(0.3)),
        _buildSummaryRow("Total Received", "₹${summary.totalReceived}", isTotal: true),
      ],
    ),
  );
}

Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
            color: Colors.white,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: FontWeight.w600,
            color: isTotal ? Colors.green : Color(0xFFdccf7b),
          ),
        ),
      ],
    ),
  );
}

Widget _buildPreviewPopupActions(String userId, int amount) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtil.unitHeight * 20,
            vertical: ScreenUtil.unitHeight * 12,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Text(
          "Close",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
      SizedBox(width: ScreenUtil.unitHeight * 12),
      ElevatedButton(
        onPressed: () => _processActualTransfer(userId, amount),
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFFdccf7b),
          foregroundColor: Colors.black,
          padding: EdgeInsets.symmetric(
            horizontal: ScreenUtil.unitHeight * 24,
            vertical: ScreenUtil.unitHeight * 12,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.send_rounded, size: 18),
            SizedBox(width: 8),
            Text("Confirm Transfer", style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    ],
  );
}

void _processActualTransfer(String userId, int amount) async {
  Navigator.of(context).pop();
  
  final keyProvider = Provider.of<KeyTransferProvider>(context, listen: false);
  
  _showLoadingDialog();
  final success = await keyProvider.transferKeys(userId, amount);
  Navigator.of(context).pop();

  if (mounted) {
    if (success) {
      _showSnackBar("Amount transferred successfully");
      context.read<UserProvider>().fetchAllUsers(userType: _selectedUserType);
    } else {
      _showSnackBar(
        keyProvider.error ?? "Failed to transfer amount",
        isError: true,
      );
    }
  } 
}

void _processTransfer(
  TextEditingController controller,
  KeyTransferProvider keyProvider,
  String userId,
) async {
  final count = int.tryParse(controller.text);
  if (count == null || count <= 0) {
    _showSnackBar(
      "Please enter a valid number",
      isError: true,
    );
    return;
  }

  _showLoadingDialog();
  final success = await keyProvider.transferKeys(userId, count);
  Navigator.of(context).pop();
  if (mounted) {
    Navigator.of(context).pop();
    if (success) {
      _showSnackBar("Wallet allocated successfully! User received the amount with bonus.");
      context.read<UserProvider>().fetchAllUsers(userType: _selectedUserType);
    } else {
      _showSnackBar(
        keyProvider.error ?? "Failed to transfer amount",
        isError: true,
      );
    }
  }
}

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: EdgeInsets.all(ScreenUtil.unitHeight * 20),
          decoration: BoxDecoration(
            color: Color(0xFF202020),
            borderRadius: BorderRadius.circular(12),
          ),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFdccf7b)),
          ),
        ),
      ),
    );
  }
}