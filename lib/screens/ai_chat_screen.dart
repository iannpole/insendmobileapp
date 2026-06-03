import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/constants.dart';
import '../models/ai_message.dart';
import '../models/product.dart';
import '../models/recipe.dart';
import '../services/ai_service.dart';
import '../widgets/ai_recipe_card.dart';
import 'recipe_detail_screen.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/product_service.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final AiService _aiService = AiService();
  final TextEditingController _messageCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final ImagePicker _picker = ImagePicker();

  final List<AiMessage> _messages = [];
  bool _sending = false;
  String? _conversationId;
  dynamic _pickedImage; // dart:io File on mobile, XFile on web (unused)

  final _suggestions = [
    {'icon': '🍳', 'text': 'Ide sarapan 10 menit'},
    {'icon': '📸', 'text': 'Resep dari foto kulkas'},
    {'icon': '🥗', 'text': 'Menu sehat rendah kalori'},
  ];

  @override
  void initState() {
    super.initState();
    // Add welcome message
    _messages.add(AiMessage(
      role: 'assistant',
      content: 'Halo! Saya Insend AI, asisten dapur pribadimu. Bingung mau masak apa hari ini? Ceritakan bahan yang ada di kulkasmu atau kirim foto, saya bantu buatkan resep spesial untukmu!',
    ));
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty && _pickedImage == null) return;

    setState(() {
      _messages.add(AiMessage(
        role: 'user',
        content: text.trim(),
        imageUrl: _pickedImage?.path,
      ));
      _sending = true;
    });
    _messageCtrl.clear();
    _scrollToBottom();

    try {
      final response = await _aiService.chat(
        text.trim(),
        imageFile: _pickedImage,
        conversationId: _conversationId,
      );

      final reply = response['data'] ?? response;
      _conversationId = reply['conversation_id'] ?? _conversationId;

      final content = reply['message'] ?? reply['content'] ?? reply['reply'] ?? '';

      // Parse recipe cards
      final recipeCardsJson = reply['recipe_cards'] ?? reply['recipes'] ?? [];
      final recipeCards = (recipeCardsJson as List?)
              ?.map((e) => Recipe.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      // Parse product cards (direct purchase option)
      final productCardsJson = reply['products'] ?? [];
      final productCards = (productCardsJson as List?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      if (mounted) {
        setState(() {
          _messages.add(AiMessage(
            role: 'assistant',
            content: content,
            recipeCards: recipeCards,
            productCards: productCards,
          ));
          _sending = false;
          _pickedImage = null;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = 'Maaf, terjadi kesalahan. Silakan coba lagi.';
        // Handle 401 specifically
        if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
          errorMsg = 'Sesi kamu sudah habis. Silakan login kembali untuk menggunakan fitur AI.';
        }
        setState(() {
          _messages.add(AiMessage(
            role: 'assistant',
            content: errorMsg,
          ));
          _sending = false;
          _pickedImage = null;
        });
        _scrollToBottom();
      }
    }
  }

  Future<void> _pickImage() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Upload gambar hanya tersedia di aplikasi mobile'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (picked != null) {
      // XFile works on both platforms; AiService accepts dynamic
      setState(() => _pickedImage = picked);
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
            child: Stack(
              children: [
            // Background (subtle color instead of broken network image)
                Positioned.fill(
                  child: Container(
                    color: AppColors.background,
                  ),
                ),
                _buildChat(),
              ],
            ),
          ),
          if (_pickedImage != null) _buildImagePreview(),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: AppColors.accent, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    )
                  ],
                ),
                child: const Center(
                  child: Text('👨‍🍳', style: TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chef AI InSend',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textOnPrimary),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.aiGreen,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Online - Siap bantu masak',
                        style: TextStyle(fontSize: 12, color: AppColors.textOnPrimary.withValues(alpha: 0.7)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChat() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _messages.length + (_sending ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _messages.length) return _buildTypingIndicator();

        final msg = _messages[i];
        if (msg.isUser) return _buildUserBubble(msg);
        return _buildAiBubble(msg, showSuggestions: i == 0);
      },
    );
  }

  Widget _buildAiBubble(AiMessage msg, {bool showSuggestions = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(child: Text('👨‍🍳', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(msg.content,
                          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.5)),
                      if (showSuggestions) ...[
                        const SizedBox(height: 16),
                        const Text('Coba tanyakan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _suggestions
                              .map((s) => GestureDetector(
                                    onTap: () => _sendMessage(s['text']!),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(s['icon']!, style: const TextStyle(fontSize: 14)),
                                          const SizedBox(width: 8),
                                          Text(s['text']!,
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                        ],
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                // Product cards (Direct Buy)
                if (msg.productCards.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('🛒 Bahan yang Tersedia di Toko:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: msg.productCards.length,
                      itemBuilder: (context, index) {
                        final product = msg.productCards[index];
                        return Container(
                          width: 130,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorder),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 4, offset: const Offset(0, 2))
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(8),
                                    image: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                        ? DecorationImage(
                                            image: NetworkImage(product.imageUrl!),
                                            fit: BoxFit.cover,
                                            onError: (_, __) => null,
                                          )
                                        : null,
                                  ),
                                  child: (product.imageUrl == null || product.imageUrl!.isEmpty) 
                                      ? const Center(child: Icon(Icons.inventory_2_outlined, color: AppColors.textSecondary)) 
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              Text(product.unit ?? '', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text('Rp${product.price.toInt()}', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: double.infinity,
                                height: 28,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    context.read<CartProvider>().addProduct(product);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('${product.name} dimasukkan ke keranjang!'), backgroundColor: AppColors.primary, duration: const Duration(seconds: 1)),
                                    );
                                  },
                                  child: const Text('+ Beli', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                // Recipe cards
                ...msg.recipeCards.map((r) => Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: AiRecipeCard(
                        recipe: r,
                        onViewRecipe: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: r)));
                        },
                        onBuyIngredients: () async {
                          // Show loading indicator
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mencari bahan di toko...'), backgroundColor: AppColors.info, duration: Duration(seconds: 1)),
                          );

                          try {
                            final allProducts = await ProductService().getProducts();
                            final cart = context.read<CartProvider>();
                            int addedCount = 0;

                            for (String ingredient in r.ingredients) {
                              final ingredientLower = ingredient.toLowerCase();
                              // Simple matching logic
                              final matchedProduct = allProducts.where((p) => 
                                ingredientLower.contains(p.name.toLowerCase()) || 
                                p.name.toLowerCase().contains(ingredientLower)
                              ).firstOrNull;

                              if (matchedProduct != null) {
                                cart.addProduct(matchedProduct);
                                addedCount++;
                              }
                            }

                            if (mounted) {
                              if (addedCount > 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('$addedCount bahan berhasil dimasukkan ke keranjang!'), backgroundColor: AppColors.primary),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Maaf, bahan belum tersedia di toko saat ini.'), backgroundColor: AppColors.warning),
                                );
                              }
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Gagal mencari bahan.'), backgroundColor: AppColors.error),
                              );
                            }
                          }
                        },
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBubble(AiMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (msg.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      width: 200,
                      height: 150,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 5, offset: const Offset(0, 2))
                        ],
                      ),
                      child: kIsWeb
                          ? Container(
                              color: AppColors.background,
                              child: const Center(child: Icon(Icons.image, size: 48, color: AppColors.textSecondary)),
                            )
                          : Image.file(
                              File(msg.imageUrl!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: AppColors.background,
                                child: const Center(child: Icon(Icons.broken_image, color: AppColors.textSecondary)),
                              ),
                            ),
                    ),
                  ),
                if (msg.content.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(msg.content,
                        style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.5)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Center(child: Text('👨‍🍳', style: TextStyle(fontSize: 18))),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Padding(
                  padding: EdgeInsets.only(left: i > 0 ? 6 : 0),
                  child: _DotAnimation(delay: i * 200),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: kIsWeb
                ? Container(
                    width: 60, height: 60,
                    color: AppColors.background,
                    child: const Icon(Icons.image, color: AppColors.textSecondary),
                  )
                : Image.file(
                    File(_pickedImage?.path ?? ''),
                    width: 60, height: 60, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60, height: 60, color: AppColors.background,
                      child: const Icon(Icons.image),
                    ),
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Foto siap dikirim',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                Text('AI akan mendeteksi bahan di foto', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _pickedImage = null),
            icon: const Icon(Icons.close, color: AppColors.textSecondary),
            style: IconButton.styleFrom(backgroundColor: AppColors.background),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      child: Row(
        children: [
          // Image button
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Icon(Icons.add_a_photo_outlined,
                  size: 20, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          // Text field
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.5)),
              ),
              child: Center(
                child: TextField(
                  controller: _messageCtrl,
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: 'Tanya resep masakan...',
                    hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  onSubmitted: (v) => _sendMessage(v),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Send button
          GestureDetector(
            onTap: () => _sendMessage(_messageCtrl.text),
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
              ),
              child: const Icon(Icons.send_rounded, size: 20, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _DotAnimation extends StatefulWidget {
  final int delay;
  const _DotAnimation({required this.delay});

  @override
  State<_DotAnimation> createState() => _DotAnimationState();
}

class _DotAnimationState extends State<_DotAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _anim = Tween(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

