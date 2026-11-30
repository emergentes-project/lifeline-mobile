import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeline_mobile/features/auth/data/remote/profile_api_service.dart';
import 'package:lifeline_mobile/features/auth/domain/models/authenticated_user.dart';
import 'package:lifeline_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:lifeline_mobile/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:lifeline_mobile/features/auth/presentation/profile_page.dart';

void main() {
  test('describes every professional verification state', () {
    expect(medicalVerificationLabel('APPROVED'), 'Identificación verificada');
    expect(medicalVerificationLabel('PENDING'), 'Verificación en revisión');
    expect(medicalVerificationLabel('REJECTED'), 'Identificación por corregir');
  });

  testWidgets('keeps account visible when medical profile request fails', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthCubit(_MedicalAuthRepository());
    addTearDown(auth.close);
    await auth.signIn('doctor@example.com', 'secret');
    final api = ProfileApiService(
      MockClient((request) async {
        if (request.url.path == '/api/v1/users/me') {
          return http.Response(
            jsonEncode({
              'email': 'doctor@example.com',
              'firstName': 'Lucía',
              'lastName': 'Torres',
              'phone': '999111222',
            }),
            200,
          );
        }
        return http.Response('', 500);
      }),
    );

    await tester.pumpWidget(
      RepositoryProvider.value(
        value: api,
        child: BlocProvider.value(
          value: auth,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: const ProfilePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lucía Torres'), findsOneWidget);
    expect(find.text('Algunos datos no se pudieron cargar'), findsOneWidget);
    expect(find.text('No se pudo cargar el perfil'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _MedicalAuthRepository implements AuthRepository {
  static const user = AuthenticatedUser(
    id: 'medical-user',
    email: 'doctor@example.com',
    firstName: 'María',
    lastName: 'Salas',
    role: 'MEDICAL_PROFESSIONAL',
    token: 'token',
  );

  @override
  Future<AuthenticatedUser> signIn(String email, String password) async => user;
  @override
  Future<AuthenticatedUser> registerCitizen(Map<String, dynamic> data) =>
      throw UnimplementedError();
  @override
  Future<AuthenticatedUser> registerMedicalProfessional(
    Map<String, dynamic> data,
  ) => throw UnimplementedError();
  @override
  Future<AuthenticatedUser?> restoreSession() async => user;
  @override
  Future<bool> unlock(String password) async => true;
  @override
  Future<void> updateSavedUser(AuthenticatedUser user) async {}
  @override
  Future<void> signOut() async {}
}
