import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants.dart';
import '../models/blog_post.dart';
import '../services/blog_service.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({super.key});

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  final BlogService _service = BlogService();
  List<BlogPost> _posts = [];
  BlogPost? _selectedPost;
  bool _loading = true;
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
    _loadSidebar();
  }

  Future<void> _load([String? category]) async {
    setState(() => _loading = true);
    try {
      final posts = await _service.getPosts(category: category);
      if (mounted) setState(() { _posts = posts; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _posts = []; _loading = false; });
    }
  }

  Future<void> _loadSidebar() async {
    try {
      final data = await _service.getSidebar();
      if (mounted && data['categories'] is List) {
        setState(() {
          _categories = (data['categories'] as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _openDetail(String idOrSlug) async {
    setState(() => _loading = true);
    try {
      final post = await _service.getPost(idOrSlug);
      if (mounted) setState(() { _selectedPost = post; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _getImageUrl(String? img) {
    if (img == null || img.isEmpty) return '';
    if (img.startsWith('http')) return img;
    final storageBase = ApiConstants.baseUrl.replaceAll('/api', '');
    return '$storageBase/storage/$img';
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
                : _selectedPost != null
                    ? _buildDetail()
                    : _buildList(),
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
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (_selectedPost != null)
                    GestureDetector(
                      onTap: () => setState(() => _selectedPost = null),
                      child: const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: Icon(Icons.arrow_back_ios, size: 18, color: AppColors.textOnPrimary),
                      ),
                    ),
                  Text(
                    _selectedPost != null ? 'Artikel' : 'inSend Blog 📝',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textOnPrimary),
                  ),
                ],
              ),
              if (_selectedPost == null && _categories.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _catChip('Semua', null),
                      ..._categories.map((c) => _catChip(
                        '${c['name']} (${c['count']})',
                        c['name'],
                      )),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _catChip(String label, String? category) {
    return GestureDetector(
      onTap: () => _load(category),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textOnPrimary),
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_posts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('📝', style: TextStyle(fontSize: 48)),
            SizedBox(height: 12),
            Text('Belum ada artikel saat ini.', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final post = _posts[i];
        final imgUrl = _getImageUrl(post.image);

        return GestureDetector(
          onTap: () => _openDetail(post.slug ?? post.id),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder, width: 0.5),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: imgUrl.isNotEmpty
                        ? CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover, errorWidget: (_, __, ___) => _imgPlaceholder())
                        : _imgPlaceholder(),
                  ),
                ),
                // Category badge
                if (post.category != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                      child: Text(post.category!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📅 ${post.displayDate}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(post.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(post.excerpt ?? 'Baca selengkapnya...', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      const Text('Baca Selengkapnya →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetail() {
    final post = _selectedPost!;
    final imgUrl = _getImageUrl(post.image);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero image
          if (imgUrl.isNotEmpty)
            SizedBox(
              height: 220,
              width: double.infinity,
              child: CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover, errorWidget: (_, __, ___) => _imgPlaceholder()),
            ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (post.category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
                    child: Text(post.category!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                Text(post.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.3)),
                const SizedBox(height: 8),
                Text('📅 ${post.displayDate} • Admin', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Divider(height: 32),
                // Content
                Text(
                  post.content ?? 'Konten tidak tersedia.',
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary, height: 1.8),
                ),
                // Tags
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: post.tags.map((tag) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                      child: Text('#$tag', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                    )).toList(),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => setState(() => _selectedPost = null),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.background,
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('← Kembali ke Daftar Blog', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() {
    return Container(
      color: AppColors.background,
      child: const Center(child: Text('📝', style: TextStyle(fontSize: 40))),
    );
  }
}
