import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  int _chipIndex = 0;
  static const _chips = ['All', 'Merchandise', 'Home Chargers', 'Portable'];

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: SunvineColors.navy,
            padding: EdgeInsets.fromLTRB(16, topPad + 16, 16, 18),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good Morning, Shubh',
                  style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  'Explore Sunvine Shop',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_chips.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChipPill(
                            label: _chips[i],
                            selected: _chipIndex == i,
                            onTap: () => setState(() => _chipIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Home Chargers & Merchandise',
                    style: TextStyle(
                      color: SunvineColors.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const _ShopProductCard(
                    title: 'Sunvine Home AC 7.4kW',
                    subtitle: 'Smart RFID + App Control',
                    price: '₹24,999',
                    badge: 'Exclusive',
                  ),
                  const SizedBox(height: 14),
                  const _ShopProductCard(
                    title: 'Bloom EV Hoodie',
                    subtitle: 'Drop 01 • Pale Lime Cream',
                    price: '₹3,250',
                    badge: 'NEW',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopProductCard extends StatelessWidget {
  const _ShopProductCard({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.badge,
  });

  final String title;
  final String subtitle;
  final String price;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SunvineColors.canvas,
        borderRadius: BorderRadius.circular(SunvineRadii.card),
        border: Border.all(color: SunvineColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 130,
            width: double.infinity,
            color: SunvineColors.muted,
            padding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.ev_station_rounded,
                    size: 56,
                    color: SunvineColors.navy,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: SunvineColors.error,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: SunvineColors.navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: SunvineColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: const TextStyle(
                    color: SunvineColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
