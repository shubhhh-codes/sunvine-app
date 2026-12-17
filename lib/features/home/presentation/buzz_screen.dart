import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';

class BuzzScreen extends StatefulWidget {
  const BuzzScreen({super.key});

  @override
  State<BuzzScreen> createState() => _BuzzScreenState();
}

class _BuzzScreenState extends State<BuzzScreen> {
  int _segment = 0;
  bool _liked = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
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
                    'EV community updates & route stories',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _BuzzTab(
                        label: 'Discover',
                        selected: _segment == 0,
                        onTap: () => setState(() => _segment = 0),
                      ),
                      const SizedBox(width: 8),
                      _BuzzTab(
                        label: 'Saved Posts',
                        selected: _segment == 1,
                        onTap: () => setState(() => _segment = 1),
                      ),
                      const SizedBox(width: 8),
                      _BuzzTab(
                        label: 'Coming Soon',
                        selected: _segment == 2,
                        onTap: () => setState(() => _segment = 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: SunvineColors.navy,
                        child: Icon(
                          Icons.bolt_rounded,
                          color: SunvineColors.primary,
                          size: 18,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Sunvine Official',
                        style: TextStyle(
                          color: SunvineColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(
                        Icons.verified_rounded,
                        color: SunvineColors.success,
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 210,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [SunvineColors.navy, Color(0xFF1F2B00)],
                      ),
                      borderRadius: BorderRadius.circular(SunvineRadii.card),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Take the electric route.',
                          style: TextStyle(
                            color: SunvineColors.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'New 60kW Highway Fast Chargers live across Gujarat corridors.',
                          style: TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _liked = !_liked),
                        icon: Icon(
                          _liked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: _liked
                              ? SunvineColors.error
                              : SunvineColors.navy,
                        ),
                      ),
                      const Icon(Icons.chat_bubble_outline_rounded),
                      const SizedBox(width: 14),
                      const Icon(Icons.send_rounded),
                      const Spacer(),
                      IconButton(
                        onPressed: () => setState(() => _saved = !_saved),
                        icon: Icon(
                          _saved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: SunvineColors.navy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BuzzTab extends StatelessWidget {
  const _BuzzTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? SunvineColors.navy : SunvineColors.canvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? SunvineColors.navy : SunvineColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected ? SunvineColors.primary : SunvineColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
