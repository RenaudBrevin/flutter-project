import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
    ],
  );


  Stream<User?> get authStateChanges => _auth.authStateChanges();
  

  User? get currentUser => _auth.currentUser;
  

  bool get isLoggedIn => currentUser != null;


  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Stocker les informations de manière sécurisée
      await _secureStorage.write(key: 'user_email', value: email);
      
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }


  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Stocker les informations de manière sécurisée
      await _secureStorage.write(key: 'user_email', value: email);
      
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }


  /// Connexion avec Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Déclencher le flux d'authentification Google
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // L'utilisateur a annulé la connexion
        throw Exception('Connexion Google annulée');
      }

      // Obtenir les détails d'authentification de la demande
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Créer une nouvelle credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Une fois connecté, retourner UserCredential
      final userCredential = await _auth.signInWithCredential(credential);
      
      // Stocker l'email de l'utilisateur
      if (userCredential.user?.email != null) {
        await _secureStorage.write(key: 'user_email', value: userCredential.user!.email!);
      }
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Gérer spécifiquement l'erreur People API
      if (e.toString().contains('People API')) {
        throw Exception('Connexion Google réussie mais API People non disponible. Cela n\'affecte pas la connexion.');
      }
      throw Exception('Erreur lors de la connexion Google : $e');
    }
  }

  Future<void> signOut() async {
    await _secureStorage.deleteAll();
    await _googleSignIn.signOut();
    await _auth.signOut();
  }


  Future<String?> getStoredEmail() async {
    return await _secureStorage.read(key: 'user_email');
  }


  User? getCurrentUser() {
    return _auth.currentUser;
  }


  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Le mot de passe est trop faible.';
      case 'email-already-in-use':
        return 'Un compte existe déjà avec cette adresse email.';
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cette adresse email.';
      case 'wrong-password':
        return 'Mot de passe incorrect.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      case 'user-disabled':
        return 'Ce compte utilisateur a été désactivé.';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard.';
      default:
        return 'Une erreur est survenue : ${e.message}';
    }
  }
}