import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/network/sunvine_api_client.dart';
import '../../data/stations_repository.dart';
import 'suggest_station_sheet.dart';

Future<void> showMapPlaceSearchFlow({
  required BuildContext context,
  required double biasLat,
  required double biasLng,
  required ValueChanged<PlaceLocationModel> onSelectLocation,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PlaceSearchSheet(
      biasLat: biasLat,
      biasLng: biasLng,
      onSelectLocation: onSelectLocation,
      onSuggestStation: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) =>
            SuggestStationSheet(latitude: biasLat, longitude: biasLng),
      ),
    ),
  );
}

class PlaceSearchSheet extends StatefulWidget {
  const PlaceSearchSheet({
    required this.onSelectLocation,
    required this.onSuggestStation,
    this.biasLat,
    this.biasLng,
    super.key,
  });

  final ValueChanged<PlaceLocationModel> onSelectLocation;
  final VoidCallback onSuggestStation;
  final double? biasLat;
  final double? biasLng;

  @override
  State<PlaceSearchSheet> createState() => _PlaceSearchSheetState();
}

class _PlaceSearchSheetState extends State<PlaceSearchSheet> {
  final StationsRepository _repo = StationsRepository();
  final TextEditingController _ctrl = TextEditingController();
  Timer? _debounce;
  List<PlaceSuggestionModel> _items = const [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String val) {
    _debounce?.cancel();
    final q = val.trim();
    if (q.length < 2) {
      setState(() {
        _items = const [];
        _error = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350), () => _search(q));
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await _repo.autocompletePlaces(
        query,
        lat: widget.biasLat,
        lng: widget.biasLng,
      );
      if (!mounted) return;
      setState(() => _items = results);
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pick(PlaceSuggestionModel item) async {
    setState(() => _loading = true);
    try {
      final loc = await _repo.getPlaceLocation(item.placeId);
      if (!mounted) return;
      if (loc == null) {
        setState(() => _error = 'Could not resolve location');
        return;
      }
      Navigator.of(context).pop();
      widget.onSelectLocation(loc);
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _error = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        14,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SunvineRadii.sheet),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _ctrl,
              autofocus: true,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Search city or area (e.g. Rajkot, Ahmedabad)',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: p.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _error!,
                  style: const TextStyle(color: SunvineColors.error),
                ),
              )
            else if (_items.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(item.title),
                      subtitle: item.subtitle.isNotEmpty
                          ? Text(
                              item.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : null,
                      onTap: () => _pick(item),
                    );
                  },
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onSuggestStation();
                },
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Missing a charger? Suggest a Station'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
