import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import 'review_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _cancelling = false;
  late Order _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  Future<void> _cancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Batalkan Pesanan?'),
        content: const Text('Apakah Anda yakin ingin membatalkan pesanan ini? Stok akan dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _cancelling = true);
    try {
      await OrderService().cancelOrder(_order.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dibatalkan'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context, true); // Return true to trigger refresh
      }
    } catch (e) {
      if (mounted) {
        setState(() => _cancelling = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membatalkan: ${e.toString()}'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        title: Text('Pesanan ${_order.orderNumber}', style: const TextStyle(fontSize: 16)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status card
            _buildStatusCard(),
            const SizedBox(height: 16),

            // Tracking
            if (_order.trackingSteps.isNotEmpty) ...[
              _buildTrackingCard(),
              const SizedBox(height: 16),
            ],

            // Items
            _buildItemsCard(),
            const SizedBox(height: 16),

            // Payment info
            _buildPaymentCard(),
            const SizedBox(height: 16),

            if (_order.status == 'pending' || _order.status == 'awaiting_payment') ...[
              _buildPaymentInstructions(),
              const SizedBox(height: 16),
            ],

            // Actions
            _buildActions(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _statusColor(_order.status).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_statusIcon(_order.status), color: _statusColor(_order.status), size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_statusLabel(_order.status),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _statusColor(_order.status))),
                const SizedBox(height: 4),
                if (_order.createdAt != null)
                  Text('Dibuat: ${_order.createdAt}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          _statusBadge(_order.status),
        ],
      ),
    );
  }

  Widget _buildTrackingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lacak Pesanan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          ...List.generate(_order.trackingSteps.length, (i) {
            final step = _order.trackingSteps[i];
            final isLast = i == _order.trackingSteps.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 14, height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step.status == 'done' ? AppColors.success
                            : step.status == 'active' ? AppColors.warning : AppColors.surface,
                        border: Border.all(
                          color: step.status == 'done' ? AppColors.success
                              : step.status == 'active' ? AppColors.warning : AppColors.cardBorder,
                          width: 2,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(width: 2, height: 24,
                          color: step.status == 'done' ? AppColors.success : AppColors.cardBorder),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(step.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: step.status == 'pending' ? FontWeight.w400 : FontWeight.w500,
                              color: step.status == 'pending' ? AppColors.textSecondary : AppColors.textPrimary,
                            )),
                        if (step.time != null)
                          Text(step.time!, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildItemsCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Detail Produk', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          ...(_order.items.map((item) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(child: Text(item.emoji ?? '📦', style: const TextStyle(fontSize: 22))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text('${item.quantity}x  ×  Rp ${_fmt(item.price)}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Text('Rp ${_fmt(item.price * item.quantity)}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
              ))),
          const Divider(height: 1, color: AppColors.cardBorder),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                Text('Rp ${_fmt(_order.totalPrice)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Informasi Pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          _paymentRow('Metode', _order.paymentMethod ?? 'COD (Bayar di Tempat)'),
          _paymentRow('Status', _paymentStatusLabel(_order.paymentStatus ?? 'pending')),
          _paymentRow('Subtotal', 'Rp ${_fmt(_order.subtotal ?? _order.totalPrice)}'),
          _paymentRow('Ongkir', 'Rp ${_fmt(_order.deliveryFee ?? 0)}'),
          if ((_order.discountAmount ?? 0) > 0)
            _paymentRow('Diskon', '- Rp ${_fmt(_order.discountAmount!)}'),
          const Divider(height: 16, color: AppColors.cardBorder),
          _paymentRow('Total', 'Rp ${_fmt(_order.totalPrice)}', isBold: true),
        ],
      ),
    );
  }

  Widget _buildPaymentInstructions() {
    if (_order.paymentMethod == 'qris') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
        child: Column(
          children: [
            const Text('Silakan Lakukan Pembayaran QRIS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Buka aplikasi e-wallet Anda dan scan QR Code.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary), textAlign: TextAlign.center),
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
          ],
        ),
      );
    } else if (_order.paymentMethod == 'bank_transfer') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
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
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder, width: 0.5)),
      child: const Column(
        children: [
          Text('Cash on Delivery (COD)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('Siapkan uang tunai pas saat pesanan tiba.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _paymentRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w400,
              color: isBold ? AppColors.textPrimary : AppColors.textSecondary)),
          Text(value, style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: isBold ? AppColors.primary : AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildActions() {
    final canCancel = _order.status == 'pending' || _order.status == 'awaiting_payment';

    return Column(
      children: [
        if (canCancel)
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _cancelling ? null : _cancelOrder,
              icon: _cancelling
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.cancel_outlined),
              label: Text(_cancelling ? 'Membatalkan...' : 'Batalkan Pesanan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        if (canCancel) const SizedBox(height: 10),
        
        if (_order.status == 'delivered' || _order.status == 'completed') ...[
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReviewScreen(order: _order)),
                );
                if (result == true) {
                  // Optionally could refresh order state if needed, but for now just go back to list
                  Navigator.pop(context, true); 
                }
              },
              icon: const Icon(Icons.star_outline),
              label: const Text('Beri Ulasan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Kembali'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.cardBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ],
    );
  }

  // Helpers
  String _statusLabel(String status) {
    switch (status) {
      case 'pending': return 'Menunggu Pembayaran';
      case 'awaiting_payment': return 'Menunggu Pembayaran';
      case 'paid': return 'Pembayaran Diterima';
      case 'processing': return 'Sedang Diproses';
      case 'shipped': return 'Sedang Dikirim';
      case 'delivered': return 'Pesanan Diterima';
      case 'completed': return 'Pesanan Selesai';
      case 'cancelled': return 'Pesanan Dibatalkan';
      default: return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending': case 'awaiting_payment': return AppColors.warning;
      case 'paid': case 'processing': return AppColors.info;
      case 'shipped': return AppColors.shippedFg;
      case 'delivered': case 'completed': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.textSecondary;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'pending': case 'awaiting_payment': return Icons.hourglass_empty;
      case 'paid': return Icons.payment;
      case 'processing': return Icons.inventory_2_outlined;
      case 'shipped': return Icons.local_shipping;
      case 'delivered': case 'completed': return Icons.check_circle_outline;
      case 'cancelled': return Icons.cancel_outlined;
      default: return Icons.receipt_long;
    }
  }

  String _paymentStatusLabel(String status) {
    switch (status) {
      case 'pending': return 'Belum Dibayar';
      case 'paid': return 'Sudah Dibayar';
      case 'expired': return 'Kadaluarsa';
      case 'refunded': return 'Dikembalikan';
      default: return status;
    }
  }

  Widget _statusBadge(String status) {
    Color bg, fg;
    String label;
    switch (status) {
      case 'pending': case 'awaiting_payment':
        bg = AppColors.pendingBg; fg = AppColors.pendingFg; label = 'Menunggu'; break;
      case 'processing':
        bg = AppColors.processingBg; fg = AppColors.processingFg; label = 'Diproses'; break;
      case 'shipped':
        bg = AppColors.shippedBg; fg = AppColors.shippedFg; label = 'Dikirim'; break;
      case 'completed': case 'delivered':
        bg = AppColors.doneBg; fg = AppColors.doneFg; label = 'Selesai'; break;
      case 'cancelled':
        bg = const Color(0xFFFFE0E0); fg = AppColors.error; label = 'Dibatalkan'; break;
      default:
        bg = AppColors.pendingBg; fg = AppColors.pendingFg; label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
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
