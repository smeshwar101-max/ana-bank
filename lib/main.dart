import 'package:flutter/material.dart';

void main() {
  runApp(const AnaBankApp());
}

class AgentAccount {
  final int id;
  final String name;
  final String businessName;
  final String phone;
  double balance;
  double commission;

  AgentAccount({
    required this.id,
    required this.name,
    required this.businessName,
    required this.phone,
    required this.balance,
    required this.commission,
  });
}

class TransactionRecord {
  final String category;
  final String title;
  final String reference;
  final double amount;
  final double commission;
  final String status;
  final String time;

  TransactionRecord({
    required this.category,
    required this.title,
    required this.reference,
    required this.amount,
    required this.commission,
    required this.status,
    required this.time,
  });
}

class TransferRecord {
  final String trnNumber;
  final String service;
  final String senderName;
  final String senderPhone;
  final String receiverName;
  final String receiverPhone;
  final double amount;
  final double commission;
  String status;

  TransferRecord({
    required this.trnNumber,
    required this.service,
    required this.senderName,
    required this.senderPhone,
    required this.receiverName,
    required this.receiverPhone,
    required this.amount,
    required this.commission,
    this.status = 'pending',
  });
}

class WalletItem {
  final int id;
  final String name;
  final String kind;

  const WalletItem({required this.id, required this.name, required this.kind});
}

class ServiceItem {
  final String id;
  final String title;
  final IconData icon;
  final String route;

  const ServiceItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.route,
  });
}

class AnaBankApp extends StatefulWidget {
  const AnaBankApp({super.key});

  @override
  State<AnaBankApp> createState() => _AnaBankAppState();
}

class _AnaBankAppState extends State<AnaBankApp> {
  bool isDark = false;
  bool showBalance = true;
  bool showCommission = true;
  int balanceSlide = 0;
  int navIndex = 0;
  String activeSubRoute = 'home';

  String walletMode = 'deposit';
  WalletItem? selectedWallet;
  bool newWithdrawalActive = false;
  bool newWithdrawLocked = false;
  final TextEditingController wAccCtrl = TextEditingController();
  final TextEditingController wAmtCtrl = TextEditingController();
  final TextEditingController wNoteCtrl = TextEditingController();
  final TextEditingController wOtpCtrl = TextEditingController();

  String transferService = 'ياه موني';
  final TextEditingController rPhoneCtrl = TextEditingController();
  final TextEditingController rNameCtrl = TextEditingController();
  final TextEditingController sPhoneCtrl = TextEditingController();
  final TextEditingController sNameCtrl = TextEditingController();
  final TextEditingController sAmtCtrl = TextEditingController();

  final TextEditingController dNumCtrl = TextEditingController();
  final TextEditingController dOtpCtrl = TextEditingController();
  TransferRecord? disburseFound;
  String disburseDocLabel = '';

  final TextEditingController eNumCtrl = TextEditingController();
  final TextEditingController eRecNameCtrl = TextEditingController();
  final TextEditingController eRecPhoneCtrl = TextEditingController();
  TransferRecord? editFound;

  final AgentAccount agent = AgentAccount(
    id: 1,
    name: 'صادق أحمد مشوار',
    businessName: 'أنا بنك - الوكيل الرئيسي',
    phone: '777777777',
    balance: 150000,
    commission: 12500,
  );

  final Map<String, String> contacts = {
    '777777777': 'أحمد حسن علي',
    '711223344': 'محمد علي صالح',
  };

  final Map<String, TransferRecord> transfersMap = {};

  final List<WalletItem> wallets = const [
    WalletItem(id: 1, name: 'ياه موني', kind: 'wallet'),
    WalletItem(id: 2, name: 'علاء الدين', kind: 'wallet'),
    WalletItem(id: 3, name: 'أنا بنك', kind: 'wallet'),
    WalletItem(id: 4, name: 'كاش', kind: 'wallet'),
    WalletItem(id: 5, name: 'بنك اليمن والكويت', kind: 'bank'),
    WalletItem(id: 6, name: 'بنك التضامن', kind: 'bank'),
    WalletItem(id: 7, name: 'كاك بنك', kind: 'bank'),
  ];

