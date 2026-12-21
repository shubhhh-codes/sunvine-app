import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../data/buzz_repository.dart';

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
  bool _comingSoonOnly = false;
  final Set<String> _savedIds = <String>{};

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
      if (_comingSoonOnly && !p.isComingSoon) return false;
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
              child: Container(
                width: double.infinity,
                color: SunvineColors.navy,
                padding: EdgeInsets.fromLTRB(16, topPad + 16, 16, 20),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sunvine Buzz',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Official hub launches, offers & network updates',
                      style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: ResponsiveContent(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < _tags.length; i++)
                            ChoiceChip(
                              label: Text(_tags[i]),
                              selected: _tagIndex == i,
                              onSelected: (_) => setState(() => _tagIndex = i),
                            ),
                          FilterChip(
                            label: const Text('Coming Soon'),
                            selected: _comingSoonOnly,
                            onSelected: (v) =>
                                setState(() => _comingSoonOnly = v),
                          ),
                        ],
                      ),
                    ],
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
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 0,
                        color: p.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            SunvineRadii.card,
                          ),
                          side: BorderSide(color: p.border),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.surfaceMuted,
                                      borderRadius: BorderRadius.circular(
                                        SunvineRadii.pill,
                                      ),
                                    ),
                                    child: Text(
                                      post.tag,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (post.isComingSoon) ...[
                                    const SizedBox(width: 6),
                                    const StatusBadge(
                                      label: 'Coming Soon',
                                      isSuccess: true,
                                    ),
                                  ],
                                  const Spacer(),
                                  Text(
                                    post.timeAgoLabel,
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      saved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_outline_rounded,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(() {
                                      if (saved) {
                                        _savedIds.remove(post.id);
                                      } else {
                                        _savedIds.add(post.id);
                                      }
                                    }),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                post.title,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                post.summary,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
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
