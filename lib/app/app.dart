import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/blocs/auth_cubit.dart';
import '../features/auth/presentation/blocs/auth_state.dart';
import '../features/auth/presentation/entry_page.dart';
import '../features/auth/presentation/locked_page.dart';
import '../features/cases/presentation/cases_page.dart';
import '../features/consultation/application/consultation_owner.dart';
import '../features/consultation/application/consultation_sync_service.dart';
import '../features/consultation/application/consultation_sync_coordinator.dart';
import '../features/notifications/application/delivery_confirmation_notices.dart';
import '../features/consultation/data/local/local_consultation_repository.dart';
import '../features/consultation/presentation/consultation_form_page.dart';

class LifelineApp extends StatefulWidget {
  const LifelineApp({super.key});

  @override
  State<LifelineApp> createState() => _LifelineAppState();
}

class _LifelineAppState extends State<LifelineApp> with WidgetsBindingObserver {
  final navigatorKey = GlobalKey<NavigatorState>();
  ConsultationSyncCoordinator? _syncCoordinator;
  StreamSubscription<({String ownerKey, bool needsSync})>? _noticeChanges;
  StreamSubscription<AuthState>? _noticeAuth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startSynchronization();
    });
  }

  void _startSynchronization() {
    if (!mounted) return;
    final repository = _provided<LocalConsultationRepository>(context);
    final sync = _provided<ConsultationSyncService>(context);
    if (repository == null || sync == null) return;
    final auth = context.read<AuthCubit>();
    _syncCoordinator = ConsultationSyncCoordinator(
      repository: repository,
      sync: sync,
      currentAuth: () => auth.state,
      authChanges: auth.stream,
      connectivityChanges: Connectivity().onConnectivityChanged.map(
        (states) => states.any((value) => value != ConnectivityResult.none),
      ),
      onSynced: (snapshot, before, after) async {
        if (!mounted ||
            consultationOwnerKey(auth.state) !=
                consultationOwnerKey(snapshot)) {
          return;
        }
        await _provided<DeliveryConfirmationNotices>(
          context,
        )?.announce(before, after);
      },
    );
    _noticeChanges = repository.changes.listen((change) {
      final current = auth.state;
      if (current.status != AuthStatus.guest &&
          current.status != AuthStatus.authenticated) {
        return;
      }
      if (change.ownerKey == consultationOwnerKey(current)) {
        unawaited(_announceLocal());
      }
    });
    _noticeAuth = auth.stream.listen((_) => unawaited(_announceLocal()));
    unawaited(_announceLocal());
    _syncCoordinator!.start();
    unawaited(
      Connectivity()
          .checkConnectivity()
          .then<void>((states) {
            _syncCoordinator?.setOnline(
              states.any((value) => value != ConnectivityResult.none),
            );
          })
          .catchError((Object _) {}),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncCoordinator?.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_syncCoordinator?.dispose() ?? Future<void>.value());
    unawaited(_noticeChanges?.cancel() ?? Future<void>.value());
    unawaited(_noticeAuth?.cancel() ?? Future<void>.value());
    super.dispose();
  }

  Future<void> _announceLocal() async {
    if (!mounted) return;
    final auth = context.read<AuthCubit>();
    final snapshot = auth.state;
    if (snapshot.status != AuthStatus.guest &&
        snapshot.status != AuthStatus.authenticated) {
      return;
    }
    final repository = _provided<LocalConsultationRepository>(context);
    final notices = _provided<DeliveryConfirmationNotices>(context);
    if (repository == null || notices == null) return;
    final owner = consultationOwnerKey(snapshot);
    try {
      final rows = await repository.list(ownerKey: owner);
      if (!mounted || consultationOwnerKey(auth.state) != owner) return;
      await notices.announce(const [], rows);
    } catch (_) {
      // A notification failure leaves the saved consultation available for retry.
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigatorKey,
    title: 'Lifeline',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.loading:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.busy:
            if (state.user != null) return const LockedPage();
            return const EntryPage();
          case AuthStatus.signedOut:
            return const EntryPage();
          case AuthStatus.locked:
            return const LockedPage();
          case AuthStatus.authenticated:
            return _CurrentHome(
              userId: state.user!.id,
              role: state.user!.role,
              guest: false,
            );
          case AuthStatus.guest:
            return const _CurrentHome(
              userId: 'guest',
              role: 'CITIZEN',
              guest: true,
            );
        }
      },
    ),
  );
}

class _CurrentHome extends StatelessWidget {
  const _CurrentHome({
    required this.userId,
    required this.role,
    required this.guest,
  });
  final String userId, role;
  final bool guest;
  @override
  Widget build(BuildContext context) => role == 'CITIZEN'
      ? ConsultationFormPage(key: ValueKey(userId), guest: guest)
      : const CasesPage(citizen: false);
}

T? _provided<T>(BuildContext context) {
  try {
    return context.read<T>();
  } on ProviderNotFoundException {
    return null;
  }
}
