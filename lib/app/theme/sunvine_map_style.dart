import 'dart:ui';

String sunvineMapStyleFor(Brightness brightness) {
  return brightness == Brightness.dark
      ? _sunvineDarkMapStyle
      : _sunvineLightMapStyle;
}

const _sunvineLightMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#F3F2EE"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#475569"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#FFFFFF"},{"weight":2}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.neighborhood","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#0F172A"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.business","stylers":[{"visibility":"off"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"visibility":"on"},{"color":"#D7F0C9"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#FFFFFF"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#E5E7EB"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#FFFFFF"}]},
  {"featureType":"road.arterial","elementType":"geometry.stroke","stylers":[{"color":"#E2E8F0"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#F9DF7B"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#E5C158"}]},
  {"featureType":"road.highway","elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"featureType":"road.local","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#AADAFF"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#475569"}]}
]
''';

const _sunvineDarkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#0B111E"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#94A3B8"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#0B111E"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.neighborhood","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.business","stylers":[{"visibility":"off"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"visibility":"on"},{"color":"#10201C"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#172236"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#0B111E"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#23334F"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#172236"}]},
  {"featureType":"road.local","elementType":"labels","stylers":[{"visibility":"off"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#071526"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#475569"}]}
]
''';
