import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class ChapterReaderScreen extends StatefulWidget {
  final int novelId;
  final int chapterId;
  const ChapterReaderScreen({super.key, required this.novelId, required this.chapterId});

  @override
  State<ChapterReaderScreen> createState() => _ChapterReaderScreenState();
}

class _ChapterReaderScreenState extends State<ChapterReaderScreen> {
  Map<String, dynamic>? _chapter;
  List<dynamic> _allChapters = [];
  List<dynamic> _comments = [];
  bool _isLoading = true;
  bool _isLoadingComments = false;
  double _fontSize = 16.0;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _commentController = TextEditingController();

  // Variables to hold the current active IDs (useful for next/prev navigation)
  late int _currentChapterId;

  @override
  void initState() {
    super.initState();
    _currentChapterId = widget.chapterId;
    _loadChapterData(_currentChapterId);
  }

  @override
  void dispose() {
    _syncReadingProgressDirectly(); // Sync one last time on close
    _scrollController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadChapterData(int chapterId) async {
    setState(() => _isLoading = true);
    // Fetch current chapter content
    final res = await ApiService.get('/novels/${widget.novelId}/chapters/$chapterId');
    // Fetch all chapters to determine next/prev
    final listRes = await ApiService.get('/novels/${widget.novelId}/chapters');

    if (res['success'] == true) {
      _chapter = res['data'];
      _currentChapterId = chapterId;
    }
    if (listRes['success'] == true) {
      _allChapters = listRes['data']['chapters'] ?? [];
    }

    _fetchComments(chapterId);
    _setupScrollListener();
    _loadInitialReadingProgress(chapterId);

    setState(() => _isLoading = false);
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (!_scrollController.hasClients) return;
      // Debounced sync or simple periodic sync could go here.
      // We will sync when user stops scrolling, or just on exit.
    });
  }

  Future<void> _loadInitialReadingProgress(int chapterId) async {
    if (!ApiService.isAuthenticated) return;
    final res = await ApiService.get('/reading-progress/${widget.novelId}');
    if (res['success'] == true) {
      final list = res['data'] as List<dynamic>? ?? [];
      final record = list.firstWhere(
        (element) => element['chapter_id'] == chapterId,
        orElse: () => null,
      );
      if (record != null && _scrollController.hasClients) {
        final double percent = double.tryParse(record['scroll_percent'].toString()) ?? 0.0;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            final maxScroll = _scrollController.position.maxScrollExtent;
            _scrollController.jumpTo(maxScroll * (percent / 100.0));
          }
        });
      }
    }
  }

  Future<void> _syncReadingProgressDirectly() async {
    if (!ApiService.isAuthenticated || !_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    final currentScroll = _scrollController.position.pixels;
    final double rawPercent = (currentScroll / maxScroll) * 100.0;
    final int percent = rawPercent.clamp(0, 100).toInt();

    // Call API silently
    await ApiService.post('/reading-progress', {
      'chapter_id': _currentChapterId,
      'scroll_percent': percent,
    });
  }

  Future<void> _fetchComments(int chapterId) async {
    setState(() => _isLoadingComments = true);
    final res = await ApiService.get('/chapters/$chapterId/comments');
    if (res['success'] == true) {
      setState(() {
        _comments = res['data'] ?? [];
      });
    }
    setState(() => _isLoadingComments = false);
  }

  Future<void> _submitComment() async {
    if (_commentController.text.trim().isEmpty) return;
    final commentText = _commentController.text.trim();
    _commentController.clear();
    FocusScope.of(context).unfocus();

    final res = await ApiService.post('/chapters/$_currentChapterId/comments', {
      'content': commentText,
    });

    if (res['success'] == true) {
      _fetchComments(_currentChapterId);
    }
  }

  int? _getNextChapterId() {
    final idx = _allChapters.indexWhere((c) => c['id'] == _currentChapterId);
    if (idx != -1 && idx < _allChapters.length - 1) {
      return _allChapters[idx + 1]['id'];
    }
    return null;
  }

  int? _getPrevChapterId() {
    final idx = _allChapters.indexWhere((c) => c['id'] == _currentChapterId);
    if (idx > 0) {
      return _allChapters[idx - 1]['id'];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))),
      );
    }

    if (_chapter == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(child: Text('Chapter not found', style: TextStyle(color: Colors.white))),
      );
    }

    final title = _chapter!['title'] ?? 'Chapter';
    final content = _chapter!['content'] ?? '';
    final novelTitle = _chapter!['novel']?['title'] ?? 'Story';
    final nextId = _getNextChapterId();
    final prevId = _getPrevChapterId();

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      appBar: AppBar(
        backgroundColor: const Color(0xFF13131A),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              novelTitle,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.format_size, color: Colors.white),
            onPressed: () {
              setState(() {
                if (_fontSize >= 24) {
                  _fontSize = 14.0;
                } else {
                  _fontSize += 2.0;
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Reader Content
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    content.replaceAll('\\n', '\n'),
                    style: TextStyle(
                      color: const Color(0xFFE5E7EB),
                      fontSize: _fontSize,
                      height: 1.8,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 48),
                  const Divider(color: Color(0xFF2E2E3E)),
                  const SizedBox(height: 24),

                  // Next / Prev Navigation Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      prevId != null
                          ? ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E1E28),
                                side: const BorderSide(color: Color(0xFF2E2E3E)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                _syncReadingProgressDirectly();
                                _loadChapterData(prevId);
                              },
                              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 16),
                              label: const Text('Previous', style: TextStyle(color: Colors.white)),
                            )
                          : const SizedBox.shrink(),
                      nextId != null
                          ? ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B5CF6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                _syncReadingProgressDirectly();
                                _loadChapterData(nextId);
                              },
                              label: const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                              icon: const Text('Next Chapter', style: TextStyle(color: Colors.white)),
                            )
                          : const SizedBox.shrink(),
                    ],
                  ),
                  const SizedBox(height: 40),
                  const Divider(color: Color(0xFF2E2E3E)),
                  const SizedBox(height: 24),

                  // Comments section header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Discussion (${_comments.length})',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Comments list
                  _isLoadingComments
                      ? const Center(child: CircularProgressIndicator())
                      : _comments.isEmpty
                          ? const Text(
                              'No comments yet. Start the conversation!',
                              style: TextStyle(color: Colors.grey, fontSize: 13),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _comments.length,
                              itemBuilder: (context, index) {
                                final comment = _comments[index];
                                final cUser = comment['user'] ?? {};
                                final name = cUser['name'] ?? 'Reader';
                                final avatar = cUser['avatar'] ?? '';
                                final text = comment['content'] ?? '';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1E28),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFF2E2E3E)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      avatar.toString().startsWith('http')
                                          ? CircleAvatar(radius: 14, backgroundImage: NetworkImage(avatar))
                                          : const CircleAvatar(radius: 14, backgroundColor: Color(0xFF8B5CF6), child: Icon(Icons.person, size: 14, color: Colors.white)),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                            const SizedBox(height: 4),
                                            Text(text, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Write Comment input bar at bottom
          if (ApiService.isAuthenticated)
            Container(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20, top: 12),
              decoration: const BoxDecoration(
                color: Color(0xFF13131A),
                border: Border(top: BorderSide(color: Color(0xFF2E2E3E))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Add to the discussion...',
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                        filled: true,
                        fillColor: const Color(0xFF1E1E28),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: Color(0xFF2E2E3E)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: Color(0xFF8B5CF6)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF8B5CF6),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: _submitComment,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
