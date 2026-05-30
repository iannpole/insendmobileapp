import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/cart_provider.dart';
import '../services/order_service.dart';
import 'main_shell.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final OrderService _orderService = OrderService();

  // Form controllers
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _promoCtrl = TextEditingController();

  String _paymentMethod = 'qris';
  String _deliveryOption = 'standard';
  String? _appliedPromo;
  double _discountAmount = 0;
  String? _promoMsg;
  bool _promoError = false;
  bool _loading = false;
  String? _orderError;

  // Step: 'checkout' or 'success'
  String _step = 'checkout';
  double _finalTotal = 0;
  String _finalPayment = '';

  double get _deliveryFee {
    if (_deliveryOption == 'express') {
      return _subtotal >= 100000 ? 0 : 15000;
    }
    if (_deliveryOption == 'same_day') return 25000;
    return 0;
  }

  double get _subtotal {
    return context.read<CartProvider>().totalAmount;
  }

  double get _grandTotal {
    final total = _subtotal + _deliveryFee - _discountAmount;
    return total > 0 ? total : 0;
  }

  bool get _isValid {
    return _nameCtrl.text.trim().isNotEmpty &&
        _phoneCtrl.text.trim().isNotEmpty &&
        _streetCtrl.text.trim().isNotEmpty &&
        _cityCtrl.text.trim().isNotEmpty &&
        _provinceCtrl.text.trim().isNotEmpty &&
        _postalCtrl.text.trim().isNotEmpty;
  }

  void _applyPromo() {
    final code = _promoCtrl.text.toUpperCase();
    if (code == 'INSEND20') {
      setState(() {
        _appliedPromo = code;
        _discountAmount = 20000;
        _promoMsg = 'Voucher potongan Rp 20.000 berhasil!';
        _promoError = false;
      });
    } else if (code == 'SAYURSEGAR') {
      setState(() {
        _appliedPromo = code;
        _discountAmount = _subtotal * 0.1;
        _promoMsg = 'Voucher diskon 10% berhasil!';
        _promoError = false;
      });
    } else {
      setState(() {
        _appliedPromo = null;
        _discountAmount = 0;
        _promoMsg = 'Kode voucher tidak valid.';
        _promoError = true;
      });
    }
  }

  void _removePromo() {
    setState(() {
      _promoCtrl.clear();
      _appliedPromo = null;
      _discountAmount = 0;
      _promoMsg = null;
      _promoError = false;
    });
  }

  Future<void> _placeOrder() async {
    if (!_isValid) return;
    setState(() { _loading = true; _orderError = null; });

    try {
      final cart = context.read<CartProvider>();
      final items = cart.items.map((item) => {
        'product_id': item.product.id,
        'qty': item.quantity,
      }).toList();

      await _orderService.createOrder(
        items: items,
        shippingAddress: {
          'recipient_name': _nameCtrl.text,
          'phone': _phoneCtrl.text,
          'street': _streetCtrl.text,
          'city': _cityCtrl.text,
          'province': _provinceCtrl.text,
          'postal_code': _postalCtrl.text,
        },
        paymentMethod: _paymentMethod,
        deliveryFee: _deliveryFee,
        discountAmount: _discountAmount,
        promoCode: _appliedPromo,
        notes: _notesCtrl.text.isNotEmpty ? _notesCtrl.text : null,
      );

      setState(() {
        _finalTotal = _grandTotal;
        _finalPayment = _paymentMethod;
        _step = 'success';
      });
      cart.clearCart();
    } catch (e) {
      setState(() => _orderError = 'Gagal membuat pesanan. Pastikan stok mencukupi.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _provinceCtrl.dispose();
    _postalCtrl.dispose();
    _notesCtrl.dispose();
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_step == 'success') return _buildSuccess();
    return _buildCheckout();
  }

  Widget _buildCheckout() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_orderError != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(_orderError!, style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w500)),
              ),

            // Shipping
            _sectionTitle('📍 Shipping Details'),
            _input('Nama Penerima *', _nameCtrl),
            _input('No. Telepon *', _phoneCtrl),
            _input('Alamat Lengkap *', _streetCtrl, maxLines: 2),
            Row(children: [
              Expanded(child: _input('Kota *', _cityCtrl)),
              const SizedBox(width: 10),
              Expanded(child: _input('Provinsi *', _provinceCtrl)),
            ]),
            Row(children: [
              Expanded(child: _input('Kode Pos *', _postalCtrl)),
              const SizedBox(width: 10),
              Expanded(child: _input('Catatan', _notesCtrl)),
            ]),

            const SizedBox(height: 20),

            // Delivery
            _sectionTitle('🚚 Delivery Option'),
            _deliveryRadio('Standard Delivery', 'Estimasi 2–3 hari', 'standard', 'Gratis'),
            _deliveryRadio('Express Delivery', 'Estimasi 1 hari', 'express', _subtotal >= 100000 ? 'Gratis' : 'Rp 15.000'),
            _deliveryRadio('Same Day Delivery', 'Tiba hari ini', 'same_day', 'Rp 25.000'),

            const SizedBox(height: 20),

            // Promo
            _sectionTitle('🎫 Promo Code'),
            if (_appliedPromo == null) ...[
              Row(
                children: [
                  Expanded(child: _input('Contoh: INSEND20', _promoCtrl)),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _applyPromo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                ],
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Voucher Applied', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w700)),
                      Text(_appliedPromo!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                    GestureDetector(
                      onTap: _removePromo,
                      child: const Text('Remove', style: TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            if (_promoMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_promoMsg!, style: TextStyle(fontSize: 11, color: _promoError ? Colors.red : Colors.green[700], fontWeight: FontWeight.w500)),
              ),

            const SizedBox(height: 20),

            // Payment
            _sectionTitle('💳 Payment Method'),
            _paymentRadio('QRIS (GoPay, OVO, Dana)', 'Scan cepat & mudah', 'qris', '📱'),
            _paymentRadio('Virtual Account', 'BCA, Mandiri, BNI, BRI', 'bank_transfer', '🏦'),
            _paymentRadio('Cash on Delivery', 'Bayar saat pesanan tiba', 'cod', '💵'),

            const SizedBox(height: 20),

            // Summary
            Consumer<CartProvider>(builder: (_, cart, _) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
                child: Column(
                  children: [
                    _summaryRow('Subtotal (${cart.itemCount} item)', 'Rp ${_fmt(cart.totalAmount)}'),
                    _summaryRow('Ongkos Kirim', _deliveryFee == 0 ? 'Gratis' : 'Rp ${_fmt(_deliveryFee)}', isGreen: _deliveryFee == 0),
                    if (_discountAmount > 0) _summaryRow('Diskon Voucher', '-Rp ${_fmt(_discountAmount)}', isGreen: true),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                        Text('Rp ${_fmt(_grandTotal)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary)),
                      ],
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            // Place Order button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_isValid && !_loading) ? _placeOrder : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.cardBorder,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                ),
                child: Text(
                  _loading ? 'Processing...' : 'Place Order',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: const Color(0xFFE8F3EF), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, color: AppColors.primary, size: 48),
              ),
              const SizedBox(height: 20),
              const Text('Order Confirmed! 🎉', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              const Text('Pesanan Anda berhasil dibuat.', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 30),

              // Payment instructions
              if (_finalPayment == 'qris')
                _paymentInstruction('Silakan Lakukan Pembayaran QRIS', 'Buka aplikasi e-wallet Anda dan scan QR Code.', isQris: true)
              else if (_finalPayment == 'bank_transfer')
                _bankTransferInfo()
              else
                _paymentInstruction('Cash on Delivery (COD)', 'Siapkan uang tunai pas saat kurir tiba.'),

              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F3EF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Pembayaran', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    Text('Rp ${_fmt(_finalTotal)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary)),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MainShell(initialIndex: 3)),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Selesai & Lihat Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paymentInstruction(String title, String desc, {bool isQris = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), textAlign: TextAlign.center),
          if (isQris) ...[
            const SizedBox(height: 16),
            Image.asset(
              'assets/images/qris.png',
              width: 200,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 200,
                height: 200,
                color: Colors.grey[200],
                alignment: Alignment.center,
                child: const Text('Taruh gambar QRIS Anda di\nassets/images/qris.png', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _bankTransferInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
      child: Column(
        children: [
          const Text('Instruksi Transfer Bank', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
            child: const Column(
              children: [
                Text('Bank BCA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                SizedBox(height: 4),
                Text('736 158 9631', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                SizedBox(height: 2),
                Text('a/n Alhamid Adriansyah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text('Harap transfer tepat sesuai nominal.', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  // Helpers
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    );
  }

  Widget _input(String hint, TextEditingController ctrl, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 12, color: AppColors.textSecondary.withValues(alpha: 0.6)),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.cardBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.cardBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
        style: const TextStyle(fontSize: 13),
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _deliveryRadio(String title, String subtitle, String value, String price) {
    final selected = _deliveryOption == value;
    return GestureDetector(
      onTap: () => setState(() => _deliveryOption = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8F3EF) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : AppColors.textPrimary)),
              Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ])),
            Text(price, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: price == 'Gratis' ? AppColors.primary : AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  Widget _paymentRadio(String title, String subtitle, String value, String emoji) {
    final selected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE8F3EF) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.primary : AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, size: 18, color: selected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? AppColors.primary : AppColors.textPrimary)),
              Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ])),
            Text(emoji, style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isGreen ? AppColors.primary : AppColors.textPrimary)),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