  final List<ServiceItem> services = const [
    ServiceItem(
      id: 'transfers',
      title: 'إرسال وصرف حوالة',
      icon: Icons.swap_horiz_rounded,
      route: 'transfers',
    ),
    ServiceItem(
      id: 'wallet',
      title: 'إيداع وسحب',
      icon: Icons.account_balance_wallet_rounded,
      route: 'wallet',
    ),
    ServiceItem(
      id: 'recharge',
      title: 'شحن رصيد',
      icon: Icons.phone_android_rounded,
      route: 'recharge',
    ),
    ServiceItem(
      id: 'payments',
      title: 'المدفوعات',
      icon: Icons.payment_rounded,
      route: 'payments',
    ),
    ServiceItem(
      id: 'anabank',
      title: 'أنا بنك',
      icon: Icons.account_balance_rounded,
      route: 'anabank',
    ),
    ServiceItem(
      id: 'loans',
      title: 'القروض والايلون',
      icon: Icons.monetization_on_rounded,
      route: 'loans',
    ),
    ServiceItem(
      id: 'personal',
      title: 'خدماتي الشخصية',
      icon: Icons.grid_view_rounded,
      route: 'personal',
    ),
    ServiceItem(
      id: 'entertainment',
      title: 'الترفيه',
      icon: Icons.sports_esports_rounded,
      route: 'entertainment',
    ),
    ServiceItem(
      id: 'registration',
      title: 'تسجيل وتوثيق حساب',
      icon: Icons.how_to_reg_rounded,
      route: 'registration',
    ),
  ];

  final List<ServiceItem> personalServices = const [
    ServiceItem(
      id: 'exchange',
      title: 'مصارفة',
      icon: Icons.currency_exchange_rounded,
      route: 'exchange',
    ),
    ServiceItem(
      id: 'gold',
      title: 'منصة الذهب',
      icon: Icons.workspace_premium_rounded,
      route: 'gold',
    ),
    ServiceItem(
      id: 'atm',
      title: 'سحب صراف (حد 30,000)',
      icon: Icons.atm_rounded,
      route: 'atm',
    ),
    ServiceItem(
      id: 'wasel',
      title: 'خدمات واصل',
      icon: Icons.rocket_launch_rounded,
      route: 'wasel',
    ),
    ServiceItem(
      id: 'request',
      title: 'طلب أموال',
      icon: Icons.call_received_rounded,
      route: 'request',
    ),
    ServiceItem(
      id: 'merchant',
      title: 'دفع مشتريات',
      icon: Icons.storefront_rounded,
      route: 'merchant',
    ),
    ServiceItem(
      id: 'bank_tr',
      title: 'تحويل لحساب بنكي',
      icon: Icons.account_balance_rounded,
      route: 'bank_tr',
    ),
    ServiceItem(
      id: 'agent_tr',
      title: 'تحويل لحساب وكيل',
      icon: Icons.handshake_rounded,
      route: 'agent_tr',
    ),
  ];

  final List<TransactionRecord> transactions = [
    TransactionRecord(
      category: 'transfer',
      title: 'إرسال حوالة (ياه موني) إلى أحمد حسن علي',
      reference: 'TRN-900101',
      amount: 20000,
      commission: 400,
      status: 'مكتملة',
      time: '06/12/2026 20:00',
    ),
  ];

  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  void dispose() {
    wAccCtrl.dispose();
    wAmtCtrl.dispose();
    wNoteCtrl.dispose();
    wOtpCtrl.dispose();
    rPhoneCtrl.dispose();
    rNameCtrl.dispose();
    sPhoneCtrl.dispose();
    sNameCtrl.dispose();
    sAmtCtrl.dispose();
    dNumCtrl.dispose();
    dOtpCtrl.dispose();
    eNumCtrl.dispose();
    eRecNameCtrl.dispose();
    eRecPhoneCtrl.dispose();
    super.dispose();
  }

