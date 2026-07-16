import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../novel_detail_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _searchController = TextEditingController();
  List<dynamic> _trendingNovels = [];
  List<dynamic> _exploreNovels = [];
  List<dynamic> _feedNovels = [];
  bool _isLoadingTrending = true;
  bool _isLoadingExplore = true;
  bool _isLoadingFeed = true;
  String _selectedGenre = 'all';

  final List<Map<String, String>> _genres = [
    {'name': 'All Genres', 'slug': 'all'},
    {'name': 'Fantasy', 'slug': 'fantasy'},
    {'name': 'Dark Fantasy', 'slug': 'dark_fantasy'},
    {'name': 'Isekai', 'slug': 'isekai'},
    {'name': 'Adventure', 'slug': 'adventure'},
    {'name': 'Romance', 'slug': 'romance_fantasy'},
    {'name': 'Mythology', 'slug': 'mythology'},
    {'name': 'Sci-Fi', 'slug': 'sci_fantasy'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchTrending();
    _fetchExplore();
    _fetchFeed();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchTrending() async {
    setState(() => _isLoadingTrending = true);
    final res = await ApiService.get('/trending');
    if (res['success'] == true) {
      setState(() {
        _trendingNovels = res['data'];
      });
    }
    setState(() => _isLoadingTrending = false);
  }

  Future<void> _fetchExplore({String? query, String? genre}) async {
    setState(() => _isLoadingExplore = true);
    String path = '/novels?status=published';
    if (query != null && query.isNotEmpty) {
      path += '&q=${Uri.encodeComponent(query)}';
    }
    if (genre != null && genre != 'all') {
      path += '&genre=$genre';
    }
    final res = await ApiService.get(path);
    if (res['success'] == true) {
      setState(() {
        // Handle pagination data
        _exploreNovels = res['data']['data'] ?? [];
      });
    }
    setState(() => _isLoadingExplore = false);
  }

  Future<void> _fetchFeed() async {
    if (!ApiService.isAuthenticated) {
      setState(() => _isLoadingFeed = false);
      return;
    }
    setState(() => _isLoadingFeed = true);
    final res = await ApiService.get('/feed');
    if (res['success'] == true) {
      setState(() {
        _feedNovels = res['data']['data'] ?? [];
      });
    }
    setState(() => _isLoadingFeed = false);
  }

  void _onSearch(String val) {
    _fetchExplore(query: val, genre: _selectedGenre);
  }

  void _onGenreSelected(String slug) {
    setState(() => _selectedGenre = slug);
    _fetchExplore(query: _searchController.text, genre: slug);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            _fetchTrending(),
            _fetchExplore(query: _searchController.text, genre: _selectedGenre),
            _fetchFeed(),
          ]);
        },
        color: const Color(0xFF8B5CF6),
        backgroundColor: const Color(0xFF1E1E28),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome header
              const Text(
                'Discover stories',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Search Bar
              TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search novels or authors...',
                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                  prefixIcon: const Icon(Icons.search, color: Color(0xFF8B5CF6)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF1E1E28),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF2E2E3E)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
                  ),
                ),
                onChanged: (val) => setState(() {}),
                onSubmitted: _onSearch,
              ),
              const SizedBox(height: 24),

              // Trending Section
              const Text(
                '🔥 Trending Now',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              _isLoadingTrending
                  ? _buildShimmerTrendingList()
                  : _trendingNovels.isEmpty
                      ? const Text('No trending novels yet', style: TextStyle(color: Colors.grey))
                      : SizedBox(
                          height: 220,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _trendingNovels.length,
                            itemBuilder: (context, index) {
                              final novel = _trendingNovels[index];
                              return _buildTrendingCard(novel);
                            },
                          ),
                        ),
              const SizedBox(height: 24),

              // Genre Filter Horizontal Chips
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _genres.length,
                  itemBuilder: (context, index) {
                    final genre = _genres[index];
                    final isSelected = _selectedGenre == genre['slug'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(genre['name']!),
                        selected: isSelected,
                        onSelected: (_) => _onGenreSelected(genre['slug']!),
                        selectedColor: const Color(0xFF8B5CF6),
                        backgroundColor: const Color(0xFF1E1E28),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF9CA3AF),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF8B5CF6) : const Color(0xFF2E2E3E),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Explore / Search Results
              Text(
                _searchController.text.isNotEmpty ? 'Search Results' : 'Explore Novels',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              _isLoadingExplore
                  ? _buildShimmerExploreList()
                  : _exploreNovels.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.0),
                          child: Center(
                            child: Text(
                              'No novels found matching criteria',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _exploreNovels.length,
                          itemBuilder: (context, index) {
                            final novel = _exploreNovels[index];
                            return _buildExploreItem(novel);
                          },
                        ),

              // Feed Section (only if authenticated and has novels)
              if (ApiService.isAuthenticated && _feedNovels.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  '✨ From Authors You Follow',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _isLoadingFeed
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _feedNovels.length,
                        itemBuilder: (context, index) {
                          final novel = _feedNovels[index];
                          return _buildExploreItem(novel);
                        },
                      ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingCard(dynamic novel) {
    final rating = novel['reviews_avg_rating'] != null
        ? double.parse(novel['reviews_avg_rating'].toString()).toStringAsFixed(1)
        : '0.0';
    final coverImage = novel['cover_image'] ?? '';
    final title = novel['title'] ?? 'Untitled';
    final author = novel['author']?['name'] ?? 'Unknown Author';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => NovelDetailScreen(novelId: novel['id']),
          ),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1E1E28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              coverImage.startsWith('http')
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
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.1),
                      Colors.black.withOpacity(0.9),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'by $author',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 10,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          rating,
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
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

  Widget _buildExploreItem(dynamic novel) {
    final rating = novel['reviews_avg_rating'] != null
        ? double.parse(novel['reviews_avg_rating'].toString()).toStringAsFixed(1)
        : '0.0';
    final coverImage = novel['cover_image'] ?? '';
    final title = novel['title'] ?? 'Untitled';
    final author = novel['author']?['name'] ?? 'Unknown Author';
    final synopsis = novel['synopsis'] ?? '';
    final genre = novel['genre'] ?? 'fantasy';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => NovelDetailScreen(novelId: novel['id']),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E28),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E3E)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 70,
                height: 100,
                child: coverImage.startsWith('http')
                    ? Image.network(
                        coverImage,
                        fit: BoxFit.cover,
                        errorBuilder: (c, o, s) => Container(
                          color: const Color(0xFF2E2E3E),
                          child: const Icon(Icons.book, color: Colors.grey),
                        ),
                      )
                    : Container(
                        color: const Color(0xFF2E2E3E),
                        child: const Icon(Icons.book, color: Colors.grey),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.3)),
                        ),
                        child: Text(
                          genre.toString().toUpperCase().replaceAll('_', ' '),
                          style: const TextStyle(
                            color: Color(0xFF8B5CF6),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            rating,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'by $author',
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    synopsis,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerTrendingList() {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (c, i) => Container(
          width: 140,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E28),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8B5CF6)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerExploreList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (c, i) => Container(
        height: 120,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E28),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF8B5CF6)),
          ),
        ),
      ),
    );
  }
}
