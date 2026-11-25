import 'package:flutter/material.dart';
import 'tabs/posts_tab.dart';
import 'tabs/comments_tab.dart';
import 'tabs/albums_tab.dart';
import 'tabs/photos_tab.dart';
import 'tabs/todos_tab.dart';
import 'tabs/users_tab.dart';

class _NavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int count;
  final Widget Function() builder;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.count,
    required this.builder,
  });
}

class HomePages extends StatefulWidget {
  const HomePages({super.key});

  @override
  State<HomePages> createState() => _HomePagesState();
}

class _HomePagesState extends State<HomePages> {
  /// Lebar >= 800 -> sidebar permanen (laptop). Di bawahnya -> hamburger + drawer (HP).
  static const double _breakpoint = 800;
  static const Color _bg = Color(0xFFF6F7FB);

  int _index = 0;
  // Tab baru di-load saat pertama dibuka (biar 6 API nggak dipanggil sekaligus).
  final Set<int> _visited = {0};

  static final List<_NavItem> _items = [
    _NavItem(label: 'Posts', icon: Icons.article_outlined, selectedIcon: Icons.article, count: 100, builder: () => const PostsTab()),
    _NavItem(label: 'Comments', icon: Icons.comment_outlined, selectedIcon: Icons.comment, count: 500, builder: () => const CommentsTab()),
    _NavItem(label: 'Albums', icon: Icons.album_outlined, selectedIcon: Icons.album, count: 100, builder: () => const AlbumsTab()),
    _NavItem(label: 'Photos', icon: Icons.photo_library_outlined, selectedIcon: Icons.photo_library, count: 5000, builder: () => const PhotosTab()),
    _NavItem(label: 'Todos', icon: Icons.checklist_rtl_outlined, selectedIcon: Icons.checklist_rtl, count: 200, builder: () => const TodosTab()),
    _NavItem(label: 'Users', icon: Icons.people_alt_outlined, selectedIcon: Icons.people_alt, count: 10, builder: () => const UsersTab()),
  ];

  void _select(int i) {
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return constraints.maxWidth >= _breakpoint ? _buildWide() : _buildNarrow();
      },
    );
  }

  Widget _buildBody() {
    return IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < _items.length; i++)
          _visited.contains(i) ? _items[i].builder() : const SizedBox.shrink(),
      ],
    );
  }

  // ---------- LAPTOP ----------
  Widget _buildWide() {
    return Scaffold(
      backgroundColor: _bg,
      body: Row(
        children: [
          Container(
            width: 260,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(right: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: SafeArea(child: _buildNav(inDrawer: false)),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // ---------- HP ----------
  Widget _buildNarrow() {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        // Ikon hamburger muncul otomatis karena Scaffold punya `drawer`.
        title: Text(
          _items[_index].label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(child: _buildNav(inDrawer: true)),
      ),
      body: _buildBody(),
    );
  }

  // ---------- Daftar menu (dipakai sidebar & drawer) ----------
  Widget _buildNav({required bool inDrawer}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
          child: Text.rich(
            TextSpan(
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              children: [
                const TextSpan(text: 'JSON'),
                TextSpan(text: 'Placeholder', style: TextStyle(color: theme.colorScheme.primary)),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _items.length,
            itemBuilder: (context, i) {
              final it = _items[i];
              final selected = i == _index;
              final fg = selected
                  ? theme.colorScheme.onPrimaryContainer
                  : Colors.grey[800];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Material(
                  color: selected ? theme.colorScheme.primaryContainer : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      _select(i);
                      if (inDrawer) Navigator.of(context).pop(); // tutup drawer
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          Icon(selected ? it.selectedIcon : it.icon, color: fg, size: 22),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              it.label,
                              style: TextStyle(
                                color: fg,
                                fontSize: 15,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '${it.count}',
                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
