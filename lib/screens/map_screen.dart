import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../services/location_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Pages 3–4: the map. Hider sees seekers live; seekers see the map
/// and their teammates, never the hider.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  static const _fallbackCentre = LatLng(13.0524, 80.2174);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final session = controller.session!;
    final me = session.players.firstWhere(
      (p) => p.id == controller.myId,
      orElse: () => session.hider,
    );

    final markers = <Marker>{};
    // Seekers are visible to the hider and to each other.
    for (final seeker in session.seekers) {
      final loc = seeker.location;
      if (loc == null) continue;
      markers.add(
        Marker(
          markerId: MarkerId(seeker.id),
          position: LatLng(loc.lat, loc.lng),
          infoWindow: InfoWindow(title: seeker.name),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed,
          ),
        ),
      );
    }
    // The hider's marker exists only on the hider's own device.
    if (controller.isHider && me.location != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('me'),
          position: LatLng(me.location!.lat, me.location!.lng),
          infoWindow: const InfoWindow(title: 'You (hiding)'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      );
    }

    final centre = me.location != null
        ? LatLng(me.location!.lat, me.location!.lng)
        : _fallbackCentre;

    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: centre, zoom: 14),
          markers: markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: false,
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Card(
            color: AppColors.navy,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.isHider ? 'HIDER' : 'SEEKER TEAM',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: controller.isHider
                                ? AppColors.teal
                                : AppColors.red,
                          ),
                        ),
                        Text(
                          controller.isHider
                              ? _nearestSeekerText(session, me)
                              : 'Hider location hidden',
                          style: const TextStyle(color: AppColors.grey),
                        ),
                      ],
                    ),
                  ),
                  if (controller.isHider)
                    PointsChip('★ ${session.hiderPoints} pts')
                  else
                    const PointsChip('Questions: unlimited'),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Card(
            color: AppColors.navy,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    controller.isHider ? 'Seekers live' : 'Team',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  for (final seeker in session.seekers)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          PlayerAvatar(seeker, radius: 14),
                          const SizedBox(width: 10),
                          Text(seeker.id == controller.myId
                              ? '${seeker.name} (you)'
                              : seeker.name),
                          const Spacer(),
                          Text(
                            _distanceText(me, seeker),
                            style: const TextStyle(color: AppColors.grey),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _nearestSeekerText(GameSession session, Player me) {
    if (me.location == null) return 'Seekers live below';
    double? nearest;
    for (final seeker in session.seekers) {
      if (seeker.location == null) continue;
      final d = LocationService.distanceMetres(me.location!, seeker.location!);
      if (nearest == null || d < nearest) nearest = d;
    }
    if (nearest == null) return 'No seeker locations yet';
    return 'Nearest seeker: ${LocationService.formatDistance(nearest)}';
  }

  String _distanceText(Player me, Player other) {
    if (me.location == null || other.location == null) return '—';
    if (me.id == other.id) return '';
    final d = LocationService.distanceMetres(me.location!, other.location!);
    return LocationService.formatDistance(d);
  }
}