  String _fmtYer(double v) {
    final intVal = v.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < intVal.length; i++) {
      if (i > 0 && (intVal.length - i) % 3 == 0) buf.write(',');
      buf.write(intVal[i]);
    }
    return '${buf.toString()} ر.ي';
  }

  String _cleanYemeniPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty || !digits.startsWith('7')) return '';
    return digits.length > 9 ? digits.substring(0, 9) : digits;
  }

  void _pushTx(
    String category,
    String title,
    String ref,
    double amount,
    double comm, {
    String status = 'مكتملة',
  }) {
    final now = DateTime.now();
    final timeStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    transactions.insert(
      0,
      TransactionRecord(
        category: category,
        title: title,
        reference: ref,
        amount: amount,
        commission: comm,
        status: status,
        time: timeStr,
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(msg, textDirection: TextDirection.rtl),
        backgroundColor: isError
            ? const Color(0xFFDC2626)
            : const Color(0xFF0D3A66),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0xFF07192C) : const Color(0xFFE9EFF6);
    final cardColor = isDark ? const Color(0xFF0D243E) : Colors.white;
    final textColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0B2D52);
    final mutedColor = isDark
        ? const Color(0xFF9FB3C8)
        : const Color(0xFF4A6582);

    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      title: 'أنا بنك - Ana Bank',
      theme: ThemeData(
        useMaterial3: true,
        brightness: isDark ? Brightness.dark : Brightness.light,
        colorSchemeSeed: const Color(0xFF0D3A66),
        scaffoldBackgroundColor: bgColor,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(
        body: _buildBody(cardColor, textColor, mutedColor),
        bottomNavigationBar: NavigationBar(
          selectedIndex: navIndex,
          onDestinationSelected: (idx) {
            setState(() {
              navIndex = idx;
              activeSubRoute = idx == 0
                  ? 'home'
                  : (idx == 1 ? 'transactions' : 'settings');
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'معاملاتي',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(Color cardColor, Color textColor, Color mutedColor) {
    if (navIndex == 1 || activeSubRoute == 'transactions') {
      return _buildTransactionsScreen(cardColor, textColor, mutedColor);
    }
    if (navIndex == 2 || activeSubRoute == 'settings') {
      return _buildSettingsScreen(cardColor, textColor, mutedColor);
    }
    switch (activeSubRoute) {
      case 'wallet':
        return _buildWalletScreen(cardColor, textColor, mutedColor);
      case 'transfers':
        return _buildTransfersMenuScreen(cardColor, textColor, mutedColor);
      case 'send-transfer':
        return _buildSendTransferScreen(cardColor, textColor, mutedColor);
      case 'disburse-transfer':
        return _buildDisburseTransferScreen(cardColor, textColor, mutedColor);
      case 'edit-transfer':
        return _buildEditTransferScreen(cardColor, textColor, mutedColor);
      case 'personal':
        return _buildPersonalScreen(cardColor, textColor, mutedColor);
      case 'exchange':
        return _buildExchangeScreen(cardColor, textColor, mutedColor);
      case 'home':
        return _buildHomeScreen(cardColor, textColor, mutedColor);
      default:
        return _buildGenericServiceScreen(
          activeSubRoute,
          cardColor,
          textColor,
          mutedColor,
        );
    }
  }

  Widget _buildTopBar(String title, String subtitle, {VoidCallback? onBack}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 44, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF092747), Color(0xFF0D3A66), Color(0xFF154E85)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => isDark = !isDark),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    final walletList = wallets.where((w) => w.kind == 'wallet').toList();
    final bankList = wallets.where((w) => w.kind == 'bank').toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _buildTopBar(
          walletMode == 'deposit' ? 'إيداع إلى حساب عميل' : 'سحب من حساب عميل',
          'بنوك ومحافظ',
          onBack: () => setState(() {
            selectedWallet = null;
            newWithdrawalActive = false;
            newWithdrawLocked = false;
            activeSubRoute = 'home';
          }),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: walletMode == 'deposit'
                        ? const Color(0xFF0D3A66)
                        : null,
                    foregroundColor: walletMode == 'deposit'
                        ? Colors.white
                        : textColor,
                  ),
                  onPressed: () => setState(() {
                    walletMode = 'deposit';
                    selectedWallet = null;
                    newWithdrawalActive = false;
                    newWithdrawLocked = false;
                  }),
                  child: const Text('إيداع إلى حساب عميل'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: walletMode == 'withdraw'
                        ? const Color(0xFF0D3A66)
                        : null,
                    foregroundColor: walletMode == 'withdraw'
                        ? Colors.white
                        : textColor,
                  ),
                  onPressed: () => setState(() {
                    walletMode = 'withdraw';
                    selectedWallet = null;
                  }),
                  child: const Text('سحب من حساب عميل'),
                ),
              ),
            ],
          ),
        ),
        if (selectedWallet == null) ...[
          _buildWalletGroupCard('المحافظ', walletList, cardColor, textColor),
          _buildWalletGroupCard('البنوك', bankList, cardColor, textColor),
        ] else ...[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${walletMode == 'deposit' ? 'إيداع إلى' : 'سحب من'} ${selectedWallet!.name}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        selectedWallet = null;
                        newWithdrawalActive = false;
                        newWithdrawLocked = false;
                      }),
                      child: const Text('تغيير'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (walletMode == 'withdraw')
                  OutlinedButton(
                    onPressed: () => setState(() {
                      newWithdrawalActive = !newWithdrawalActive;
                      newWithdrawLocked = false;
                      wOtpCtrl.clear();
                    }),
                    child: Text(newWithdrawalActive ? 'جديد (مفعل)' : 'جديد'),
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: wAccCtrl,
                  enabled:
                      !(walletMode == 'withdraw' &&
                          newWithdrawalActive &&
                          newWithdrawLocked),
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الحساب / رقم الهاتف',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wAmtCtrl,
                  enabled:
                      !(walletMode == 'withdraw' &&
                          newWithdrawalActive &&
                          newWithdrawLocked),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'المبلغ (ريال يمني)',
                    border: OutlineInputBorder(),
                  ),
                ),
                if (walletMode == 'deposit') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: wNoteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظة (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3A66),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submitWalletDeposit,
                    child: const Text('تأكيد الإيداع'),
                  ),
                ] else if (newWithdrawalActive && !newWithdrawLocked) ...[
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3A66),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      final acc = wAccCtrl.text.trim();
                      final amt = double.tryParse(wAmtCtrl.text.trim()) ?? 0;
                      if (acc.isEmpty || amt <= 0) {
                        _showSnack(
                          'أدخل رقم الحساب/الهاتف والمبلغ الصحيح أولاً',
                          isError: true,
                        );
                        return;
                      }
                      setState(() => newWithdrawLocked = true);
                    },
                    child: const Text('تأكيد السحب'),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: wOtpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'رمز تأكيد السحب OTP (الرمز المؤقت: 1234)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3A66),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _submitWalletWithdraw,
                    child: Text(
                      newWithdrawalActive ? 'إتمام السحب' : 'تأكيد السحب',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWalletGroupCard(
    String heading,
    List<WalletItem> items,
    Color cardColor,
    Color textColor,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, idx) {
              final w = items[idx];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() {
                  selectedWallet = w;
                  newWithdrawalActive = false;
                  newWithdrawLocked = false;
                  wAccCtrl.clear();
                  wAmtCtrl.clear();
                  wNoteCtrl.clear();
                  wOtpCtrl.clear();
                }),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF133254)
                        : const Color(0xFFEEF4FA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        w.kind == 'wallet'
                            ? Icons.wallet_rounded
                            : Icons.account_balance_rounded,
                        color: const Color(0xFF0D3A66),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        w.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _submitWalletDeposit() {
    if (selectedWallet == null) return;
    final acc = wAccCtrl.text.trim();
    final amt = double.tryParse(wAmtCtrl.text.trim()) ?? 0;
    final note = wNoteCtrl.text.trim();
    if (acc.isEmpty || amt <= 0) {
      _showSnack('أدخل رقم الحساب/الهاتف ومبلغاً صحيحاً', isError: true);
      return;
    }
    if (agent.balance < amt) {
      _showSnack('رصيد الوكيل غير كافٍ لإتمام الإيداع', isError: true);
      return;
    }
    final comm = amt * 0.01;
    final vch =
        'VCH-${10000 + (DateTime.now().millisecondsSinceEpoch % 89999)}';
    setState(() {
      agent.balance -= amt;
      agent.commission += comm;
      _pushTx(
        'wallet',
        'إيداع إلى ${selectedWallet!.name} ($acc)${note.isNotEmpty ? ' - $note' : ''}',
        vch,
        amt,
        comm,
      );
      selectedWallet = null;
      wAccCtrl.clear();
      wAmtCtrl.clear();
      wNoteCtrl.clear();
    });
    _showSnack('تم الإيداع بنجاح • السند: $vch');
  }

  void _submitWalletWithdraw() {
    if (selectedWallet == null) return;
    final acc = wAccCtrl.text.trim();
    final amt = double.tryParse(wAmtCtrl.text.trim()) ?? 0;
    final otp = wOtpCtrl.text.trim();
    if (acc.isEmpty || amt <= 0) {
      _showSnack('أدخل رقم الحساب/الهاتف ومبلغاً صحيحاً', isError: true);
      return;
    }
    if (otp != '1234') {
      _showSnack('رمز OTP غير صحيح (الرمز المؤقت: 1234)', isError: true);
      return;
    }
    final comm = amt * 0.01;
    final vch =
        'VCH-${10000 + (DateTime.now().millisecondsSinceEpoch % 89999)}';
    setState(() {
      agent.balance += amt;
      agent.commission += comm;
      _pushTx(
        'wallet',
        'سحب من ${selectedWallet!.name} ($acc)',
        vch,
        amt,
        comm,
      );
      selectedWallet = null;
      newWithdrawalActive = false;
      newWithdrawLocked = false;
      wAccCtrl.clear();
      wAmtCtrl.clear();
      wOtpCtrl.clear();
    });
    _showSnack('تم السحب بنجاح • السند: $vch');
  }

  Widget _buildTransfersMenuScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      children: [
        _buildTopBar(
          'إرسال وصرف حوالة',
          'اختر نوع العملية المطلوبة',
          onBack: () => setState(() => activeSubRoute = 'home'),
        ),
        _buildMenuCard(
          'إرسال حوالة',
          'إرسال حوالة عبر ياه موني أو علاء الدين',
          Icons.outbox_rounded,
          () => setState(() => activeSubRoute = 'send-transfer'),
          cardColor,
          textColor,
          mutedColor,
        ),
        _buildMenuCard(
          'صرف حوالة',
          'البحث برقم الحوالة والتحقق وصرفها',
          Icons.move_to_inbox_rounded,
          () => setState(() => activeSubRoute = 'disburse-transfer'),
          cardColor,
          textColor,
          mutedColor,
        ),
        _buildMenuCard(
          'تعديل حوالة',
          'تعديل بيانات حوالة قبل صرفها',
          Icons.edit_rounded,
          () => setState(() => activeSubRoute = 'edit-transfer'),
          cardColor,
          textColor,
          mutedColor,
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    String title,
    String desc,
    IconData icon,
    VoidCallback onTap,
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF0D3A66),
          foregroundColor: Colors.white,
          child: Icon(icon),
        ),
        title: Text(
          title,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(desc, style: TextStyle(color: mutedColor, fontSize: 12)),
        trailing: const Icon(Icons.chevron_left_rounded),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSendTransferScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _buildTopBar(
          'إرسال حوالة',
          'أدخل بيانات المستلم والمرسل والمبلغ',
          onBack: () => setState(() => activeSubRoute = 'transfers'),
        ),
        Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: transferService,
                decoration: const InputDecoration(
                  labelText: 'نوع الخدمة',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'ياه موني', child: Text('ياه موني')),
                  DropdownMenuItem(
                    value: 'علاء الدين',
                    child: Text('علاء الدين'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => transferService = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم هاتف المستلم (يبدأ بـ 7 - 9 أرقام)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  final cleaned = _cleanYemeniPhone(val);
                  if (cleaned != val) {
                    rPhoneCtrl.value = TextEditingValue(
                      text: cleaned,
                      selection: TextSelection.collapsed(
                        offset: cleaned.length,
                      ),
                    );
                  }
                  if (cleaned.length == 9 &&
                      contacts[cleaned] != null &&
                      rNameCtrl.text.isEmpty) {
                    rNameCtrl.text = contacts[cleaned]!;
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم المستلم رباعي',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم هاتف المرسل (يبدأ بـ 7 - 9 أرقام)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  final cleaned = _cleanYemeniPhone(val);
                  if (cleaned != val) {
                    sPhoneCtrl.value = TextEditingValue(
                      text: cleaned,
                      selection: TextSelection.collapsed(
                        offset: cleaned.length,
                      ),
                    );
                  }
                  if (cleaned.length == 9 &&
                      contacts[cleaned] != null &&
                      sNameCtrl.text.isEmpty) {
                    sNameCtrl.text = contacts[cleaned]!;
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'اسم المرسل رباعي',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sAmtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'المبلغ (ريال يمني)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D3A66),
                  foregroundColor: Colors.white,
                ),
                onPressed: _submitSendTransfer,
                child: const Text('إرسال الحوالة'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _submitSendTransfer() {
    final rPhone = rPhoneCtrl.text.trim();
    final rName = rNameCtrl.text.trim();
    final sPhone = sPhoneCtrl.text.trim();
    final sName = sNameCtrl.text.trim();
    final amt = double.tryParse(sAmtCtrl.text.trim()) ?? 0;

    if (rPhone.length != 9 ||
        sPhone.length != 9 ||
        rName.isEmpty ||
        sName.isEmpty ||
        amt <= 0) {
      _showSnack(
        'يرجى تعبئة جميع الحقول وأرقام هواتف من 9 أرقام تبدأ بـ 7',
        isError: true,
      );
      return;
    }
    final comm = amt * 0.02;
    if (agent.balance < amt + comm) {
      _showSnack(
        'الرصيد المتاح لا يكفي لتغطية الحوالة والعمولة',
        isError: true,
      );
      return;
    }

    final trnNum =
        'TRN${(DateTime.now().millisecondsSinceEpoch % 100000000).toString().padLeft(8, '0')}';
    final record = TransferRecord(
      trnNumber: trnNum,
      service: transferService,
      senderName: sName,
      senderPhone: sPhone,
      receiverName: rName,
      receiverPhone: rPhone,
      amount: amt,
      commission: comm,
      status: 'pending',
    );

    setState(() {
      agent.balance -= (amt + comm);
      agent.commission += comm;
      contacts[rPhone] = rName;
      contacts[sPhone] = sName;
      transfersMap[trnNum] = record;
      _pushTx(
        'transfer',
        'إرسال حوالة ($transferService) إلى $rName',
        trnNum,
        amt,
        comm,
        status: 'معلقة',
      );
      rPhoneCtrl.clear();
      rNameCtrl.clear();
      sPhoneCtrl.clear();
      sNameCtrl.clear();
      sAmtCtrl.clear();
      activeSubRoute = 'home';
    });
    _showSnack('تم إرسال الحوالة بنجاح • رقم الحوالة: $trnNum');
  }

  Widget _buildDisburseTransferScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _buildTopBar(
          'صرف حوالة',
          'بحث برقم الحوالة',
          onBack: () => setState(() {
            disburseFound = null;
            disburseDocLabel = '';
            activeSubRoute = 'transfers';
          }),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: dNumCtrl,
                decoration: const InputDecoration(
                  labelText: 'رقم الحوالة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D3A66),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final num = dNumCtrl.text.trim();
                  if (num.isEmpty) {
                    _showSnack('أدخل رقم الحوالة أولاً', isError: true);
                    return;
                  }
                  setState(() {
                    disburseFound =
                        transfersMap[num] ??
                        TransferRecord(
                          trnNumber: num,
                          service: 'ياه موني',
                          senderName: 'علي محمد صالح',
                          senderPhone: '771234567',
                          receiverName: 'أحمد حسن علي',
                          receiverPhone: '733456789',
                          amount: 15000,
                          commission: 300,
                        );
                  });
                },
                child: const Text('بحث'),
              ),
            ],
          ),
        ),
        if (disburseFound != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'المرسل: ${disburseFound!.senderName} (${disburseFound!.senderPhone})',
                  style: TextStyle(color: textColor),
                ),
                Text(
                  'المستلم: ${disburseFound!.receiverName} (${disburseFound!.receiverPhone})',
                  style: TextStyle(color: textColor),
                ),
                Text(
                  'المبلغ: ${_fmtYer(disburseFound!.amount)} • العمولة: ${_fmtYer(disburseFound!.commission)}',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(
                          () => disburseDocLabel = 'وثيقة عبر الاستوديو',
                        ),
                        child: const Text('جلب من الاستوديو'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(
                          () => disburseDocLabel = 'وثيقة عبر الكاميرا',
                        ),
                        child: const Text('فتح الكاميرا'),
                      ),
                    ),
                  ],
                ),
                if (disburseDocLabel.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'تم إرفاق: $disburseDocLabel',
                      style: TextStyle(color: mutedColor, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: dOtpCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'رمز OTP (الرمز المؤقت: 1234)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D3A66),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (dOtpCtrl.text.trim() != '1234') {
                      _showSnack(
                        'رمز OTP غير صحيح (الرمز المؤقت: 1234)',
                        isError: true,
                      );
                      return;
                    }
                    final rec = disburseFound!;
                    setState(() {
                      agent.balance += rec.amount;
                      agent.commission += rec.commission;
                      rec.status = 'disbursed';
                      _pushTx(
                        'transfer',
                        'صرف حوالة ${rec.trnNumber}',
                        rec.trnNumber,
                        rec.amount,
                        rec.commission,
                        status: 'مصروفة',
                      );
                      disburseFound = null;
                      disburseDocLabel = '';
                      dNumCtrl.clear();
                      dOtpCtrl.clear();
                      activeSubRoute = 'home';
                    });
                    _showSnack('تم صرف الحوالة بنجاح');
                  },
                  child: const Text('تأكيد الصرف'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildEditTransferScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _buildTopBar(
          'تعديل حوالة',
          'تعديل قبل الصرف',
          onBack: () => setState(() {
            editFound = null;
            activeSubRoute = 'transfers';
          }),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: eNumCtrl,
                decoration: const InputDecoration(
                  labelText: 'رقم الحوالة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D3A66),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  final num = eNumCtrl.text.trim();
                  if (num.isEmpty) {
                    _showSnack('أدخل رقم الحوالة أولاً', isError: true);
                    return;
                  }
                  final found =
                      transfersMap[num] ??
                      TransferRecord(
                        trnNumber: num,
                        service: 'ياه موني',
                        senderName: 'مرسل',
                        senderPhone: '777777777',
                        receiverName: 'صالح محمد أحمد',
                        receiverPhone: '733987654',
                        amount: 10000,
                        commission: 200,
                      );
                  setState(() {
                    editFound = found;
                    eRecNameCtrl.text = found.receiverName;
                    eRecPhoneCtrl.text = found.receiverPhone;
                  });
                },
                child: const Text('بحث'),
              ),
            ],
          ),
        ),
        if (editFound != null)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: eRecNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم المستلم',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: eRecPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم هاتف المستلم (9 أرقام تبدأ بـ 7)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D3A66),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final newName = eRecNameCtrl.text.trim();
                    final newPhone = _cleanYemeniPhone(
                      eRecPhoneCtrl.text.trim(),
                    );
                    if (newName.isEmpty || newPhone.length != 9) {
                      _showSnack(
                        'تحقق من الاسم ورقم الهاتف المكون من 9 أرقام',
                        isError: true,
                      );
                      return;
                    }
                    setState(() {
                      _pushTx(
                        'transfer',
                        'تعديل حوالة ${editFound!.trnNumber}',
                        editFound!.trnNumber,
                        0,
                        0,
                        status: 'معدلة',
                      );
                      editFound = null;
                      eNumCtrl.clear();
                    });
                    _showSnack('تم حفظ تعديلات الحوالة');
                  },
                  child: const Text('حفظ التعديلات'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildHomeScreen(Color cardColor, Color textColor, Color mutedColor) {
    final currentAmount = balanceSlide == 0
        ? (showBalance ? _fmtYer(agent.balance) : '••••••')
        : (showCommission ? _fmtYer(agent.commission) : '••••••');

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 44, 16, 22),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF092747), Color(0xFF0D3A66), Color(0xFF154E85)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مرحباً بك، ${agent.name}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          agent.businessName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => isDark = !isDark),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () =>
                    setState(() => balanceSlide = balanceSlide == 0 ? 1 : 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(0.24)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            balanceSlide == 0
                                ? 'الرصيد المتاح • اضغط للتبديل'
                                : 'رصيد العمولات • اضغط للتبديل',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            currentAmount,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            if (balanceSlide == 0) {
                              showBalance = !showBalance;
                            } else {
                              showCommission = !showCommission;
                            }
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.2),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          (balanceSlide == 0 ? showBalance : showCommission)
                              ? 'إخفاء'
                              : 'إظهار',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final srv = services[index];
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => activeSubRoute = srv.route),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(srv.icon, size: 30, color: const Color(0xFF0D3A66)),
                      const SizedBox(height: 8),
                      Text(
                        srv.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'العمليات',
                style: TextStyle(
                  color: textColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => setState(() => navIndex = 1),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
        ),
        ...transactions.take(5).map((tx) {
          return Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tx.time,
                        style: TextStyle(color: mutedColor, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '-${_fmtYer(tx.amount)}',
                  style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPersonalScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      children: [
        _buildTopBar(
          'خدماتي الشخصية',
          'خدمات الوكيل المباشرة',
          onBack: () => setState(() => activeSubRoute = 'home'),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: personalServices.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, idx) {
              final item = personalServices[idx];
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  if (item.id == 'exchange') {
                    setState(() => activeSubRoute = 'exchange');
                  } else {
                    _showSnack('تم فتح خدمة: ${item.title}');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: 30, color: const Color(0xFF0D3A66)),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExchangeScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    final amtCtrl = TextEditingController();
    return ListView(
      children: [
        _buildTopBar(
          'مصارفة',
          'تحويل وصرف العملات',
          onBack: () => setState(() => activeSubRoute = 'personal'),
        ),
        Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'المبلغ (YER إلى SAR)',
                style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amtCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'أدخل المبلغ',
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () {
                  final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                  if (amt <= 0 || agent.balance < amt) {
                    _showSnack(
                      'تحقق من المبلغ أو الرصيد المتاح',
                      isError: true,
                    );
                    return;
                  }
                  final converted = (amt / 425.0).toStringAsFixed(2);
                  setState(() {
                    agent.balance -= amt;
                    agent.commission += amt * 0.005;
                    _pushTx(
                      'personal',
                      'مصارفة ($amt YER <- $converted SAR)',
                      'EX-${transactions.length + 101}',
                      amt,
                      amt * 0.005,
                    );
                    activeSubRoute = 'home';
                  });
                  _showSnack('تمت المصارفة بنجاح: $converted SAR');
                },
                child: const Text('تأكيد المصارفة'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGenericServiceScreen(
    String routeName,
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      children: [
        _buildTopBar(
          routeName,
          'شاشة الخدمة',
          onBack: () => setState(() => activeSubRoute = 'home'),
        ),
        Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'وحدة الخدمة: $routeName جاهزة للتوسعة داخل مشروع FlutLab.',
            style: TextStyle(color: textColor),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      children: [
        _buildTopBar('معاملاتي', 'سجل العمليات الكامل'),
        ...transactions.map((tx) {
          return Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.title,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'مرجع: ${tx.reference} • ${tx.time}',
                        style: TextStyle(color: mutedColor, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Text(
                  _fmtYer(tx.amount),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSettingsScreen(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return ListView(
      children: [
        _buildTopBar('الإعدادات', 'إدارة الحساب والمظهر'),
        Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                agent.name,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'رقم الحساب: ${agent.phone}',
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: Text('الوضع الداكن', style: TextStyle(color: textColor)),
                value: isDark,
                onChanged: (v) => setState(() => isDark = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
