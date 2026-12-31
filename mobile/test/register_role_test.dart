import 'package:decora/models/app_user.dart';
import 'package:decora/repositories/interfaces/auth_repository.dart';
import 'package:decora/viewmodels/auth_viewmodel.dart';
import 'package:decora/views/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Auth implements AuthRepository {
  UserRole? signedUpAs;
  @override
  AppUser? get currentUser => null;
  @override
  Stream<AppUser?> authStateChanges() => const Stream.empty();
  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    UserRole role = UserRole.client,
  }) async => signedUpAs = role;
  @override
  Future<void> signIn({required String email, required String password}) async {}
  @override
  Future<void> signInWithGoogle() async {}
  @override
  Future<void> sendPasswordResetEmail(String email) async {}
  @override
  Future<void> sendEmailVerification() async {}
  @override
  Future<bool> reloadAndCheckEmailVerified() async => false;
  @override
  Future<UserRole> fetchRole() async => UserRole.client;
  @override
  Future<String?> getIdToken() async => null;
  @override
  Future<void> signOut() async {}
}

void main() {
  Future<_Auth> open(WidgetTester tester) async {
    final auth = _Auth();
    await tester.binding.setSurfaceSize(const Size(900, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(auth),
        child: const MaterialApp(home: RegisterScreen()),
      ),
    );
    await tester.pumpAndSettle(); // laisse finir les animations d'entrée
    return auth;
  }

  testWidgets('l\'inscription propose les rôles Client et Vendeur, client par défaut', (tester) async {
    await open(tester);
    expect(find.text('Client'), findsOneWidget);
    expect(find.text('Vendeur'), findsOneWidget);
    expect(find.textContaining('aménager ma pièce'), findsOneWidget);
    await tester.tap(find.text('Vendeur'));
    await tester.pump();
    expect(find.textContaining('stock et les catalogues'), findsOneWidget);
  });

  testWidgets('le rôle choisi est envoyé à l\'inscription', (tester) async {
    final auth = await open(tester);
    await tester.tap(find.text('Vendeur'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextFormField, 'Nom complet'), 'Déco Fêtes');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'vendeur@exemple.test');
    await tester.enterText(find.widgetWithText(TextFormField, 'Mot de passe'), 'Motdepasse1!');
    await tester.enterText(find.widgetWithText(TextFormField, 'Confirmer le mot de passe'), 'Motdepasse1!');
    await tester.tap(find.text("S'inscrire"));
    await tester.pump();
    expect(auth.signedUpAs, UserRole.seller);
  });
}
