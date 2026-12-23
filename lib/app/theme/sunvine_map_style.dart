import 'dart:ui';

String sunvineMapStyleFor(Brightness brightness) {
  return brightness == Brightness.dark
      ? _sunvineDarkMapStyle
      : _sunvineLightMapStyle;
}

const _sunvineLightMapStyle = '''
[
  {"featureType":"administrative.country","elementType":"geometry.stroke","stylers":[{"color":"#748191"}]},
  {"featureType":"administrative.country","elementType":"labels.text.fill","stylers":[{"color":"#19416b"}]},
  {"featureType":"administrative.country","elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"}]},
  {"featureType":"administrative.province","elementType":"geometry.stroke","stylers":[{"color":"#b0bbc7"}]},
  {"featureType":"administrative.province","elementType":"labels.text.fill","stylers":[{"color":"#31577d"}]},
  {"featureType":"administrative.province","elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"},{"visibility":"on"}]},
  {"featureType":"administrative.locality","elementType":"geometry.stroke","stylers":[{"color":"#b0bbc7"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#31577d"}]},
  {"featureType":"administrative.locality","elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"}]},
  {"featureType":"administrative.neighborhood","elementType":"geometry.stroke","stylers":[{"color":"#b0bbc7"}]},
  {"featureType":"administrative.neighborhood","elementType":"labels.text.fill","stylers":[{"color":"#31577d"}]},
  {"featureType":"administrative.neighborhood","elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"},{"visibility":"simplified"}]},
  {"featureType":"administrative.land_parcel","elementType":"geometry.stroke","stylers":[{"color":"#b0bbc7"}]},
  {"featureType":"administrative.land_parcel","elementType":"labels.text.fill","stylers":[{"color":"#31577d"}]},
  {"featureType":"administrative.land_parcel","elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"}]},
  {"featureType":"landscape.man_made","elementType":"geometry.fill","stylers":[{"visibility":"off"}]},
  {"featureType":"landscape.man_made","elementType":"geometry.stroke","stylers":[{"color":"#d2dae5"}]},
  {"featureType":"landscape.natural","elementType":"geometry.fill","stylers":[{"color":"#edf2f6"}]},
  {"featureType":"poi","elementType":"labels","stylers":[{"color":"#95a1b8"},{"visibility":"simplified"}]},
  {"featureType":"poi.business","elementType":"all","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.medical","elementType":"all","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry.fill","stylers":[{"color":"#bee3c7"}]},
  {"featureType":"poi.park","elementType":"labels","stylers":[{"color":"#4a8759"},{"visibility":"off"}]},
  {"featureType":"poi.place_of_worship","elementType":"all","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.school","elementType":"all","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.sports_complex","elementType":"all","stylers":[{"visibility":"off"}]},
  {"featureType":"road.highway","elementType":"geometry.fill","stylers":[{"color":"#d3d8de"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#b9c3cf"}]},
  {"featureType":"road.highway","elementType":"labels","stylers":[{"visibility":"simplified"}]},
  {"featureType":"road.highway","elementType":"labels.text.fill","stylers":[{"color":"#31577d"}]},
  {"featureType":"transit","elementType":"labels","stylers":[{"color":"#95a1b8"},{"visibility":"simplified"}]},
  {"featureType":"transit.line","elementType":"all","stylers":[{"color":"#bdccdc"}]},
  {"featureType":"transit.station","elementType":"labels","stylers":[{"color":"#95a1b8"},{"visibility":"simplified"}]},
  {"featureType":"water","elementType":"geometry.fill","stylers":[{"color":"#ced9e4"}]},
  {"featureType":"water","elementType":"labels","stylers":[{"color":"#6c8fb2"}]}
]
''';

const _sunvineDarkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#0B111E"}]},
  {"elementType":"labels.icon","stylers":[{"visibility":"off"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#94A3B8"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#0B111E"}]},
  {"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},
  {"featureType":"administrative.neighborhood","stylers":[{"visibility":"off"}]},
  {"featureType":"poi","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.business","stylers":[{"visibility":"off"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"visibility":"on"},{"color":"#10201C"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#172236"}]},
  {"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#0B111E"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#23334F"}]},
  {"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#172236"}]},
  {"featureType":"road.local","stylers":[{"visibility":"off"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#071526"}]},
  {"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#475569"}]}
]
''';
