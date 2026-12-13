import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/map_preview.dart';
import '../../../../core/widgets/app_search_pulse.dart';
import '../providers/client_ride_controller.dart';
import '../../domain/entities/ride_request.dart';

class RequestSearchPage extends ConsumerStatefulWidget {
  const RequestSearchPage({super.key, required this.rideId});

  final String rideId;

  @override
  ConsumerState<RequestSearchPage> createState() => _RequestSearchPageState();
}

class _RequestSearchPageState extends ConsumerState<RequestSearchPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(clientRideControllerProvider.notifier)
          .watchRequest(widget.rideId);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ClientRideState>(clientRideControllerProvider, (previous, next) {
      final request = next.request;
      if (request?.id != widget.rideId) return;
      if (request?.status == RideStatus.accepted ||
          request?.status == RideStatus.onTheWay ||
          request?.status == RideStatus.arrived) {
        context.go('/ride/tracking/${request!.id}');
      } else if (request?.status == RideStatus.cancelled ||
          request?.status == RideStatus.completed) {
        context.go('/client/home');
      }
    });
    final state = ref.watch(clientRideControllerProvider);
    final request = state.request?.id == widget.rideId ? state.request : null;
    final canCancel = request == null ||
        request.status == RideStatus.searching ||
        request.status == RideStatus.accepted;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: MapPreview()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topLeft,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: () => context.go('/client/home'),
                    icon: const Icon(Icons.arrow_back, color: AppColors.text),
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.errorMessage == null)
                      const AppSearchPulse(
                        color: AppColors.green,
                      )
                    else
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.red,
                        size: 42,
                      ),
                    const SizedBox(height: 18),
                    Text(
                      state.errorMessage == null
                          ? 'Buscando conductor...'
                          : 'No se pudo actualizar la solicitud',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.errorMessage ??
                          'Te avisaremos cuando un conductor acepte el servicio.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    if (state.isLoading)
                      const CircularProgressIndicator()
                    else if (canCancel)
                      TextButton(
                        onPressed: () async {
                          try {
                            await ref
                                .read(clientRideControllerProvider.notifier)
                                .cancelRequest(widget.rideId);
                            if (context.mounted) context.go('/client/home');
                          } catch (_) {
                            if (!context.mounted) return;
                            final message = ref
                                    .read(clientRideControllerProvider)
                                    .errorMessage ??
                                'No se pudo cancelar la solicitud.';
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(message)),
                            );
                          }
                        },
                        child: const Text('Cancelar búsqueda'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
