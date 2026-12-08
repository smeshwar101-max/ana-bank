import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AnaBankApp());
}

class AnaBankApp extends StatelessWidget {
  const AnaBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ana Bank',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F2B46),
          primary: const Color(0xFF0F2B46),
          secondary: const Color(0xFFC59B27),
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F2B46),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const LoginScreen(),
    );
  }
}

/// الشبكات المعتمدة لإرسال وصرف الحوالات
const List<String> kRemittanceNetworks = [
  'ياه موني',
  'حزمي تحويل',
  'اتش بي فاست',
  'النجم',
  'الامتياز',
  'المميز اكس برس',
  'الاكوع موني',
];

const List<String> kCurrencies = ['ريال يمني (YER)', 'ريال سعودي (SAR)', 'دولار أمريكي (USD)'];

class RemittanceRecord {
  final String code;
  final String network;
  final String senderName;
  final String senderPhone;
  String receiverName;
  final String receiverPhone;
  final double amount;
  final String currency;
  final DateTime createdAt;
  bool isPaid;
  DateTime? paidAt;
  String? receiverDocumentPath;

  RemittanceRecord({
    required this.code,
    required this.network,
    required this.senderName,
    required this.senderPhone,
    required this.receiverName,
    required this.receiverPhone,
    required this.amount,
    required this.currency,
    required this.createdAt,
    this.isPaid = false,
    this.paidAt,
    this.receiverDocumentPath,
  });
}

class AccountTransaction {
  final String reference;
  final String type; // إيداع | سحب | إرسال حوالة | صرف حوالة
  final String accountOrCode;
  final String partyName;
  final double amount;
  final String currency;
  final String note;
  final DateTime dateTime;

  AccountTransaction({
    required this.reference,
    required this.type,
    required this.accountOrCode,
    required this.partyName,
    required this.amount,
    required this.currency,
    required this.note,
    required this.dateTime,
  });
}

/// التحقق من الاسم الرباعي بحيث تكون كل فاصلة (، أو ,) تفصل بين اسمين (4 أجزاء إجبارية)
String? validateQuadName(String? value, String fieldLabel) {
  if (value == null || value.trim().isEmpty) {
    return 'يرجى إدخال الاسم الرباعي لـ$fieldLabel مفصولاً بفاصلة (،)';
  }
  final normalized = value.replaceAll(',', '،');
  final rawSegments = normalized.split('،');

  if (rawSegments.length != 4) {
    return 'يجب كتابة 4 أسماء مفصولة بـ 3 فواصل لـ$fieldLabel (مثال: أحمد، محمد، علي، صالح)';
  }

  for (int i = 0; i < rawSegments.length; i++) {
    final part = rawSegments[i].trim();
    if (part.isEmpty || part.length < 2) {
      return 'الاسم رقم ${i + 1} في حقل $fieldLabel غير مكتمل (حرفان على الأقل)';
    }
  }
  return null;
}

