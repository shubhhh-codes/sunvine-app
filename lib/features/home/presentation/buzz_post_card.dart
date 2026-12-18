import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import 'buzz_demo_posts.dart';

class BuzzPostCard extends StatefulWidget {
  const BuzzPostCard({
    required this.post,
    required this.liked,
    required this.saved,
    required this.extraComments,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onOpenComments,
    super.key,
  });

  final BuzzDemoPost post;
  final bool liked;
  final bool saved;
  final int extraComments;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleSave;
  final VoidCallback onOpenComments;

  @override
  State<BuzzPostCard> createState() => _BuzzPostCardState();
}

class _BuzzPostCardState extends State<BuzzPostCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final totalLikes = post.likesCount + (widget.liked ? 1 : 0);
    final totalComments = post.comments.length + widget.extraComments;

    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 0,
      color: SunvineColors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SunvineRadii.card),
        side: const BorderSide(color: SunvineColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: SunvineColors.navy,
                  child: Icon(
                    post.verified ? Icons.bolt_rounded : Icons.person_rounded,
                    color: SunvineColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          post.author,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: SunvineColors.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (post.verified) ...[
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified_rounded,
                          color: SunvineColors.success,
                          size: 16,
                        ),
                      ],
                      Text(
                        ' • ${post.timeAgo}',
                        style: const TextStyle(
                          color: SunvineColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: SunvineColors.warmCream,
                    borderRadius: BorderRadius.circular(SunvineRadii.pill),
                  ),
                  child: Text(
                    post.tag,
                    style: const TextStyle(
                      color: SunvineColors.navy,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: post.gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SunvineColors.primary,
                      borderRadius: BorderRadius.circular(SunvineRadii.pill),
                    ),
                    child: Text(
                      post.badgeLabel,
                      style: const TextStyle(
                        color: SunvineColors.navy,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    post.heroTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.heroSubtitle,
                    style: const TextStyle(
                      color: SunvineColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                IconButton(
                  onPressed: widget.onToggleLike,
                  icon: Icon(
                    widget.liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: widget.liked
                        ? SunvineColors.error
                        : SunvineColors.navy,
                  ),
                ),
                Text(
                  '$totalLikes',
                  style: const TextStyle(
                    color: SunvineColors.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: widget.onOpenComments,
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: SunvineColors.navy,
                  ),
                ),
                Text(
                  '$totalComments',
                  style: const TextStyle(
                    color: SunvineColors.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                IconButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Link copied: ${post.heroTitle}')),
                  ),
                  icon: const Icon(
                    Icons.send_rounded,
                    color: SunvineColors.navy,
                    size: 20,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: widget.onToggleSave,
                  icon: Icon(
                    widget.saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: widget.saved
                        ? SunvineColors.primaryDark
                        : SunvineColors.navy,
                  ),
                ),
              ],
            ),
            Text(
              post.caption,
              maxLines: _expanded ? null : 2,
              overflow: _expanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: const TextStyle(
                color: SunvineColors.textBody,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 28),
                ),
                child: Text(
                  _expanded ? 'show less' : 'see more...',
                  style: const TextStyle(
                    color: SunvineColors.deepLink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
