class MapStyles {
  MapStyles._();

  static const String dark = '''
[
  {"elementType": "geometry", "stylers": [{"color": "#1a1a1a"}]},
  {"elementType": "labels.text.fill", "stylers": [{"color": "#8a8a8a"}]},
  {"elementType": "labels.text.stroke", "stylers": [{"color": "#1a1a1a"}]},
  {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#2c2c2c"}]},
  {"featureType": "road", "elementType": "geometry.stroke", "stylers": [{"color": "#212121"}]},
  {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#0e0e0e"}]},
  {"featureType": "poi", "elementType": "geometry", "stylers": [{"color": "#242424"}]},
  {"featureType": "transit", "elementType": "geometry", "stylers": [{"color": "#2f2f2f"}]}
]
''';
}
