import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../novel_detail_screen.dart';

class BookmarksTab extends StatefulWidget {
  const BookmarksTab({super.key});

  @override
  State<BookmarksTab> createState() => _BookmarksTabState();
}

class _BookmarksTabState extends State<BookmarksTab> {
  List<dynamic> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookmarks();
  }

  Future<void> _fetchBookmarks() async {
    if (!ApiService.isAuthenticated) {
      setState(() {
        _bookmarks = [];
        _isLoading = false;
      });
      return;
    }
    setState(() => _isLoading = true);
    final res = await ApiService.get('/bookmarks');
    if (res['success'] == true) {
      setState(() {
        _bookmarks = res['data'] ?? [];
      });
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!ApiService.isAuthenticated) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(
          child: Text(
            'Please login to view your bookmarks',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      body: RefreshIndicator(
        onRefresh: _fetchBookmarks,
        color: const Color(0xFF8B5CF6),
        backgroundColor: const Color(0xFF1E1E28),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Library',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
                      ),
                    )
                  : _bookmarks.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 80.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.bookmark_border, size: 64, color: Colors.grey.withOpacity(0.5)),
                                const SizedBox(height: 16),
                                const Text(
                                  'Your library is empty',
                                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Bookmarked novels will appear here',
                                  style: TextStyle(color: Colors.grey, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.65,
                          ),
                          itemCount: _bookmarks.length,
                          itemBuilder: (context, index) {
                            final bookmark = _bookmarks[index];
                            final novel = bookmark['novel'];
                            if (novel == null) return const SizedBox.shrink();
                            return _buildGridItem(novel);
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem(dynamic novel) {
    final coverImage = novel['cover_image'] ?? '';
    final title = novel['title'] ?? 'Untitled';
    final genre = novel['genre'] ?? 'fantasy';
    final status = novel['status'] ?? 'ongoing';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => NovelDetailScreen(novelId: novel['id']),
          ),
        ).then((_) => _fetchBookmarks()); // Refresh when coming back
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E28),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E3E)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover
              Expanded(
                child: coverImage.startsWith('http')
                    ? Image.network(
                        coverImage,
                        fit: BoxFit.cover,
                        errorBuilder: (c, o, s) => Container(
                          color: const Color(0xFF2E2E3E),
                          child: const Icon(Icons.book, color: Colors.grey, size: 48),
                        ),
                      )
                    : Container(
                        color: const Color(0xFF2E2E3E),
                        child: const Icon(Icons.book, color: Colors.grey, size: 48),
                      ),
              ),
              // Text Content
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          genre.toString().toUpperCase().replaceAll('_', ' '),
                          style: const TextStyle(
                            color: Color(0xFF8B5CF6),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: status == 'completed'
                                ? Colors.green.withOpacity(0.15)
                                : Colors.blue.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status.toString().toUpperCase(),
                            style: TextStyle(
                              color: status == 'completed' ? Colors.green : Colors.blue,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