/// شاشة تسجيل الدخول السريعة للموظف / الوكيل
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userCtrl = TextEditingController(text: 'admin');
  final _passCtrl = TextEditingController(text: '1234');
  bool _obscure = true;

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _login() {
    if (_userCtrl.text.trim().isEmpty || _passCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال اسم المستخدم وكلمة المرور')),
      );
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => DashboardScreen(agentName: _userCtrl.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F2B46),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.account_balance, color: Color(0xFFC59B27), size: 34),
                        SizedBox(height: 4),
                        Text(
                          'ANA BANK',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'انا بنك - ANA BANK',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F2B46),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'نظام الحوالات والخدمات المصرفية',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _userCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المستخدم / رمز الوكيل',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'كلمة المرور',
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _login,
                      child: const Text('تسجيل الدخول', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// نموذج بيانات السند الموحد
class VoucherData {
  final String title;
  final String reference;
  final DateTime dateTime;
  final Map<String, String> fields;
  final bool showReceiverSignatureAndPhone;
  final String? defaultReceiverPhone;

  VoucherData({
    required this.title,
    required this.reference,
    required this.dateTime,
    required this.fields,
    this.showReceiverSignatureAndPhone = false,
    this.defaultReceiverPhone,
  });
}

/// شاشة عرض وطباعة السند بشعار ANA BANK
class VoucherScreen extends StatefulWidget {
  final VoucherData voucher;

  const VoucherScreen({super.key, required this.voucher});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  late final TextEditingController _receiverPhoneCtrl;
  final TextEditingController _receiverSignatureCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _receiverPhoneCtrl = TextEditingController(
      text: widget.voucher.defaultReceiverPhone ?? '',
    );
  }

  @override
  void dispose() {
    _receiverPhoneCtrl.dispose();
    _receiverSignatureCtrl.dispose();
    super.dispose();
  }

  Future<void> _printVoucher() async {
    final arabicFont = await PdfGoogleFonts.cairoRegular();
    final arabicBoldFont = await PdfGoogleFonts.cairoBold();

    final doc = pw.Document();
    final rows = <List<String>>[
      ['مرجع العملية', widget.voucher.reference],
      ['التاريخ والوقت', widget.voucher.dateTime.toString().substring(0, 16)],
      ...widget.voucher.fields.entries.map((e) => [e.key, e.value]),
      if (widget.voucher.showReceiverSignatureAndPhone) ...[
        [
          'رقم هاتف المستلم',
          _receiverPhoneCtrl.text.trim().isEmpty
              ? '____________________'
              : _receiverPhoneCtrl.text.trim(),
        ],
        [
          'توقيع المستلم',
          _receiverSignatureCtrl.text.trim().isEmpty
              ? '____________________'
              : _receiverSignatureCtrl.text.trim(),
        ],
      ],
    ];

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(
          base: arabicFont,
          bold: arabicBoldFont,
        ),
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.blueGrey800, width: 1.5),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'انا بنك - ANA BANK',
                          style: pw.TextStyle(
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blueGrey900,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          widget.voucher.title,
                          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.blueGrey900,
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.Text(
                        'ANA BANK',
                        style: pw.TextStyle(
                          color: PdfColors.amber300,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                pw.Divider(height: 24, thickness: 1.2),
                ...rows.map(
                  (row) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(vertical: 7, horizontal: 8),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.7),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(row[0], style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text(row[1]),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(height: 24),
                pw.Text(
                  'مستند إلكتروني صادر عن نظام انا بنك (ANA BANK)',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.voucher.title),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ترويسة السند بشعار ANA BANK
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F2B46),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.account_balance,
                          color: Color(0xFFC59B27),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'انا بنك - ANA BANK',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              widget.voucher.title,
                              style: const TextStyle(
                                color: Color(0xFFC59B27),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _buildRow('مرجع العملية', widget.voucher.reference),
                _buildRow('التاريخ والوقت', widget.voucher.dateTime.toString().substring(0, 16)),
                const Divider(height: 20),
                ...widget.voucher.fields.entries.map((e) => _buildRow(e.key, e.value)),
                if (widget.voucher.showReceiverSignatureAndPhone) ...[
                  const Divider(height: 24),
                  const Text(
                    'بيانات الاستلام والتوقيع',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F2B46),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _receiverPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم هاتف المستلم',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _receiverSignatureCtrl,
                    decoration: const InputDecoration(
                      labelText: 'مكان توقيع المستلم (اكتب الاسم أو التوقيع)',
                      prefixIcon: Icon(Icons.draw),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _printVoucher,
                        icon: const Icon(Icons.print),
                        label: const Text('طباعة السند'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                        label: const Text('إغلاق'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

/// الشاشة الرئيسية للخدمات المصرفية والحوالات
class DashboardScreen extends StatefulWidget {
  final String agentName;

  const DashboardScreen({super.key, required this.agentName});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabIndex = 0;

  // أرصدة الصندوق التجريبية
  double _yerBalance = 2500000;
  double _sarBalance = 15000;
  double _usdBalance = 4200;

  // سجل الحوالات التجريبي (يتضمن حوالة مصروفة مسبقاً للاختبار وحوالة جاهزة للصرف)
  final List<RemittanceRecord> _remittances = [
    RemittanceRecord(
      code: '1001',
      network: 'ياه موني',
      senderName: 'صادق، أحمد، علي، مشوار',
      senderPhone: '770000001',
      receiverName: 'محمد، حسن، سالم، العمري',
      receiverPhone: '770000002',
      amount: 50000,
      currency: 'ريال يمني (YER)',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isPaid: true,
      paidAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    RemittanceRecord(
      code: '1002',
      network: 'النجم',
      senderName: 'علي، سعيد، محمد، الحيمي',
      senderPhone: '770000003',
      receiverName: 'سالم، عبدالله، أحمد، الشرعبي',
      receiverPhone: '770000004',
      amount: 120000,
      currency: 'ريال يمني (YER)',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      isPaid: false,
    ),
  ];

  final List<AccountTransaction> _transactions = [];

  String _searchQuery = '';
  String _statusFilter = 'الكل'; // الكل | غير مصروفة | مصروفة

  void _updateBalance(String currency, double delta) {
    if (currency.contains('YER')) {
      _yerBalance += delta;
    } else if (currency.contains('SAR')) {
      _sarBalance += delta;
    } else {
      _usdBalance += delta;
    }
  }

  /// 1. إرسال حوالة
  void _openSendRemittance() {
    final formKey = GlobalKey<FormState>();
    String selectedNetwork = kRemittanceNetworks.first;
    String selectedCurrency = kCurrencies.first;
    final senderName = TextEditingController();
    final senderPhone = TextEditingController();
    final receiverName = TextEditingController();
    final receiverPhone = TextEditingController();
    final amount = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'إرسال حوالة جديدة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedNetwork,
                  items: kRemittanceNetworks
                      .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                      .toList(),
                  onChanged: (v) => selectedNetwork = v ?? kRemittanceNetworks.first,
                  decoration: const InputDecoration(
                    labelText: 'شبكة التحويل',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: senderName,
                  decoration: const InputDecoration(
                    labelText: 'اسم المرسل الرباعي (مثال: أحمد، محمد، علي، صالح)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => validateQuadName(v, 'المرسل'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: senderPhone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم هاتف المرسل',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'يرجى إدخال رقم هاتف المرسل' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: receiverName,
                  decoration: const InputDecoration(
                    labelText: 'اسم المستلم الرباعي (مثال: سعيد، حسن، سالم، العمري)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => validateQuadName(v, 'المستلم'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: receiverPhone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم هاتف المستلم',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'يرجى إدخال رقم هاتف المستلم' : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: amount,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'مبلغ الحوالة',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final val = double.tryParse((v ?? '').trim());
                          if (val == null || val <= 0) return 'أدخل مبلغاً صحيحاً';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCurrency,
                        items: kCurrencies
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => selectedCurrency = v ?? kCurrencies.first,
                        decoration: const InputDecoration(
                          labelText: 'العملة',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final refCode = (1003 + _remittances.length).toString();
                    final parsedAmount = double.parse(amount.text.trim());
                    final record = RemittanceRecord(
                      code: refCode,
                      network: selectedNetwork,
                      senderName: senderName.text.trim(),
                      senderPhone: senderPhone.text.trim(),
                      receiverName: receiverName.text.trim(),
                      receiverPhone: receiverPhone.text.trim(),
                      amount: parsedAmount,
                      currency: selectedCurrency,
                      createdAt: DateTime.now(),
                    );
                    setState(() {
                      _remittances.insert(0, record);
                      _updateBalance(selectedCurrency, parsedAmount);
                      _transactions.insert(
                        0,
                        AccountTransaction(
                          reference: refCode,
                          type: 'إرسال حوالة ($selectedNetwork)',
                          accountOrCode: refCode,
                          partyName: record.receiverName,
                          amount: parsedAmount,
                          currency: selectedCurrency,
                          note: 'إرسال عبر $selectedNetwork',
                          dateTime: DateTime.now(),
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VoucherScreen(
                          voucher: VoucherData(
                            title: 'سند إرسال حوالة',
                            reference: refCode,
                            dateTime: DateTime.now(),
                            fields: {
                              'رقم الحوالة': refCode,
                              'شبكة التحويل': record.network,
                              'اسم المرسل': record.senderName,
                              'هاتف المرسل': record.senderPhone,
                              'اسم المستلم': record.receiverName,
                              'هاتف المستلم': record.receiverPhone,
                              'مبلغ الحوالة': '${record.amount.toStringAsFixed(0)} ${record.currency}',
                            },
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('إرسال الحوالة وإصدار السند'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 2. صرف حوالة (مع منع الصرف المكرر وإلزام إرفاق صورة الوثيقة)
  void _openPayRemittance({String? prefillCode}) {
    final codeCtrl = TextEditingController(text: prefillCode ?? '');
    final receiverNameCtrl = TextEditingController();
    final picker = ImagePicker();
    String? docPath;
    RemittanceRecord? found;
    bool searched = false;

    if (prefillCode != null && prefillCode.isNotEmpty) {
      final match = _remittances.where((r) => r.code == prefillCode).toList();
      if (match.isNotEmpty) {
        found = match.first;
        receiverNameCtrl.text = found.receiverName;
        searched = true;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'صرف حوالة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: codeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'رقم الحوالة (مثال: 1001 أو 1002)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final match = _remittances
                            .where((r) => r.code == codeCtrl.text.trim())
                            .toList();
                        setModalState(() {
                          searched = true;
                          found = match.isNotEmpty ? match.first : null;
                          docPath = null;
                          if (found != null) {
                            receiverNameCtrl.text = found!.receiverName;
                          }
                        });
                      },
                      child: const Text('بحث'),
                    ),
                  ],
                ),
                if (searched && found == null) ...[
                  const SizedBox(height: 12),
                  const Card(
                    color: Color(0xFFFFF4E5),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('لم يتم العثور على حوالة بهذا الرقم.'),
                    ),
                  ),
                ],
                // شعار تحذيري عند محاولة صرف حوالة مصروفة من سابق
                if (found != null && found!.isPaid) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade700, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.report_gmailerrorred, color: Colors.red.shade800, size: 28),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'تنبيه: الحوالة مصروفة من سابق',
                                style: TextStyle(
                                  color: Colors.red.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('المستلم: ${found!.receiverName}'),
                        Text('المبلغ: ${found!.amount.toStringAsFixed(0)} ${found!.currency}'),
                        if (found!.paidAt != null)
                          Text('تاريخ الصرف السابق: ${found!.paidAt.toString().substring(0, 16)}'),
                      ],
                    ),
                  ),
                ],
                // نموذج صرف الحوالة غير المصروفة
                if (found != null && !found!.isPaid) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: const Color(0xFFF0F4F8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الشبكة: ${found!.network}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('المرسل: ${found!.senderName} (${found!.senderPhone})'),
                          Text('المبلغ: ${found!.amount.toStringAsFixed(0)} ${found!.currency}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: receiverNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المستلم الرباعي (مثال: سعيد، حسن، سالم، العمري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'إرفاق وثيقة المستلم (إجباري):',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final img = await picker.pickImage(source: ImageSource.camera);
                            if (img != null) setModalState(() => docPath = img.path);
                          },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('تصوير بالكاميرا'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final img = await picker.pickImage(source: ImageSource.gallery);
                            if (img != null) setModalState(() => docPath = img.path);
                          },
                          icon: const Icon(Icons.photo_library),
                          label: const Text('من الاستوديو'),
                        ),
                      ),
                    ],
                  ),
                  if (docPath != null) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(docPath!), height: 150, fit: BoxFit.cover),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      final nameError = validateQuadName(receiverNameCtrl.text, 'المستلم');
                      if (nameError != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(nameError)),
                        );
                        return;
                      }
                      if (docPath == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('يجب رفع صورة وثيقة المستلم من الاستوديو أو تصويرها بالكاميرا'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        found!.isPaid = true;
                        found!.paidAt = DateTime.now();
                        found!.receiverName = receiverNameCtrl.text.trim();
                        found!.receiverDocumentPath = docPath;
                        _updateBalance(found!.currency, -found!.amount);
                        _transactions.insert(
                          0,
                          AccountTransaction(
                            reference: found!.code,
                            type: 'صرف حوالة (${found!.network})',
                            accountOrCode: found!.code,
                            partyName: found!.receiverName,
                            amount: found!.amount,
                            currency: found!.currency,
                            note: 'صرف حوالة مع إرفاق وثيقة الهوية',
                            dateTime: DateTime.now(),
                          ),
                        );
                      });
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VoucherScreen(
                            voucher: VoucherData(
                              title: 'سند صرف حوالة',
                              reference: found!.code,
                              dateTime: DateTime.now(),
                              showReceiverSignatureAndPhone: true,
                              defaultReceiverPhone: found!.receiverPhone,
                              fields: {
                                'رقم الحوالة': found!.code,
                                'شبكة التحويل': found!.network,
                                'اسم المرسل': found!.senderName,
                                'هاتف المرسل': found!.senderPhone,
                                'اسم المستلم': found!.receiverName,
                                'هاتف المستلم المسجل': found!.receiverPhone,
                                'مبلغ الحوالة': '${found!.amount.toStringAsFixed(0)} ${found!.currency}',
                                'حالة الوثيقة': 'مرفقة ومعتمدة',
                              },
                            ),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('تأكيد الصرف وإصدار السند'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 3 و 4. السحب من حساب عميل أو الإيداع إلى حساب عميل
  void _openAccountOperation({required bool isDeposit}) {
    final formKey = GlobalKey<FormState>();
    final holderName = TextEditingController();
    final accountOrPhone = TextEditingController();
    final amount = TextEditingController();
    final note = TextEditingController();
    String selectedCurrency = kCurrencies.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isDeposit ? 'إيداع إلى حساب عميل' : 'سحب من حساب عميل',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (!isDeposit) ...[
                  TextFormField(
                    controller: holderName,
                    decoration: const InputDecoration(
                      labelText: 'اسم صاحب الحساب',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'يرجى إدخال اسم صاحب الحساب' : null,
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: accountOrPhone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الحساب / رقم الهاتف',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'يرجى إدخال رقم الحساب أو الهاتف' : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: amount,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'المبلغ',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final val = double.tryParse((v ?? '').trim());
                          if (val == null || val <= 0) return 'أدخل مبلغاً صحيحاً';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCurrency,
                        items: kCurrencies
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => selectedCurrency = v ?? kCurrencies.first,
                        decoration: const InputDecoration(
                          labelText: 'العملة',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                if (isDeposit) ...[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: note,
                    decoration: const InputDecoration(
                      labelText: 'الملاحظة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final ref = 'TXN-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
                    final parsedAmount = double.parse(amount.text.trim());
                    setState(() {
                      _updateBalance(selectedCurrency, isDeposit ? parsedAmount : -parsedAmount);
                      _transactions.insert(
                        0,
                        AccountTransaction(
                          reference: ref,
                          type: isDeposit ? 'إيداع حساب عميل' : 'سحب من حساب عميل',
                          accountOrCode: accountOrPhone.text.trim(),
                          partyName: isDeposit ? accountOrPhone.text.trim() : holderName.text.trim(),
                          amount: parsedAmount,
                          currency: selectedCurrency,
                          note: isDeposit ? (note.text.trim().isEmpty ? '-' : note.text.trim()) : 'سحب نقدي',
                          dateTime: DateTime.now(),
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VoucherScreen(
                          voucher: VoucherData(
                            title: isDeposit ? 'سند صرف / إيداع حساب عميل' : 'سند صرف / سحب من حساب عميل',
                            reference: ref,
                            dateTime: DateTime.now(),
                            fields: isDeposit
                                ? {
                                    'رقم الحساب / رقم الهاتف': accountOrPhone.text.trim(),
                                    'مرجع العملية': ref,
                                    'المبلغ': '${parsedAmount.toStringAsFixed(0)} $selectedCurrency',
                                    'الملاحظة': note.text.trim().isEmpty ? 'لا توجد ملاحظة' : note.text.trim(),
                                  }
                                : {
                                    'اسم صاحب الحساب': holderName.text.trim(),
                                    'رقم الحساب / رقم الهاتف': accountOrPhone.text.trim(),
                                    'مرجع العملية': ref,
                                    'المبلغ': '${parsedAmount.toStringAsFixed(0)} $selectedCurrency',
                                  },
                          ),
                        ),
                      ),
                    );
                  },
                  icon: Icon(isDeposit ? Icons.arrow_downward : Icons.arrow_upward),
                  label: Text(isDeposit ? 'تنفيذ الإيداع وإصدار السند' : 'تنفيذ السحب وإصدار السند'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ana Bank - انا بنك'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildHomeTab(),
          _buildRemittancesTab(),
          _buildStatementTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.swap_horiz), label: 'الحوالات'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'كشف الحساب'),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // بطاقة الأرصدة
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F2B46), Color(0xFF1D4E7B)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مرحباً، ${widget.agentName}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              const Text(
                'أرصدة الصندوق المتاحة',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _balanceChip('YER', _yerBalance.toStringAsFixed(0)),
                  const SizedBox(width: 8),
                  _balanceChip('SAR', _sarBalance.toStringAsFixed(0)),
                  const SizedBox(width: 8),
                  _balanceChip('USD', _usdBalance.toStringAsFixed(0)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'الخدمات المصرفية وخدمات الحوالات',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            _serviceCard(
              title: 'إرسال حوالة',
              subtitle: '7 شبكات معتمدة',
              icon: Icons.send,
              color: const Color(0xFF0F2B46),
              onTap: _openSendRemittance,
            ),
            _serviceCard(
              title: 'صرف حوالة',
              subtitle: 'مع توثيق الهوية',
              icon: Icons.payments,
              color: const Color(0xFF1E6F5C),
              onTap: () => _openPayRemittance(),
            ),
            _serviceCard(
              title: 'سحب من حساب',
              subtitle: 'سند صرف فوري',
              icon: Icons.arrow_upward,
              color: const Color(0xFFB85D19),
              onTap: () => _openAccountOperation(isDeposit: false),
            ),
            _serviceCard(
              title: 'إيداع إلى حساب',
              subtitle: 'إيداع وسند رسمي',
              icon: Icons.arrow_downward,
              color: const Color(0xFF2B5B84),
              onTap: () => _openAccountOperation(isDeposit: true),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'الشبكات المتاحة في النظام',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kRemittanceNetworks
              .map(
                (net) => Chip(
                  avatar: const Icon(Icons.hub, size: 16, color: Color(0xFF0F2B46)),
                  label: Text(net),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _balanceChip(String code, String amount) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(code, style: const TextStyle(color: Color(0xFFC59B27), fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              amount,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRemittancesTab() {
    final filtered = _remittances.where((r) {
      final matchesQuery = _searchQuery.isEmpty ||
          r.code.contains(_searchQuery) ||
          r.senderName.contains(_searchQuery) ||
          r.receiverName.contains(_searchQuery) ||
          r.network.contains(_searchQuery);
      final matchesStatus = _statusFilter == 'الكل' ||
          (_statusFilter == 'مصروفة' && r.isPaid) ||
          (_statusFilter == 'غير مصروفة' && !r.isPaid);
      return matchesQuery && matchesStatus;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: const InputDecoration(
                  hintText: 'بحث برقم الحوالة أو اسم المرسل أو المستلم أو الشبكة...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['الكل', 'غير مصروفة', 'مصروفة'].map((status) {
                  return ChoiceChip(
                    label: Text(status),
                    selected: _statusFilter == status,
                    onSelected: (_) => setState(() => _statusFilter = status),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: filtered.length,
            itemBuilder: (ctx, i) {
              final item = filtered[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: item.isPaid ? Colors.red.shade100 : Colors.green.shade100,
                    child: Icon(
                      item.isPaid ? Icons.check_circle : Icons.schedule,
                      color: item.isPaid ? Colors.red : Colors.green,
                    ),
                  ),
                  title: Text('${item.network} - رقم ${item.code}'),
                  subtitle: Text(
                    'المستلم: ${item.receiverName}\nالمبلغ: ${item.amount.toStringAsFixed(0)} ${item.currency}',
                  ),
                  isThreeLine: true,
                  trailing: item.isPaid
                      ? const Chip(
                          label: Text('مصروفة', style: TextStyle(color: Colors.red, fontSize: 11)),
                        )
                      : FilledButton(
                          onPressed: () => _openPayRemittance(prefillCode: item.code),
                          child: const Text('صرف'),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatementTab() {
    if (_transactions.isEmpty) {
      return const Center(
        child: Text('لا توجد حركات مسجلة في كشف الحساب بعد'),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _transactions.length,
      itemBuilder: (ctx, i) {
        final tx = _transactions[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.receipt_long, color: Color(0xFF0F2B46)),
            title: Text('${tx.type} (${tx.reference})'),
            subtitle: Text('${tx.partyName} - ${tx.note}\n${tx.dateTime.toString().substring(0, 16)}'),
            isThreeLine: true,
            trailing: Text(
              '${tx.amount.toStringAsFixed(0)}\n${tx.currency.split(' ').last}',
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}
