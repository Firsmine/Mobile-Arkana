import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  Map<String, dynamic> _stats = {
    'total_novels': 0,
    'total_chapters': 0,
    'total_views': 0,
  };
  List<dynamic> _myNovels = [];
  List<dynamic> _worlds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
    _fetchWorlds();
  }

  Future<void> _fetchWorlds() async {
    final res = await ApiService.get('/worlds');
    if (res['success'] == true) {
      setState(() {
        _worlds = res['data'] ?? [];
      });
    }
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    final statsRes = await ApiService.get('/dashboard');
    final novelsRes = await ApiService.get('/my-novels');

    if (statsRes['success'] == true) {
      _stats = statsRes['data']['stats'] ?? _stats;
    }
    if (novelsRes['success'] == true) {
      _myNovels = novelsRes['data'] ?? [];
    }
    setState(() => _isLoading = false);
  }

  void _showCreateNovelDialog() {
    final titleController = TextEditingController();
    final synopsisController = TextEditingController();
    final coverController = TextEditingController();
    String selectedGenre = 'fantasy';
    int? selectedWorldId;
    final formKey = GlobalKey<FormState>();

    final genresList = [
      {'name': 'Fantasy', 'slug': 'fantasy'},
      {'name': 'Dark Fantasy', 'slug': 'dark_fantasy'},
      {'name': 'Isekai', 'slug': 'isekai'},
      {'name': 'Adventure', 'slug': 'adventure'},
      {'name': 'Romance Fantasy', 'slug': 'romance_fantasy'},
      {'name': 'Mythology', 'slug': 'mythology'},
      {'name': 'Sci-Fi Fantasy', 'slug': 'sci_fantasy'},
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Publish New Novel', style: TextStyle(color: Colors.white)),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Novel Title',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1E1E28),
                        value: selectedGenre,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Genre', labelStyle: TextStyle(color: Colors.grey)),
                        items: genresList.map((g) {
                          return DropdownMenuItem<String>(
                            value: g['slug'],
                            child: Text(g['name']!),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedGenre = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        dropdownColor: const Color(0xFF1E1E28),
                        value: selectedWorldId,
                        decoration: const InputDecoration(labelText: 'Link Worldbuilding (Optional)', labelStyle: TextStyle(color: Colors.grey)),
                        style: const TextStyle(color: Colors.white),
                        items: _worlds.map<DropdownMenuItem<int>>((w) {
                          return DropdownMenuItem<int>(
                            value: w['id'],
                            child: Text(w['name'] ?? ''),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setDialogState(() => selectedWorldId = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: synopsisController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Synopsis',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: coverController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Cover Image URL',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final res = await ApiService.post('/novels', {
                      'title': titleController.text.trim(),
                      'synopsis': synopsisController.text.trim(),
                      'cover_image': coverController.text.trim().isEmpty ? null : coverController.text.trim(),
                      'genre': selectedGenre,
                      'world_id': selectedWorldId,
                    });
                    if (res['success'] == true && mounted) {
                      Navigator.pop(context);
                      _fetchDashboardData();
                    }
                  },
                  child: const Text('Publish'),
                )
              ],
            );
          },
        );
      },
    );
  }

  void _showAddChapterDialog(int novelId) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final orderController = TextEditingController();
    String status = 'published';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Add New Chapter', style: TextStyle(color: Colors.white)),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: titleController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Chapter Title', labelStyle: TextStyle(color: Colors.grey)),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: orderController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Order Number (e.g. 1, 2)', labelStyle: TextStyle(color: Colors.grey)),
                        validator: (v) => int.tryParse(v ?? '') == null ? 'Enter valid number' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        dropdownColor: const Color(0xFF1E1E28),
                        value: status,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Publish Status', labelStyle: TextStyle(color: Colors.grey)),
                        items: const [
                          DropdownMenuItem(value: 'published', child: Text('Publish immediately')),
                          DropdownMenuItem(value: 'draft', child: Text('Save as draft')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => status = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: contentController,
                        maxLines: 6,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Content Body', labelStyle: TextStyle(color: Colors.grey)),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final res = await ApiService.post('/novels/$novelId/chapters', {
                      'title': titleController.text.trim(),
                      'content': contentController.text.trim(),
                      'order': int.parse(orderController.text),
                      'status': status,
                    });
                    if (res['success'] == true && mounted) {
                      Navigator.pop(context);
                      _fetchDashboardData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chapter created successfully'), backgroundColor: Colors.green),
                      );
                    }
                  },
                  child: const Text('Create'),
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
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF8B5CF6),
        onPressed: _showCreateNovelDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDashboardData,
        color: const Color(0xFF8B5CF6),
        backgroundColor: const Color(0xFF1E1E28),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Creator Studio',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Stats Row
              Row(
                children: [
                  _buildStatCard('Novels', _stats['total_novels'].toString(), const Color(0xFF8B5CF6)),
                  const SizedBox(width: 12),
                  _buildStatCard('Chapters', _stats['total_chapters'].toString(), const Color(0xFFEC4899)),
                  const SizedBox(width: 12),
                  _buildStatCard('Views', _stats['total_views'].toString(), Colors.blueAccent),
                ],
              ),
              const SizedBox(height: 28),

              const Text(
                'My Works',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6)))
                  : _myNovels.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 40.0),
                            child: Text(
                              'You haven\'t published any novels yet.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _myNovels.length,
                          itemBuilder: (context, index) {
                            final novel = _myNovels[index];
                            return _buildNovelItem(novel);
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E28),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E3E)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNovelItem(dynamic novel) {
    final title = novel['title'] ?? 'Untitled';
    final coverImage = novel['cover_image'] ?? '';
    final genre = novel['genre'] ?? 'fantasy';
    final status = novel['status'] ?? 'ongoing';
    final views = novel['view_count'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E28),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E2E3E)),
      ),
      child: Row(
        children: [
          // Cover
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 50,
              height: 70,
              child: coverImage.toString().startsWith('http')
                  ? Image.network(
                      coverImage,
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => Container(color: const Color(0xFF2E2E3E)),
                    )
                  : Container(color: const Color(0xFF2E2E3E)),
            ),
          ),
          const SizedBox(width: 12),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  '${genre.toString().toUpperCase()} • $status • $views views',
                  style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
                ),
              ],
            ),
          ),
          // Write Chapter Button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            onPressed: () => _showAddChapterDialog(novel['id']),
            icon: const Icon(Icons.add, size: 16, color: Colors.white),
            label: const Text('Chapter', style: TextStyle(fontSize: 12, color: Colors.white)),
          )
        ],
      ),
    );
  }
}
