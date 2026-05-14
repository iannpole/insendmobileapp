import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/constants.dart';
import '../models/ai_message.dart';
import '../models/recipe.dart';
import '../services/ai_service.dart';
import '../widgets/ai_recipe_card.dart';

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
  File? _pickedImage;

  final _suggestions = ['Ide sarapan cepat', 'Masak dari foto', 'Resep 2 porsi'];

  @override
  void initState() {
    super.initState();
    // Add welcome message
    _messages.add(AiMessage(
      role: 'assistant',
      content: 'Halo! Saya Insend AI.Bingung mau masak apa hari ini???, ceritakan bahan yang ada di kulkasmu atau upload foto, saya bantu buatkan resepnya!',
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
      final recipeCardsJson = reply['recipe_cards'] ?? reply['recipes'] ?? [];
      final recipeCards = (recipeCardsJson as List?)
              ?.map((e) => Recipe.fromJson(e))
              .toList() ??
          [];

      if (mounted) {
        setState(() {
          _messages.add(AiMessage(
            role: 'assistant',
            content: content,
            recipeCards: recipeCards,
          ));
          _sending = false;
          _pickedImage = null;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(AiMessage(
            role: 'assistant',
            content: 'Maaf, terjadi kesalahan. Silakan coba lagi.',
          ));
          _sending = false;
          _pickedImage = null;
        });
        _scrollToBottom();
      }
    }
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildChat()),
          if (_pickedImage != null) _buildImagePreview(),
          _buildInputBar(),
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
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                 Container(
                    width: 40, // Diperbesar dari 10 agar pas untuk logo
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white, // Warna background di dalam lingkaran (opsional)
                      border: Border.all(
                        color: AppColors.aiGreen, // Warna garis tepi (border)
                        width: 2.5, // Ketebalan border
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('Insend AI',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary)),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Text(
                  'Tanya resep, upload foto bahan, dapatkan ide masak',
                  style: TextStyle(fontSize: 11, color: AppColors.textOnPrimary.withValues(alpha: 0.5)),
                ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: Center(
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.aiGreen, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(14),
                      bottomLeft: Radius.circular(14),
                      bottomRight: Radius.circular(14),
                    ),
                    border: Border.all(color: AppColors.cardBorder, width: 0.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(msg.content,
                          style: const TextStyle(fontSize: 12.5, color: AppColors.textPrimary, height: 1.5)),
                      if (showSuggestions) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _suggestions
                              .map((s) => GestureDetector(
                                    onTap: () => _sendMessage(s),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppColors.aiBubbleBg,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: AppColors.aiChipBorder, width: 0.5),
                                      ),
                                      child: Text(s,
                                          style: const TextStyle(fontSize: 10, color: AppColors.aiBubbleFg)),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                // Recipe cards
                ...msg.recipeCards.map((r) => AiRecipeCard(recipe: r)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBubble(AiMessage msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (msg.imageUrl != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    width: 140,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: FileImage(File(msg.imageUrl!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                if (msg.content.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(14),
                        topRight: Radius.circular(14),
                        bottomLeft: Radius.circular(14),
                      ),
                    ),
                    child: Text(msg.content,
                        style: const TextStyle(fontSize: 12.5, color: AppColors.textOnPrimary, height: 1.5)),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
            ),
            child: Center(
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.aiGreen, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(14),
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
              border: Border.all(color: AppColors.cardBorder, width: 0.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                3,
                (i) => Padding(
                  padding: EdgeInsets.only(left: i > 0 ? 4 : 0),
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
      color: AppColors.primary.withValues(alpha: 0.05),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(_pickedImage!, width: 50, height: 50, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Foto siap dikirim',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
          GestureDetector(
            onTap: () => setState(() => _pickedImage = null),
            child: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(14, 10, 14, MediaQuery.of(context).padding.bottom + 10),
      child: Row(
        children: [
          // Image button
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
              ),
              child: Icon(Icons.camera_alt_outlined,
                  size: 18, color: AppColors.textOnPrimary.withValues(alpha: 0.6)),
            ),
          ),
          const SizedBox(width: 8),
          // Text field
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _messageCtrl,
                style: const TextStyle(fontSize: 13, color: AppColors.textOnPrimary),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Ketik pesan atau upload foto…',
                  hintStyle: TextStyle(fontSize: 12, color: AppColors.textOnPrimary.withValues(alpha: 0.4)),
                ),
                onSubmitted: (v) => _sendMessage(v),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Send button
          GestureDetector(
            onTap: () => _sendMessage(_messageCtrl.text),
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent,
              ),
              child: const Icon(Icons.send_rounded, size: 18, color: AppColors.primary),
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
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
