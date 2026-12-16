import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:talabatak_customer/core/theme/app_colors.dart';
import 'package:talabatak_customer/core/theme/app_typography.dart';
import 'package:talabatak_customer/presentation/widgets/buttons/app_button.dart';

/// Result returned when the user confirms a pin location on the map.
class MapPickerResult {
  const MapPickerResult({
    required this.latitude,
    required this.longitude,
    required this.formattedAddress,
    this.country,
    this.city,
    this.area,
    this.street,
    this.building,
  });

  final double latitude;
  final double longitude;
  final String formattedAddress;
  final String? country;
  final String? city;
  final String? area;
  final String? street;
  final String? building;
}

/// Full-screen interactive map picker for address selection.
///
/// ─── Features ─────────────────────────────────────────────────────────
/// • OpenStreetMap tiles via flutter_map
/// • Real-time reverse geocoding on pin drop
/// • Current location detection with permission handling
/// • Animated pin indicator
/// • Egypt-optimized default center (Cairo)
/// • Address preview card at bottom
/// • Dark-themed Talabatak design
///
/// Usage: await context.push(RouteConstants.mapPicker)
/// Returns [MapPickerResult] or null if cancelled.
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  /// If provided, map opens centred on this location.
  final double? initialLatitude;
  final double? initialLongitude;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen>
    with TickerProviderStateMixin {
  /// Default: central Cairo, Egypt
  static const LatLng _egyptCenter = LatLng(30.0444, 31.2357);
  static const double _defaultZoom = 14.0;
  static const double _streetZoom = 17.0;

  late final MapController _mapController;
  late final AnimationController _pinBounceCtrl;
  late final Animation<double> _pinBounce;

  LatLng _pickedPoint = _egyptCenter;
  bool _isLocating = false;
  bool _isGeocoding = false;

  String _formattedAddress = 'جاري تحديد العنوان...';
  String? _country;
  String? _city;
  String? _area;
  String? _street;
  String? _building;

  Timer? _geocodeDebounce;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    _pinBounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pinBounce = Tween<double>(begin: 0.0, end: -12.0).animate(
      CurvedAnimation(parent: _pinBounceCtrl, curve: Curves.elasticOut),
    );

    // Start at provided location or Egypt center
    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      _pickedPoint =
          LatLng(widget.initialLatitude!, widget.initialLongitude!);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialLatitude != null) {
        _reverseGeocode(_pickedPoint);
      } else {
        _getCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _geocodeDebounce?.cancel();
    _pinBounceCtrl.dispose();
    super.dispose();
  }

  // ─── Location & Permissions ──────────────────────────────────────────

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);

    try {
      // Check & request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          _showPermissionDeniedDialog();
        }
        return;
      }

      if (permission == LocationPermission.denied) {
        // User denied — stay at default Egypt center
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final point = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() => _pickedPoint = point);
        _mapController.move(point, _streetZoom);
        _reverseGeocode(point);
        _pinBounceCtrl.forward(from: 0);
      }
    } catch (e) {
      // Location unavailable — use Egypt default
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _reverseGeocode(LatLng point) async {
    _geocodeDebounce?.cancel();
    _geocodeDebounce = Timer(const Duration(milliseconds: 600), () async {
      if (!mounted) return;
      setState(() => _isGeocoding = true);
      try {
        final placemarks = await placemarkFromCoordinates(
          point.latitude,
          point.longitude,
        );

        if (placemarks.isNotEmpty && mounted) {
          final p = placemarks.first;
          
          final country = p.country;
          final city = p.administrativeArea ?? p.locality;
          final area = p.subLocality ?? p.subAdministrativeArea;
          final street = p.street ?? p.thoroughfare;
          final building = p.subThoroughfare;

          // Build human-readable address: Country, City, Area, Street, Building
          final parts = <String>[];
          if (country != null && country.isNotEmpty) parts.add(country);
          if (city != null && city.isNotEmpty) parts.add(city);
          if (area != null && area.isNotEmpty) parts.add(area);
          if (street != null && street.isNotEmpty) parts.add(street);
          if (building != null && building.isNotEmpty) parts.add('مبنى $building');

          final addressStr = parts.isNotEmpty ? parts.join('، ') : 'عنوان غير محدد';

          setState(() {
            _formattedAddress = addressStr;
            _country = country;
            _city = city;
            _area = area;
            _street = street;
            _building = building;
          });
        }
      } catch (e) {
        // Offline or Geocoding failed
        if (mounted) {
          setState(() {
            _formattedAddress = 'عنوان غير محدد';
            _country = null;
            _city = null;
            _area = null;
            _street = null;
            _building = null;
          });
        }
      } finally {
        if (mounted) setState(() => _isGeocoding = false);
      }
    });
  }

  void _showPermissionDeniedDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('الموقع مرفوض', style: AppTypography.titleLarge),
        content: Text(
          'تم رفض الوصول للموقع بشكل دائم. يمكنك اختيار موقعك يدوياً على الخريطة أو تفعيل الإذن من الإعدادات.',
          style: AppTypography.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('حسناً', style: AppTypography.labelLarge),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Geolocator.openAppSettings();
            },
            child: Text(
              'الإعدادات',
              style: AppTypography.labelLarge
                  .copyWith(color: AppColors.electricBlue),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Confirm & Return ────────────────────────────────────────────────

  void _confirmLocation() {
    Navigator.of(context).pop(MapPickerResult(
      latitude: _pickedPoint.latitude,
      longitude: _pickedPoint.longitude,
      formattedAddress: _formattedAddress,
      country: _country,
      city: _city,
      area: _area,
      street: _street,
      building: _building,
    ));
  }

  // ─── Build ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          // ── Map ──────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _pickedPoint,
              initialZoom: _defaultZoom,
              onTap: (tapPosition, point) {
                setState(() => _pickedPoint = point);
                _reverseGeocode(point);
                _pinBounceCtrl.forward(from: 0);
              },
              onPointerDown: (event, point) {},
              onPointerUp: (event, point) {},
            ),
            children: [
              // OpenStreetMap dark-style tiles
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.talabatk.app',
                retinaMode:
                    MediaQuery.devicePixelRatioOf(context) > 1,
              ),
            ],
          ),

          // ── Centred Pin ──────────────────────────────────────────────
          Center(
            child: AnimatedBuilder(
              animation: _pinBounce,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, _pinBounce.value - 28),
                child: child,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricBlue.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  // Pin shadow
                  Container(
                    width: 10,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Location button ──────────────────────────────────────────
          Positioned(
            top: MediaQuery.paddingOf(context).top + 72,
            right: 16,
            child: _buildLocationButton(),
          ),

          // ── Bottom Address Card ──────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildAddressCard(),
          ),

          // ── Geocoding overlay ─────────────────────────────────────────
          if (_isGeocoding)
            Positioned(
              bottom: 200,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.electricBlue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('جاري تحديد العنوان...',
                          style: AppTypography.caption),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.9),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary, size: 18),
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'اختر موقع التوصيل',
          style: AppTypography.titleMedium,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildLocationButton() {
    return GestureDetector(
      onTap: _isLocating ? null : _getCurrentLocation,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
            ),
          ],
        ),
        child: _isLocating
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.electricBlue,
                ),
              )
            : const Icon(Icons.my_location_rounded,
                color: AppColors.electricBlue, size: 22),
      ),
    );
  }

  Widget _buildAddressCard() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.paddingOf(context).bottom + 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Location pin row
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.location_on_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isGeocoding ? 'جاري التحديد...' : _formattedAddress,
                      style: AppTypography.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_area != null || _city != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        [_area, _city]
                            .where((s) => s != null && s.isNotEmpty)
                            .join('، '),
                        style: AppTypography.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          AppButton(
            label: 'تأكيد الموقع',
            isLoading: _isGeocoding,
            enabled: !_isGeocoding,
            onPressed: !_isGeocoding ? _confirmLocation : null,
            icon: const Icon(Icons.check_rounded,
                color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}
