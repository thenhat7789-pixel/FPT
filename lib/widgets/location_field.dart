import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../core/links.dart';
import 'ui.dart';

/// Tâm bản đồ mặc định khi khách chưa chọn vị trí (trung tâm Tuy Hòa).
const LatLng kTuyHoaCenter = LatLng(13.0882, 109.3133);

/// Kết quả trả về sau khi khách ghim vị trí trên bản đồ.
class LocationPick {
  const LocationPick({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  final double latitude;
  final double longitude;

  /// Địa chỉ gợi ý lấy từ reverse geocoding (có thể null nếu mất mạng).
  final String? address;
}

Future<LocationPick?> showLocationPicker(
  BuildContext context, {
  double? latitude,
  double? longitude,
  String title = 'Ghim vị trí trên bản đồ',
}) {
  return showDialog<LocationPick>(
    context: context,
    builder: (dialogContext) => _LocationPickerDialog(
      initialLatitude: latitude,
      initialLongitude: longitude,
      title: title,
    ),
  );
}

// ---------------------------------------------------------------------------
// Ô chọn vị trí dùng trong biểu mẫu
// ---------------------------------------------------------------------------

class LocationField extends StatelessWidget {
  const LocationField({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onChanged,
    this.label = 'Vị trí trên bản đồ',
    this.hint =
        'Ghim vị trí giúp kỹ thuật viên tìm đúng nhà, nhất là trong hẻm hoặc kiệt nhỏ.',
    this.dialogTitle = 'Ghim vị trí trên bản đồ',
  });

  final double? latitude;
  final double? longitude;
  final ValueChanged<LocationPick?> onChanged;
  final String label;
  final String hint;
  final String dialogTitle;

  bool get _hasLocation => latitude != null && longitude != null;

  Future<void> _pick(BuildContext context) async {
    final result = await showLocationPicker(
      context,
      latitude: latitude,
      longitude: longitude,
      title: dialogTitle,
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final hasLocation = _hasLocation;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasLocation
            ? BrandColor.blueSoft.withValues(alpha: 0.6)
            : BrandColor.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasLocation
              ? BrandColor.blue.withValues(alpha: 0.35)
              : BrandColor.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hasLocation ? BrandColor.blue : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasLocation ? BrandColor.blue : BrandColor.border,
              ),
            ),
            child: Icon(
              Icons.place_rounded,
              size: 20,
              color: hasLocation ? Colors.white : BrandColor.blue,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasLocation ? 'Đã ghim vị trí' : label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasLocation
                      ? formatCoords(latitude!, longitude!)
                      : hint,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BrandColor.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  runSpacing: 2,
                  children: [
                    TextButton.icon(
                      onPressed: () => _pick(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.map_rounded, size: 16),
                      label: Text(
                        hasLocation ? 'Sửa vị trí' : 'Chọn trên bản đồ',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    if (hasLocation)
                      TextButton.icon(
                        onPressed: () => onChanged(null),
                        style: TextButton.styleFrom(
                          foregroundColor: BrandColor.danger,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 15),
                        label: const Text(
                          'Bỏ ghim',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Khối hiển thị vị trí trong trang quản trị
// ---------------------------------------------------------------------------

class LocationSummary extends StatelessWidget {
  const LocationSummary({
    super.key,
    required this.latitude,
    required this.longitude,
    this.label = 'Vị trí đã ghim',
  });

  final double latitude;
  final double longitude;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BrandColor.blueSoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BrandColor.blue.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.place_rounded,
                  size: 18, color: BrandColor.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: BrandColor.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatCoords(latitude, longitude),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    openExternal(googleMapsPointUrl(latitude, longitude)),
                icon: const Icon(Icons.map_rounded, size: 16),
                label: const Text('Mở bản đồ'),
              ),
              FilledButton.icon(
                onPressed: () =>
                    openExternal(googleMapsDirectionsUrl(latitude, longitude)),
                icon: const Icon(Icons.directions_rounded, size: 16),
                label: const Text('Dẫn đường'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hộp thoại chọn vị trí
// ---------------------------------------------------------------------------

class _LocationPickerDialog extends StatefulWidget {
  const _LocationPickerDialog({
    this.initialLatitude,
    this.initialLongitude,
    required this.title,
  });

  final double? initialLatitude;
  final double? initialLongitude;
  final String title;

  @override
  State<_LocationPickerDialog> createState() => _LocationPickerDialogState();
}

class _LocationPickerDialogState extends State<_LocationPickerDialog> {
  final MapController _mapController = MapController();
  Timer? _debounce;
  int _requestId = 0;

  LatLng? _point;
  String? _address;
  String? _error;
  bool _locating = false;
  bool _geocoding = false;

  @override
  void initState() {
    super.initState();
    final latitude = widget.initialLatitude;
    final longitude = widget.initialLongitude;
    if (latitude != null && longitude != null) {
      _point = LatLng(latitude, longitude);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _selectPoint(LatLng point) {
    setState(() {
      _point = point;
      _address = null;
      _error = null;
    });
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      _reverseGeocode(point);
    });
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _locating = true;
      _error = null;
    });

    try {
      if (kIsWeb) {
        // Trên web, trình duyệt chỉ hiện hộp thoại xin quyền khi gọi
        // getCurrentPosition; các bước kiểm tra quyền trước đó luôn trả
        // "denied" nên bỏ qua để tránh chặn nhầm.
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 20),
          ),
        );
        if (!mounted) return;
        final point = LatLng(position.latitude, position.longitude);
        _mapController.move(point, 17);
        _selectPoint(point);
        return;
      }

      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const _LocationError('Thiết bị chưa bật định vị.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const _LocationError(
          'Bạn chưa cho phép truy cập vị trí. Hãy chạm trực tiếp lên bản đồ.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (!mounted) return;
      final point = LatLng(position.latitude, position.longitude);
      _mapController.move(point, 17);
      _selectPoint(point);
    } on _LocationError catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'Không lấy được vị trí hiện tại. Bạn hãy chạm trực tiếp lên bản đồ.';
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    final requestId = ++_requestId;
    setState(() => _geocoding = true);

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '${point.latitude}',
        'lon': '${point.longitude}',
        'accept-language': 'vi',
        'zoom': '18',
        'addressdetails': '1',
      });

      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 8));

      if (!mounted || requestId != _requestId) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data is Map<String, dynamic>
            ? _formatAddress(data)
            : null;
        setState(() {
          _address = address;
          _geocoding = false;
        });
      } else {
        setState(() => _geocoding = false);
      }
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _geocoding = false);
    }
  }

