import 'package:flutter/material.dart';
import '../core/constants.dart';

enum StatusType { outOfStock, notFound, orderSuccess, orderDelivered, accountCreated }

class StatusScreen extends StatefulWidget {
  final StatusType type;
  final String? customMessage;
  final VoidCallback? onAction;

  const StatusScreen({super.key, required this.type, this.customMessage, this.onAction});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _fadeAnim = Tween<double>(begin: 0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String emoji;
    String title;
    String message;
    String buttonText;
    Color color;

    switch (widget.type) {
      case StatusType.outOfStock:
        emoji = '🛒❌';
        title = 'Stok Habis';
        message = widget.customMessage ?? 'Maaf, barang yang Anda pilih saat ini sedang kosong.';
        buttonText = 'Kembali';
        color = Colors.red;
        break;
      case StatusType.notFound:
        emoji = '🔍❓';
        title = 'Tidak Ditemukan';
        message = widget.customMessage ?? 'Barang yang Anda cari tidak dapat kami temukan.';
        buttonText = 'Cari Lagi';
        color = Colors.orange;
        break;
      case StatusType.orderSuccess:
        emoji = '🎉📦';
        title = 'Pesanan Berhasil!';
        message = widget.customMessage ?? 'Terima kasih, pesanan Anda sedang kami proses.';
        buttonText = 'Lihat Pesanan';
        color = AppColors.success;
        break;
      case StatusType.orderDelivered:
        emoji = '🚚✨';
        title = 'Barang Sampai!';
        message = widget.customMessage ?? 'Pesanan Anda telah tiba. Selamat menikmati!';
        buttonText = 'Kembali ke Beranda';
        color = AppColors.success;
        break;
      case StatusType.accountCreated:
        emoji = '👤✅';
        title = 'Akun Dibuat!';
        message = widget.customMessage ?? 'Selamat datang! Akun Anda telah berhasil dibuat.';
        buttonText = 'Mulai Belanja';
        color = AppColors.primary;
        break;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnim,
                child: Text(emoji, style: const TextStyle(fontSize: 100)),
              ),
              const SizedBox(height: 32),
              FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: widget.onAction ?? () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(buttonText, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
