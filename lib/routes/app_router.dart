import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/home_page.dart';
import '../pages/products_page.dart';
import '../pages/product_detail_page.dart';
import '../pages/cart_page.dart';
import '../pages/checkout_page.dart';
import '../pages/order_history_page.dart';
import '../pages/profile_page.dart';
import '../widgets/main_navigation_wrapper.dart';
import '../viewmodels/auth_viewmodel.dart';

class AppRouter {
  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
        final isLoggedIn = authViewModel.isLoggedIn;
        final isLoggingIn = state.matchedLocation == '/login' || 
                            state.matchedLocation == '/register';

        // Rediriger la route racine vers /home
        if (state.matchedLocation == '/') {
          return isLoggedIn ? '/home' : '/login';
        }

        if (!isLoggedIn && !isLoggingIn) {
          return '/login';
        }

        if (isLoggedIn && isLoggingIn) {
          return '/home';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/',
          redirect: (context, state) => '/home',
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: '/register',
          name: 'register', 
          builder: (context, state) => const RegisterPage(),
        ),
        
        ShellRoute(
          builder: (context, state, child) {
            return MainNavigationWrapper(
              location: state.matchedLocation,
              child: child,
            );
          },
          routes: [
            GoRoute(
              path: '/home',
              name: 'home',
              builder: (context, state) => const HomePage(),
            ),
            GoRoute(
              path: '/products',
              name: 'products',
              builder: (context, state) => const ProductsPage(),
            ),
            GoRoute(
              path: '/orders',
              name: 'orders',
              builder: (context, state) => const OrderHistoryPage(),
            ),
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
        
        GoRoute(
          path: '/product/:id',
          name: 'product-detail',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return ProductDetailPage(productId: id);
          },
        ),
        GoRoute(
          path: '/cart',
          name: 'cart',
          builder: (context, state) => const CartPage(),
        ),
        GoRoute(
          path: '/checkout',
          name: 'checkout',
          builder: (context, state) => const CheckoutPage(),
        ),
      ],
    );
  }
}