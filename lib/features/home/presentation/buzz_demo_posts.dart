import 'package:material_ui/material_ui.dart';

class BuzzDemoPost {
  const BuzzDemoPost({
    required this.id,
    required this.author,
    required this.verified,
    required this.timeAgo,
    required this.tag,
    required this.badgeLabel,
    required this.heroTitle,
    required this.heroSubtitle,
    required this.caption,
    required this.likesCount,
    required this.comments,
    required this.gradientColors,
    this.isComingSoon = false,
  });

  final String id;
  final String author;
  final bool verified;
  final String timeAgo;
  final String tag;
  final String badgeLabel;
  final String heroTitle;
  final String heroSubtitle;
  final String caption;
  final int likesCount;
  final List<String> comments;
  final List<Color> gradientColors;
  final bool isComingSoon;
}

const List<BuzzDemoPost> buzzDemoPosts = [
  BuzzDemoPost(
    id: 'bz-1',
    author: 'Sunvine Official',
    verified: true,
    timeAgo: '2 hrs ago',
    tag: '#Sunvine',
    badgeLabel: 'NEW HUB LIVE',
    heroTitle: 'Solar 60kW Hyper Hub\nNow Open in Rajkot',
    heroSubtitle: 'Kalawad Road • CCS-2 Dual Gun • ₹18.50/kWh',
    caption:
        'Clean solar-assisted fast charging is live at Crystal Mall Parking, '
        'Level 1. Plug in, scan QR, and charge from 20% to 80% in under 32 '
        'minutes with zero waiting.',
    likesCount: 148,
    comments: [
      'Aarav P.: Charged my Nexon EV here today — super smooth speed!',
      'Meet S.: Solar canopy keeps the car cool while charging.',
    ],
    gradientColors: [Color(0xFF000712), Color(0xFF1F2B00)],
  ),
  BuzzDemoPost(
    id: 'bz-2',
    author: 'Sunvine Official',
    verified: true,
    timeAgo: '1 day ago',
    tag: '#Trips',
    badgeLabel: 'HIGHWAY CORRIDOR',
    heroTitle: 'Rajkot ↔ Ahmedabad\nZero-Anxiety EV Route',
    heroSubtitle: '5 Fast DC Stops • Every 45 km • 24/7 Access',
    caption:
        'Planning an intercity drive across Gujarat? Sunvine Highway Chargers '
        'are spaced every 45 km with cafe lounges and dedicated 2W/4W bays.',
    likesCount: 234,
    comments: ['Rohan M.: Did Ahmedabad to Rajkot in one 20-min pitstop!'],
    gradientColors: [Color(0xFF0B1F3A), Color(0xFF134E4A)],
  ),
  BuzzDemoPost(
    id: 'bz-3',
    author: 'Karan Desai',
    verified: false,
    timeAgo: '2 days ago',
    tag: '#Trips',
    badgeLabel: 'RIDER STORY',
    heroTitle: '310 km Weekend Drive\nfor Just ₹540 Total',
    heroSubtitle: '2-Wheeler & 4-Wheeler Community • Race Course Hub',
    caption:
        'Used the Sunvine Map filter to pick 60kW CCS-2 stops along Ring Road. '
        'Instant wallet settlement and live kWh tracking made the whole trip '
        'effortless.',
    likesCount: 92,
    comments: ['Priya K.: That cost per km beats petrol by miles!'],
    gradientColors: [Color(0xFF1E293B), Color(0xFF365314)],
  ),
  BuzzDemoPost(
    id: 'bz-4',
    author: 'Sunvine Official',
    verified: true,
    timeAgo: '4 days ago',
    tag: '#Sunvine',
    badgeLabel: 'COMING SOON',
    heroTitle: 'AutoCharge Beta:\nPlug & Charge in 3 Sec',
    heroSubtitle: 'Launching Q1 • No App Tap Needed After First Link',
    caption:
        'Soon you will just plug the CCS-2 gun into your EV and charging will '
        'start automatically. Early pilot access opening for Sunvine members.',
    likesCount: 319,
    comments: ['Devansh T.: Waiting eagerly for AutoCharge!'],
    gradientColors: [Color(0xFF141E30), Color(0xFF243B55)],
    isComingSoon: true,
  ),
];
