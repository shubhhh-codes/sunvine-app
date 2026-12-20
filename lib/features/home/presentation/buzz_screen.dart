import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import 'buzz_comments_sheet.dart';
import 'buzz_demo_posts.dart';
import 'buzz_post_card.dart';

class BuzzScreen extends StatefulWidget {
  const BuzzScreen({super.key});

  @override
  State<BuzzScreen> createState() => _BuzzScreenState();
}

class _BuzzScreenState extends State<BuzzScreen> {
  int _section = 0; // 0: Discover, 1: Saved, 2: Coming Soon
  int _tagIndex = 0; // 0: All, 1: #Sunvine, 2: #Trips
  bool _sortMostLiked = false;
  String _query = '';
  final Set<String> _likedIds = <String>{};
  final Set<String> _savedIds = <String>{'bz-1'};
  final Map<String, List<String>> _addedComments = <String, List<String>>{};

  List<BuzzDemoPost> _filteredPosts() {
    final list = buzzDemoPosts.where((post) {
      if (_section == 1 && !_savedIds.contains(post.id)) return false;
      if (_section == 2 && !post.isComingSoon) return false;
      if (_tagIndex == 1 && post.tag != '#Sunvine') return false;
      if (_tagIndex == 2 && post.tag != '#Trips') return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final match =
            post.heroTitle.toLowerCase().contains(q) ||
            post.caption.toLowerCase().contains(q) ||
            post.author.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();

    if (_sortMostLiked) {
      list.sort((a, b) => b.likesCount.compareTo(a.likesCount));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final posts = _filteredPosts();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              color: SunvineColors.navy,
              padding: EdgeInsets.fromLTRB(16, topPad + 16, 16, 22),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SunvineBuzz',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'EV community updates, new hubs & route stories',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _SectionTile(
                          icon: Icons.explore_rounded,
                          label: 'Discover',
                          selected: _section == 0,
                          onTap: () => setState(() => _section = 0),
                        ),
                        const SizedBox(width: 10),
                        _SectionTile(
                          icon: Icons.bookmark_rounded,
                          label: 'Saved (${_savedIds.length})',
                          selected: _section == 1,
                          onTap: () => setState(() => _section = 1),
                        ),
                        const SizedBox(width: 10),
                        _SectionTile(
                          icon: Icons.schedule_rounded,
                          label: 'Coming Soon',
                          selected: _section == 2,
                          onTap: () => setState(() => _section = 2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (final (i, label) in [
                          (0, 'All'),
                          (1, '#Sunvine'),
                          (2, '#Trips'),
                        ])
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _tagIndex = i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: _tagIndex == i
                                          ? SunvineColors.primary
                                          : SunvinePalette.of(context).border,
                                      width: _tagIndex == i ? 2.5 : 1,
                                    ),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    color: _tagIndex == i
                                        ? SunvinePalette.of(context).textPrimary
                                        : SunvinePalette.of(context)
                                              .textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v.trim()),
                            decoration: InputDecoration(
                              hintText: 'Search posts...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              isDense: true,
                              filled: true,
                              fillColor: SunvinePalette.of(context).surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: SunvinePalette.of(context).border,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: SunvinePalette.of(context).border,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.sort_rounded, size: 16),
                          label: Text(
                            _sortMostLiked ? 'Most Liked' : 'Latest',
                            style: const TextStyle(fontSize: 12),
                          ),
                          onPressed: () =>
                              setState(() => _sortMostLiked = !_sortMostLiked),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (posts.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.article_outlined,
                title: 'No matching posts',
                subtitle: 'Try clearing the filter or search query.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              sliver: SliverList.builder(
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return ResponsiveContent(
                    child: BuzzPostCard(
                      post: post,
                      liked: _likedIds.contains(post.id),
                      saved: _savedIds.contains(post.id),
                      extraComments: _addedComments[post.id]?.length ?? 0,
                      onToggleLike: () => setState(() {
                        if (!_likedIds.add(post.id)) _likedIds.remove(post.id);
                      }),
                      onToggleSave: () => setState(() {
                        if (!_savedIds.add(post.id)) _savedIds.remove(post.id);
                      }),
                      onOpenComments: () => showBuzzCommentsSheet(
                        context: context,
                        post: post,
                        addedComments:
                            _addedComments[post.id] ?? const <String>[],
                        onAddComment: (comment) => setState(() {
                          _addedComments
                              .putIfAbsent(post.id, () => <String>[])
                              .add(comment);
                        }),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? p.chipSelectedBg : p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? p.chipSelectedBg : p.border),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? p.chipSelectedFg : p.textPrimary,
                size: 20,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? p.chipSelectedFg : p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
