import 'package:get/get.dart';
import '../../presentation/views/splash/splash_view.dart';
import '../../presentation/views/auth/login_view.dart';
import '../../presentation/views/auth/register_view.dart';
import '../../presentation/views/main_navigation/main_navigation_view.dart';
import '../../presentation/views/services/services_view.dart';
import '../../presentation/views/appointments/appointments_view.dart';
import '../../presentation/views/profile/profile_view.dart';
import 'app_routes.dart';
import '../bindings/auth_binding.dart';
import '../bindings/services_binding.dart';
import '../bindings/appointments_binding.dart';
import '../bindings/booking_binding.dart';
import '../bindings/payment_methods_binding.dart';
import '../bindings/main_navigation_binding.dart';
import '../../presentation/views/booking/booking_view.dart';
import '../../presentation/views/payment_methods/payment_methods_view.dart';
import '../../presentation/views/history/history_view.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const MainNavigationView(),
      binding: MainNavigationBinding(),
    ),
    GetPage(
      name: AppRoutes.services,
      page: () => const ServicesView(),
      binding: ServicesBinding(),
    ),
    GetPage(
      name: AppRoutes.appointments,
      page: () => const AppointmentsView(),
      binding: AppointmentsBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
    ),
    GetPage(
      name: AppRoutes.booking,
      page: () => const BookingView(),
      binding: BookingBinding(),
    ),
    GetPage(
      name: AppRoutes.paymentMethods,
      page: () => const PaymentMethodsView(),
      binding: PaymentMethodsBinding(),
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryView(),
    ),
  ];
}

