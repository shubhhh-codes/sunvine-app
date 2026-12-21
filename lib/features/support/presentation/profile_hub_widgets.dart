import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';

class ProfileHeaderBanner extends StatelessWidget {
  const ProfileHeaderBanner({
    required this.name,
    required this.phone,
    required this.busy,
    required this.onBack,
    required this.onEditName,
    super.key,
  });

  final String name;
  final String phone;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onEditName;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topPad + 10, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            SunvineColors.greenHeaderStart,
            SunvineColors.greenHeaderEnd,
          ],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: SunvineColors.navy,
            ),
          ),
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white,
            child: Text(
              name.characters.first.toUpperCase(),
              style: const TextStyle(
                color: SunvineColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: SunvineColors.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  phone,
                  style: const TextStyle(
                    color: SunvineColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: busy ? null : onEditName,
            icon: const Icon(Icons.edit_outlined, color: SunvineColors.navy),
          ),
        ],
      ),
    );
  }
}

class ProfileQuickTile extends StatelessWidget {
  const ProfileQuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: p.textPrimary),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
