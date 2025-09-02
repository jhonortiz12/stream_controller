import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stream_controller/components/user_status_indicator.dart';
import 'package:stream_controller/components/user_profile_card.dart';
import 'package:stream_controller/components/user_location_widget.dart';
import 'package:stream_controller/components/user_activity_widget.dart';
import 'package:stream_controller/components/state_change_log.dart';
import 'package:stream_controller/services/user_state_service.dart';

class UserStateScreen extends StatefulWidget {
  const UserStateScreen({super.key});

  @override
  State<UserStateScreen> createState() => _UserStateScreenState();
}

class _UserStateScreenState extends State<UserStateScreen> {
  final UserStateService _userStateService = UserStateService();
  Timer? _autoChangeTimer;
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    
    // Inicializar con datos de ejemplo
    _userStateService.initializeWithSampleData();
    
    // Iniciar cambios automáticos de estado
    _userStateService.startAutoStateChanges();
    
    // Iniciar cambios automáticos de ubicación
    _userStateService.simulateLocationChanges();
  }

  @override
  void dispose() {
    _autoChangeTimer?.cancel();
    _locationTimer?.cancel();
    _userStateService.dispose();
    super.dispose();
  }

  void _showStatusChangeDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cambiar Estado'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: UserStatus.values.map((status) {
              return ListTile(
                leading: Icon(
                  _getStatusIcon(status),
                  color: _getStatusColor(status),
                ),
                title: Text(_getStatusText(status)),
                onTap: () {
                  _userStateService.updateStatus(status);
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  void _showActivityChangeDialog() {
    final activities = [
      'Navegando en la app',
      'Escribiendo mensaje',
      'Revisando notificaciones',
      'Configurando perfil',
      'Explorando contenido',
      'En reunión',
      'Descansando',
      'Trabajando',
    ];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cambiar Actividad'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: activities.map((activity) {
              return ListTile(
                leading: Icon(Icons.play_circle_outline, color: Colors.blue),
                title: Text(activity),
                onTap: () {
                  _userStateService.updateActivity(UserActivity(
                    activity: activity,
                    timestamp: DateTime.now(),
                    metadata: {'source': 'manual_change'},
                  ));
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(UserStatus status) {
    switch (status) {
      case UserStatus.online:
        return Colors.green;
      case UserStatus.offline:
        return Colors.grey;
      case UserStatus.away:
        return Colors.orange;
      case UserStatus.busy:
        return Colors.red;
      case UserStatus.doNotDisturb:
        return Colors.purple;
    }
  }

  IconData _getStatusIcon(UserStatus status) {
    switch (status) {
      case UserStatus.online:
        return Icons.circle;
      case UserStatus.offline:
        return Icons.circle_outlined;
      case UserStatus.away:
        return Icons.access_time;
      case UserStatus.busy:
        return Icons.do_not_disturb;
      case UserStatus.doNotDisturb:
        return Icons.do_not_disturb_on;
    }
  }

  String _getStatusText(UserStatus status) {
    switch (status) {
      case UserStatus.online:
        return 'En línea';
      case UserStatus.offline:
        return 'Desconectado';
      case UserStatus.away:
        return 'Ausente';
      case UserStatus.busy:
        return 'Ocupado';
      case UserStatus.doNotDisturb:
        return 'No molestar';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sistema de Estados de Usuario'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          // Indicador de estado en la barra de navegación
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: UserStatusIndicator(userStateService: _userStateService),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Tarjeta de perfil del usuario
            UserProfileCard(userStateService: _userStateService),
            
            // Widget de ubicación
            UserLocationWidget(userStateService: _userStateService),
            
            // Widget de actividad
            UserActivityWidget(userStateService: _userStateService),
            
            // Historial de cambios
            StateChangeLog(userStateService: _userStateService),
            
            // Botones de control
            Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showStatusChangeDialog,
                      icon: Icon(Icons.circle),
                      label: Text('Cambiar Estado'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _showActivityChangeDialog,
                      icon: Icon(Icons.play_circle_outline),
                      label: Text('Cambiar Actividad'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Información adicional
            Container(
              margin: EdgeInsets.all(16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Información del Sistema',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Los cambios de estado se simulan automáticamente cada 5 segundos',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                  Text(
                    '• Los cambios de ubicación se simulan cada 10 segundos',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                  Text(
                    '• Todos los widgets se actualizan en tiempo real usando StreamController',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                  Text(
                    '• Puedes cambiar manualmente el estado y la actividad usando los botones',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
