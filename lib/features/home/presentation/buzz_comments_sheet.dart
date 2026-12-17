import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import 'buzz_demo_posts.dart';

void showBuzzCommentsSheet({
  required BuildContext context,
  required BuzzDemoPost post,
  required List<String> addedComments,
  required ValueChanged<String> onAddComment,
}) {
  final controller = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(SunvineRadii.sheet),
      ),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) {
        final allComments = [...post.comments, ...addedComments];
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Comments (${allComments.length})',
                style: const TextStyle(
                  color: SunvineColors.navy,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              for (final comment in allComments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: SunvineColors.muted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      comment,
                      style: const TextStyle(
                        color: SunvineColors.textBody,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: 'Add a demo comment...',
                        isDense: true,
                        filled: true,
                        fillColor: SunvineColors.subtle,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: SunvineColors.navy,
                      foregroundColor: SunvineColors.primary,
                    ),
                    onPressed: () {
                      final text = controller.text.trim();
                      if (text.isEmpty) return;
                      onAddComment('You: $text');
                      setSheetState(() {});
                      controller.clear();
                    },
                    icon: const Icon(Icons.send_rounded, size: 18),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
