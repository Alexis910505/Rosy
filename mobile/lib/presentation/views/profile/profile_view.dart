import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/api_constants.dart';
import '../../controllers/profile/profile_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String? _userRole;
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final storage = Get.find<StorageService>();
    final role = await storage.getUserRole();
    if (mounted) {
      setState(() {
        _userRole = role;
        _isLoadingRole = false;
      });
    }
  }

  String _getRoleLabel(String? role) {
    switch (role) {
      case 'employee':
        return 'Empleado';
      case 'customer':
        return 'Cliente';
      case 'admin':
        return 'Administrador';
      case 'moderator':
        return 'Moderador';
      default:
        return 'Usuario';
    }
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'employee':
        return Colors.blue;
      case 'customer':
        return Colors.pink;
      case 'admin':
        return Colors.purple;
      case 'moderator':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());
    final storage = Get.find<StorageService>();
    final isEmployee = _userRole == 'employee';
    final isCustomer = _userRole == 'customer';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.pink.shade50,
              Colors.purple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar personalizado
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.shade100.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Text(
                      'Perfil',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink.shade700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: Colors.pink.shade600,
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Información de la agencia
                      if (controller.business.value != null)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.pink.shade100,
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                // Logo de la agencia con gradiente
                                Container(
                                  width: 70,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors:
                                          controller.business.value!.logoUrl !=
                                                  null
                                              ? [
                                                  Colors.transparent,
                                                  Colors.transparent,
                                                ]
                                              : [
                                                  Colors.pink.shade300,
                                                  Colors.purple.shade300,
                                                ],
                                    ),
                                    image: controller.business.value!.logoUrl !=
                                            null
                                        ? DecorationImage(
                                            image: NetworkImage(
                                              ApiConstants.getImageUrl(
                                                controller
                                                    .business.value!.logoUrl,
                                              ),
                                            ),
                                            fit: BoxFit.cover,
                                          )
                                        : null,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.pink.shade200
                                            .withValues(alpha: 0.4),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child:
                                      controller.business.value!.logoUrl == null
                                          ? Icon(
                                              Icons.business,
                                              size: 35,
                                              color: Colors.white,
                                            )
                                          : null,
                                ),
                                const SizedBox(width: 16),
                                // Nombre de la agencia
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        controller.business.value!.name,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.pink.shade700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      if (controller.business.value?.code !=
                                          null) ...[
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.pink.shade50,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.pink.shade200,
                                              width: 1,
                                            ),
                                          ),
                                          child: Text(
                                            'Código: ${controller.business.value!.code}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.pink.shade700,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      // Información del usuario
                      if (controller.user.value != null)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purple.shade100,
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                // Avatar con gradiente
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.pink.shade400,
                                        Colors.purple.shade400,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.pink.shade300
                                            .withValues(alpha: 0.4),
                                        blurRadius: 15,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Información del usuario
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        controller.user.value!.name,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey.shade800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            controller.user.value!.email != null
                                                ? Icons.email_outlined
                                                : Icons.phone_outlined,
                                            size: 14,
                                            color: Colors.grey.shade600,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            controller.user.value!.email ??
                                                controller.user.value!.phone ??
                                                'Sin contacto',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (!_isLoadingRole && _userRole != null) ...[
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getRoleColor(_userRole).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: _getRoleColor(_userRole).withValues(alpha: 0.3),
                                              width: 1,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isEmployee ? Icons.badge : Icons.person,
                                                size: 14,
                                                color: _getRoleColor(_userRole),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _getRoleLabel(_userRole),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: _getRoleColor(_userRole),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      // Historial de citas completadas
                      _buildActionCard(
                        icon: Icons.history,
                        title: isEmployee ? 'Historial de Citas' : 'Historial de Citas',
                        subtitle: isEmployee 
                            ? 'Ver todas tus citas atendidas' 
                            : 'Ver todas tus citas completadas',
                        gradient: [Colors.blue.shade400, Colors.cyan.shade400],
                        onTap: () {
                          Get.toNamed('/history');
                        },
                      ),
                      const SizedBox(height: 20),
                      // Métodos de pago - Solo para clientes
                      if (isCustomer)
                        _buildActionCard(
                          icon: Icons.payment,
                          title: 'Métodos de Pago',
                          subtitle: 'Gestiona tus tarjetas guardadas',
                          gradient: [
                            Colors.pink.shade400,
                            Colors.purple.shade400
                          ],
                          onTap: () {
                            Get.toNamed('/payment-methods');
                          },
                        ),
                      if (isCustomer) const SizedBox(height: 20),
                      const SizedBox(height: 16),
                      // Botón de cerrar sesión
                      _buildActionCard(
                        icon: Icons.logout,
                        title: 'Cerrar Sesión',
                        subtitle: 'Salir de tu cuenta',
                        gradient: [Colors.red.shade400, Colors.orange.shade400],
                        onTap: () async {
                          await storage.clearAll();
                          Get.offAllNamed(AppRoutes.login);
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Construir card de acción
  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradient,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: gradient[0].withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey.shade400,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
