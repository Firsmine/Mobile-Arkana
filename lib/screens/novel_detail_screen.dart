import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import 'chapter_reader_screen.dart';
import 'world_detail_screen.dart';

class NovelDetailScreen extends StatefulWidget {
  final int novelId;
  const NovelDetailScreen({super.key, required this.novelId});

  @override
  State<NovelDetailScreen> createState() => _NovelDetailScreenState();
}

class _NovelDetailScreenState extends State<NovelDetailScreen> {
  Map<String, dynamic>? _novel;
  List<dynamic> _chapters = [];
  List<dynamic> _reviews = [];
  double _avgRating = 0.0;
  bool _isBookmarked = false;
  bool _isLoading = true;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchNovelDetail();
    _checkBookmarkStatus();
    _fetchReviews();
  }

  Future<void> _fetchNovelDetail() async {
    setState(() => _isLoading = true);
    final res = await ApiService.get('/novels/${widget.novelId}');
    if (res['success'] == true) {
      setState(() {
        _novel = res['data'];
        _chapters = res['data']['chapters'] ?? [];
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _checkBookmarkStatus() async {
    if (!ApiService.isAuthenticated) return;
    final res = await ApiService.get('/bookmarks');
    if (res['success'] == true) {
      final list = res['data'] as List<dynamic>? ?? [];
      final exists = list.any((item) => item['novel_id'] == widget.novelId);
      setState(() {
        _isBookmarked = exists;
      });
    }
  }

  Future<void> _fetchReviews() async {
    final res = await ApiService.get('/novels/${widget.novelId}/reviews');
    if (res['success'] == true) {
      setState(() {
        _reviews = res['data']['reviews'] ?? [];
        _avgRating = double.tryParse(res['data']['avg_rating'].toString()) ?? 0.0;
      });
    }
  }

  Future<void> _toggleBookmark() async {
    if (!ApiService.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to bookmark this novel')),
      );
      return;
    }
    setState(() => _isActionLoading = true);
    final res = await ApiService.post('/bookmarks', {'novel_id': widget.novelId});
    if (res['success'] == true) {
      setState(() {
        _isBookmarked = res['bookmarked'] ?? !_isBookmarked;
      });
    }
    setState(() => _isActionLoading = false);
  }

  void _showAddReviewDialog() {
    int rating = 5;
    final bodyController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Submit Review', style: TextStyle(color: Colors.white)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starVal = index + 1;
                      return IconButton(
                        icon: Icon(
                          starVal <= rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: () {
                          setDialogState(() => rating = starVal);
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bodyController,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Share your thoughts about this story...',
                      hintStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF2E2E3E))),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B5CF6))),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
                  onPressed: () async {
                    final res = await ApiService.post('/novels/${widget.novelId}/reviews', {
                      'rating': rating,
                      'body': bodyController.text.trim(),
                    });
                    if (res['success'] == true && mounted) {
                      Navigator.pop(context);
                      _fetchReviews();
                    }
                  },
                  child: const Text('Submit'),
                )
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
      );
    }

    if (_novel == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(child: Text('Story not found', style: TextStyle(color: Colors.white))),
      );
    }

    final coverImage = _novel!['cover_image'] ?? '';
    final title = _novel!['title'] ?? 'Untitled';
    final author = _novel!['author']?['name'] ?? 'Unknown Author';
    final synopsis = _novel!['synopsis'] ?? 'No synopsis available.';
    final genre = _novel!['genre'] ?? 'fantasy';
    final status = _novel!['status'] ?? 'ongoing';
    final worldId = _novel!['world_id'];
    final worldName = _novel!['world']?['name'];

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      body: CustomScrollView(
        slivers: [
          // Header Cover backdrop
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: const Color(0xFF13131A),
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: _isActionLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border, color: const Color(0xFF8B5CF6)),
                onPressed: _toggleBookmark,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  coverImage.toString().startsWith('http')
                      ? Image.network(coverImage, fit: BoxFit.cover)
                      : Container(color: const Color(0xFF2E2E3E)),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, const Color(0xFF0F0F15)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Novel Meta Details
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
                        ),
                        child: Text(
                          genre.toString().toUpperCase().replaceAll('_', ' '),
                          style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.toString().toUpperCase(),
                          style: const TextStyle(color: Colors.blue, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'by $author',
                    style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                  ),
                  const SizedBox(height: 12),

                  // Rating row
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        _avgRating.toStringAsFixed(1),
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${_reviews.length} reviews)',
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Linked Worldbuilding Banner
                  if (worldId != null && worldName != null) ...[
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => WorldDetailScreen(worldId: worldId)),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E28),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFEC4899).withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.language, color: Color(0xFFEC4899)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Explore World Wiki',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                  Text(
                                    'Discover factions, characters, and history of $worldName',
                                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  const Text(
                    'Synopsis',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    synopsis,
                    style: const TextStyle(color: Color(0xFF9CA3AF), height: 1.5, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFF2E2E3E)),
                  const SizedBox(height: 16),

                  // Chapters List Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Chapters (${_chapters.length})',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Chapters list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final chapter = _chapters[index];
                final chTitle = chapter['title'] ?? 'Chapter';
                final chStatus = chapter['status'] ?? 'published';
                final isDraft = chStatus == 'draft';

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E28),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDraft ? Colors.amber.withOpacity(0.3) : const Color(0xFF2E2E3E)),
                  ),
                  child: ListTile(
                    title: Text(chTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                    trailing: isDraft
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                            child: const Text('DRAFT', style: TextStyle(color: Colors.amber, fontSize: 8, fontWeight: FontWeight.bold)),
                          )
                        : const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChapterReaderScreen(
                            novelId: widget.novelId,
                            chapterId: chapter['id'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              childCount: _chapters.length,
            ),
          ),

          // Reviews Section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 40.0, bottom: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Reader Reviews',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  if (ApiService.isAuthenticated)
                    TextButton.icon(
                      onPressed: _showAddReviewDialog,
                      icon: const Icon(Icons.rate_review, size: 16, color: Color(0xFFEC4899)),
                      label: const Text('Write Review', style: TextStyle(color: Color(0xFFEC4899))),
                    ),
                ],
              ),
            ),
          ),

          // Reviews List
          _reviews.isEmpty
              ? const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text('No reviews yet. Be the first to review!', style: TextStyle(color: Colors.grey)),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final review = _reviews[index];
                      final name = review['user']?['name'] ?? 'Reader';
                      final avatar = review['user']?['avatar'] ?? '';
                      final rating = review['rating'] ?? 5;
                      final body = review['body'] ?? '';

                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E28),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF2E2E3E)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                avatar.toString().startsWith('http')
                                    ? CircleAvatar(radius: 18, backgroundImage: NetworkImage(avatar))
                                    : const CircleAvatar(radius: 18, backgroundColor: Color(0xFF8B5CF6), child: Icon(Icons.person, size: 18, color: Colors.white)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                      Row(
                                        children: List.generate(5, (starIdx) {
                                          return Icon(
                                            starIdx < rating ? Icons.star : Icons.star_border,
                                            color: Colors.amber,
                                            size: 12,
                                          );
                                        }),
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                            if (body.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Text(body, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12, height: 1.4)),
                            ]
                          ],
                        ),
                      );
                    },
                    childCount: _reviews.length,
                  ),
                ),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }
}
