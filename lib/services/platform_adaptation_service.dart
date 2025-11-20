import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

class PlatformAdaptationService {
  
  static bool get isWeb => kIsWeb;
  
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;
  
  static bool get isIOS => !kIsWeb && Platform.isIOS;
  
  static bool get isMobile => isAndroid || isIOS;
  
  static bool get isDesktop => !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  static Future<void> shareProduct(String productTitle, String productUrl) async {
    if (isWeb) {
      try {
        await Share.share(
          'Découvrez ce produit : $productTitle - $productUrl',
          subject: 'Super produit',
        );
      } catch (e) {
        print("Ca marche pas j'crois");
      }
    } else if (isAndroid || isIOS) {
      await Share.share(
        'Découvrez ce produit : $productTitle - $productUrl',
        subject: 'Super produit',
      );
    }
  }

  static Future<void> shareProductAndroid(String productTitle, String productDescription, String productPrice) async {
    if (isAndroid) {
      final shareText = '''
Produit

$productTitle
$productPrice

$productDescription

Téléchargez ma super appli pour découvrir plus de produits !
''';
      
      await Share.share(
        shareText,
        subject: 'Super produit depuis la boutique',
      );
    }
  }

  static bool get canInstallPWA => isWeb;
  
  static void showPWAInstallPrompt() {
    if (isWeb) {
      print('PWA install prompt disponible');
    }
  }

  static bool get shouldUseCupertinoStyle => isIOS;
  
  static String get iconExtension {
    if (isAndroid) return '.png';
    if (isIOS) return '.png';
    if (isWeb) return '.svg';
    return '.png';
  }

  /// Obtenir la taille d'écran optimale selon la plateforme
  static double getOptimalFontSize(double baseSize) {
    if (isWeb) return baseSize * 1.1; // Un peu plus grand sur web
    if (isAndroid) return baseSize;
    if (isIOS) return baseSize * 0.95; // Un peu plus petit sur iOS
    return baseSize;
  }

  static bool get hasBackGesture => isAndroid;
  
  static bool get isPWAMode => isWeb && (kDebugMode ? false : true);
}