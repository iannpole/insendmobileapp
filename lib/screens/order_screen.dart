import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final OrderService _service = OrderService();
  List<Order> _orders = [];
  bool _loading = true;
  int _selectedTab = 0;
  final _tabs = ['Aktif', 'Selesai', 'Dibatalkan'];

  final List<Order> _demoOrders = [
    Order(
      id: '1',
      orderNumber: '#INS-20240419',
      status: 'shipped',
      items: [OrderItem(productId: '1', name: 'Wortel organik', quantity: 2, price: 8500, emoji: '🥕')],
      totalPrice: 78500,
      createdAt: '19 Apr 2024',
      trackingSteps: [
        TrackingStep(label: 'Pesanan dikonfirmasi', time: '19 Apr · 09:15', status: 'done'),
        TrackingStep(label: 'Diproses penjual', time: '19 Apr · 10:30', status: 'done'),
        TrackingStep(label: 'Dalam pengiriman', time: '19 Apr · 11:45', status: 'active'),
        TrackingStep(label: 'Diterima', time: 'Estimasi 13:00', status: 'pending'),
      ],
    ),
    Order(
      id: '2',
      orderNumber: '#INS-20240415',
      status: 'processing',
      items: [OrderItem(productId: '2', name: 'Ayam potong segar', quantity: 1, price: 45000, emoji: '🍗')],
      totalPrice: 52000,
      createdAt: '15 Apr 2024',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final orders = await _service.getOrders();
      if (mounted) {
        setState(() {
          _orders = orders.isNotEmpty ? orders : _demoOrders;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _orders = _demoOrders; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Tracking section (first order)
                        if (_orders.isNotEmpty && _orders[0].trackingSteps.isNotEmpty)
                          _buildTracking(_orders[0]),
                        // Order cards
                        ..._orders.map((o) => _buildOrderCard(o)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pesanan Saya',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary)),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => setState(() => _selectedTab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _selectedTab == i ? AppColors.accent : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _tabs[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _selectedTab == i
                                ? AppColors.accent
                                : AppColors.textOnPrimary.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTracking(Order order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pesanan ${order.orderNumber} sedang dikirim',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          ...List.generate(order.trackingSteps.length, (i) {
            final step = order.trackingSteps[i];
            final isLast = i == order.trackingSteps.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step.status == 'done'
                            ? AppColors.success
                            : step.status == 'active'
                                ? AppColors.warning
                                : AppColors.surface,
                        border: Border.all(
                          color: step.status == 'done'
                              ? AppColors.success
                              : step.status == 'active'
                                  ? AppColors.warning
                                  : AppColors.cardBorder,
                          width: 2,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 24,
                        color: step.status == 'done' ? AppColors.success : AppColors.cardBorder,
                      ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: step.status == 'pending' ? FontWeight.w400 : FontWeight.w500,
                            color: step.status == 'pending' ? AppColors.textSecondary : AppColors.textPrimary,
                          ),
                        ),
                        if (step.time != null)
                          Text(step.time!,
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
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

  Widget _buildOrderCard(Order order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 0.5),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.orderNumber,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                    if (order.createdAt != null)
                      Text(order.createdAt!,
                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                  ],
                ),
                _statusBadge(order.status),
              ],
            ),
          ),
          const Divider(height: 0.5, color: AppColors.cardBorder),
          // Items
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(child: Text(item.emoji ?? '📦', style: const TextStyle(fontSize: 18))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                          Text('${item.quantity}x · Rp ${_fmt(item.price)}',
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          // Footer
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                Text('Rp ${_fmt(order.totalPrice)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                Text(order.status == 'shipped' ? 'Lacak ›' : 'Detail ›',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.success)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg, fg;
    String label;
    switch (status) {
      case 'pending':
        bg = AppColors.pendingBg; fg = AppColors.pendingFg; label = 'Menunggu';
        break;
      case 'processing':
        bg = AppColors.processingBg; fg = AppColors.processingFg; label = 'Diproses';
        break;
      case 'shipped':
        bg = AppColors.shippedBg; fg = AppColors.shippedFg; label = 'Dikirim';
        break;
      case 'completed':
        bg = AppColors.doneBg; fg = AppColors.doneFg; label = 'Selesai';
        break;
      default:
        bg = AppColors.pendingBg; fg = AppColors.pendingFg; label = status;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500, color: fg)),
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
