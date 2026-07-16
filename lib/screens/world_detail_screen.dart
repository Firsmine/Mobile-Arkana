import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';

class WorldDetailScreen extends StatefulWidget {
  final int worldId;
  const WorldDetailScreen({super.key, required this.worldId});

  @override
  State<WorldDetailScreen> createState() => _WorldDetailScreenState();
}

class _WorldDetailScreenState extends State<WorldDetailScreen> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  Map<String, dynamic>? _worldData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchFullWorldData();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _fetchFullWorldData() async {
    setState(() => _isLoading = true);
    final res = await ApiService.get('/worlds/${widget.worldId}/full');
    if (res['success'] == true) {
      setState(() {
        _worldData = res['data'];
      });
    }
    setState(() => _isLoading = false);
  }

  bool _isWorldOwner() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user == null || _worldData == null) return false;
    return user['id'] == _worldData!['user_id'] || user['role'] == 'admin';
  }

  void _showAddFactionDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final emblemController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add Faction', style: TextStyle(color: Colors.white)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Faction Name',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descController,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emblemController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Emblem URL (Optional)',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final res = await ApiService.post('/worlds/${widget.worldId}/factions', {
                  'name': nameController.text.trim(),
                  'description': descController.text.trim(),
                  'emblem': emblemController.text.trim().isEmpty ? null : emblemController.text.trim(),
                });
                if (res['success'] == true && mounted) {
                  Navigator.pop(context);
                  _fetchFullWorldData();
                }
              },
              child: const Text('Add'),
            )
          ],
        );
      },
    );
  }

  void _showAddCharacterDialog() {
    final nameController = TextEditingController();
    final raceController = TextEditingController();
    final powerController = TextEditingController();
    final backstoryController = TextEditingController();
    final avatarController = TextEditingController();
    int? selectedFactionId;
    final formKey = GlobalKey<FormState>();

    final factions = _worldData?['factions'] as List<dynamic>? ?? [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E28),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Add Character', style: TextStyle(color: Colors.white)),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: Colors.grey)),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        dropdownColor: const Color(0xFF1E1E28),
                        value: selectedFactionId,
                        hint: const Text('Select Faction (Optional)', style: TextStyle(color: Colors.grey)),
                        style: const TextStyle(color: Colors.white),
                        items: factions.map<DropdownMenuItem<int>>((faction) {
                          return DropdownMenuItem<int>(
                            value: faction['id'],
                            child: Text(faction['name'] ?? ''),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setDialogState(() {
                            selectedFactionId = val;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: raceController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Race', labelStyle: TextStyle(color: Colors.grey)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: powerController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Special Ability', labelStyle: TextStyle(color: Colors.grey)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: backstoryController,
                        maxLines: 3,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Backstory', labelStyle: TextStyle(color: Colors.grey)),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: avatarController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Avatar Image URL', labelStyle: TextStyle(color: Colors.grey)),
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
                    final res = await ApiService.post('/worlds/${widget.worldId}/character', {
                      'name': nameController.text.trim(),
                      'faction_id': selectedFactionId,
                      'race': raceController.text.trim().isEmpty ? null : raceController.text.trim(),
                      'power': powerController.text.trim().isEmpty ? null : powerController.text.trim(),
                      'backstory': backstoryController.text.trim().isEmpty ? null : backstoryController.text.trim(),
                      'avatar': avatarController.text.trim().isEmpty ? null : avatarController.text.trim(),
                    });
                    if (res['success'] == true && mounted) {
                      Navigator.pop(context);
                      _fetchFullWorldData();
                    }
                  },
                  child: const Text('Add'),
                )
              ],
            );
          },
        );
      },
    );
  }

  void _showAddLoreDialog() {
    final titleController = TextEditingController();
    final categoryController = TextEditingController();
    final contentController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add Lore Entry', style: TextStyle(color: Colors.white)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Title', labelStyle: TextStyle(color: Colors.grey)),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: categoryController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Category (e.g. Magic, History)', labelStyle: TextStyle(color: Colors.grey)),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: contentController,
                    maxLines: 4,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Content Details', labelStyle: TextStyle(color: Colors.grey)),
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
                final res = await ApiService.post('/worlds/${widget.worldId}/lore-entries', {
                  'title': titleController.text.trim(),
                  'category': categoryController.text.trim(),
                  'content': contentController.text.trim(),
                });
                if (res['success'] == true && mounted) {
                  Navigator.pop(context);
                  _fetchFullWorldData();
                }
              },
              child: const Text('Add'),
            )
          ],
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

    if (_worldData == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(child: Text('Failed to load world details', style: TextStyle(color: Colors.white))),
      );
    }

    final factions = _worldData!['factions'] as List<dynamic>? ?? [];
    final characters = _worldData!['characters'] as List<dynamic>? ?? [];
    final lores = _worldData!['lore_entries'] as List<dynamic>? ?? [];
    final name = _worldData!['name'] ?? 'World';
    final desc = _worldData!['description'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      appBar: AppBar(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF13131A),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF8B5CF6),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF8B5CF6),
          tabs: const [
            Tab(text: 'Factions'),
            Tab(text: 'Characters'),
            Tab(text: 'Lore'),
          ],
        ),
      ),
      floatingActionButton: _isWorldOwner()
          ? FloatingActionButton(
              backgroundColor: const Color(0xFFEC4899),
              onPressed: () {
                final idx = _tabController?.index ?? 0;
                if (idx == 0) {
                  _showAddFactionDialog();
                } else if (idx == 1) {
                  _showAddCharacterDialog();
                } else {
                  _showAddLoreDialog();
                }
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFactionsList(factions),
          _buildCharactersList(characters),
          _buildLoresList(lores),
        ],
      ),
    );
  }

  Widget _buildFactionsList(List<dynamic> factions) {
    if (factions.isEmpty) {
      return const Center(child: Text('No factions recorded', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: factions.length,
      itemBuilder: (context, index) {
        final faction = factions[index];
        final emblem = faction['emblem'] ?? '';
        return Card(
          color: const Color(0xFF1E1E28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: emblem.toString().startsWith('http')
                ? CircleAvatar(
                    backgroundImage: NetworkImage(emblem),
                    backgroundColor: Colors.transparent,
                  )
                : const CircleAvatar(
                    backgroundColor: Color(0xFF8B5CF6),
                    child: Icon(Icons.shield, color: Colors.white),
                  ),
            title: Text(faction['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(faction['description'] ?? 'No description.', style: const TextStyle(color: Color(0xFF9CA3AF))),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCharactersList(List<dynamic> characters) {
    if (characters.isEmpty) {
      return const Center(child: Text('No characters registered', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: characters.length,
      itemBuilder: (context, index) {
        final char = characters[index];
        final avatar = char['avatar'] ?? '';
        final factionName = char['faction']?['name'];
        return Card(
          color: const Color(0xFF1E1E28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                avatar.toString().startsWith('http')
                    ? CircleAvatar(radius: 30, backgroundImage: NetworkImage(avatar))
                    : const CircleAvatar(radius: 30, backgroundColor: Color(0xFFEC4899), child: Icon(Icons.person, color: Colors.white)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(char['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      if (factionName != null)
                        Text(
                          'Faction: $factionName',
                          style: const TextStyle(color: Color(0xFFEC4899), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      Text('Race: ${char['race'] ?? 'Unknown'}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                      const SizedBox(height: 8),
                      Text('Power/Ability:', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(char['power'] ?? 'None', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                      const SizedBox(height: 8),
                      Text('Backstory:', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(char['backstory'] ?? 'None.', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoresList(List<dynamic> lores) {
    if (lores.isEmpty) {
      return const Center(child: Text('No lore entries recorded', style: TextStyle(color: Colors.grey)));
    }
    // Group lores by category
    final Map<String, List<dynamic>> groupedLores = {};
    for (var lore in lores) {
      final cat = lore['category'] ?? 'General';
      if (!groupedLores.containsKey(cat)) {
        groupedLores[cat] = [];
      }
      groupedLores[cat]!.add(lore);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: groupedLores.entries.map((entry) {
        final category = entry.key;
        final list = entry.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Text(
                category.toUpperCase(),
                style: const TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.2),
              ),
            ),
            ...list.map((lore) {
              return Card(
                color: const Color(0xFF1E1E28),
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  collapsedIconColor: Colors.white,
                  iconColor: const Color(0xFF8B5CF6),
                  title: Text(lore['title'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        lore['content'] ?? '',
                        style: const TextStyle(color: Color(0xFF9CA3AF), height: 1.5),
                      ),
                    )
                  ],
                ),
              );
            }),
          ],
        );
      }).toList(),
    );
  }
}
