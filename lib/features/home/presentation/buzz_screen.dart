import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../data/buzz_repository.dart';
import 'widgets/buzz_post_card.dart';

class BuzzScreen extends StatefulWidget {
  const BuzzScreen({super.key});

  @override
  State<BuzzScreen> createState() => _BuzzScreenState();
}

class _BuzzScreenState extends State<BuzzScreen> {
  final BuzzRepository _repo = BuzzRepository();
  List<BuzzPostModel> _posts = const [];
  bool _loading = true;
  String? _error;
  int _tagIndex = 0;
  final Set<String> _savedIds = <String>{};

  static const _filterLabels = ['All', 'New Hubs', 'EV Tips', 'Offers'];
  static const _tags = ['All', '#Sunvine', '#Trips', '#Offers'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final posts = await _repo.getPosts();
      if (!mounted) return;
      setState(() => _posts = posts);
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<BuzzPostModel> _filtered() {
    return _posts.where((p) {
      if (_tagIndex > 0 && p.tag != _tags[_tagIndex]) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final p = SunvinePalette.of(context);
    final filtered = _filtered();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, topPad + 14, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Buzz',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sunvine network updates & EV tips',
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ResponsiveContent(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < _filterLabels.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          InkWell(
                            onTap: () => setState(() => _tagIndex = i),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _tagIndex == i
                                    ? p.chipSelectedBg
                                    : p.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: _tagIndex == i
                                      ? p.chipSelectedBg
                                      : p.border,
                                ),
                              ),
                              child: Text(
                                _filterLabels[i],
                                style: TextStyle(
                                  color: _tagIndex == i
                                      ? p.chipSelectedFg
                                      : p.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: EmptyStateView(
                  icon: Icons.cloud_off_rounded,
                  title: 'Could not load updates',
                  subtitle: _error!,
                  ctaLabel: 'Retry',
                  onCtaPressed: _load,
                ),
              )
            else if (filtered.isEmpty)
              const SliverFillRemaining(
                child: EmptyStateView(
                  icon: Icons.campaign_outlined,
                  title: 'No updates yet',
                  subtitle: 'New Sunvine hub launches and charging offers will appear here.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final post = filtered[index];
                    final saved = _savedIds.contains(post.id);
                    return ResponsiveContent(
                      child: BuzzPostCard(
                        post: post,
                        saved: saved,
                        onToggleSave: () => setState(() {
                          if (saved) {
                            _savedIds.remove(post.id);
                          } else {
                            _savedIds.add(post.id);
                          }
                        }),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