  String? _formatAddress(Map<String, dynamic> data) {
    final raw = data['address'];
    if (raw is Map) {
      final address = Map<String, dynamic>.from(raw);
      final house = address['house_number']?.toString();
      final road = (address['road'] ??
              address['pedestrian'] ??
              address['residential'] ??
              address['street'])
          ?.toString();
      final ward = (address['suburb'] ??
              address['quarter'] ??
              address['neighbourhood'] ??
              address['village'])
          ?.toString();
      final city =
          (address['city'] ?? address['town'] ?? address['county'])?.toString();
      final state = address['state']?.toString();

      final firstLine = (house != null && house.isNotEmpty && road != null)
          ? '$house $road'
          : road;
      final parts = <String>[
        if (firstLine != null && firstLine.isNotEmpty) firstLine,
        if (ward != null && ward.isNotEmpty) ward,
        if (city != null && city.isNotEmpty) city,
        if (state != null && state.isNotEmpty && state != city) state,
      ];
      if (parts.isNotEmpty) return parts.join(', ');
    }

    final display = data['display_name'];
    if (display is String && display.trim().isNotEmpty) return display;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    final hasPoint = _point != null;
    final addressText = _geocoding
        ? 'Đang lấy địa chỉ gợi ý…'
        : (_address ??
            (hasPoint
                ? 'Chưa xác định được địa chỉ. Bạn vẫn có thể lưu tọa độ này.'
                : 'Chạm lên bản đồ để đặt ghim, hoặc dùng vị trí hiện tại.'));

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.place_rounded, color: BrandColor.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: compact ? double.maxFinite : 560,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: compact ? 280 : 340,
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _point ?? kTuyHoaCenter,
                          initialZoom: hasPoint ? 16 : 14,
                          minZoom: 5,
                          maxZoom: 19,
                          onTap: (_, point) => _selectPoint(point),
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.all &
                                ~InteractiveFlag.rotate,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.fpt.tuyhoa',
                            maxZoom: 19,
                          ),
                          if (_point != null)
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: _point!,
                                  width: 46,
                                  height: 46,
                                  alignment: Alignment.topCenter,
                                  child: const Icon(
                                    Icons.location_on_rounded,
                                    size: 46,
                                    color: BrandColor.orange,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      Positioned(
                        left: 8,
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Text(
                            'Chạm vào bản đồ để đặt ghim đúng vị trí nhà.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: BrandColor.ink,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: FilledButton.icon(
                          onPressed: _locating ? null : _useCurrentLocation,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: BrandColor.blue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            minimumSize: const Size(0, 36),
                          ),
                          icon: _locating
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: BrandColor.blue,
                                  ),
                                )
                              : const Icon(Icons.my_location_rounded, size: 16),
                          label: Text(
                            _locating ? 'Đang định vị…' : 'Vị trí hiện tại',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          color: Colors.white.withValues(alpha: 0.75),
                          child: const Text(
                            '© OpenStreetMap contributors',
                            style: TextStyle(
                                fontSize: 9, color: BrandColor.muted),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: BrandColor.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: BrandColor.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 17, color: BrandColor.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        addressText,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: BrandColor.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: BrandColor.danger,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Huỷ'),
        ),
        FilledButton.icon(
          onPressed: _point == null
              ? null
              : () => Navigator.of(context).pop(
                    LocationPick(
                      latitude: _point!.latitude,
                      longitude: _point!.longitude,
                      address: _address,
                    ),
                  ),
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('Dùng vị trí này'),
        ),
      ],
    );
  }
}

class _LocationError implements Exception {
  const _LocationError(this.message);

  final String message;
}

/// Cho phép kiểm tra nhanh vị trí có nằm trong vùng Tuy Hòa hay không.
bool isInTuyHoaArea(double latitude, double longitude) {
  const minLat = 13.02;
  const maxLat = 13.16;
  const minLng = 109.24;
  const maxLng = 109.39;
  return latitude >= minLat &&
      latitude <= maxLat &&
      longitude >= minLng &&
      longitude <= maxLng;
}
