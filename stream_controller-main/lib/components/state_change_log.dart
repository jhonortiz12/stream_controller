import 'package:flutter/material.dart';
import 'package:stream_controller/services/user_state_service.dart';

class StateChangeLog extends StatelessWidget {
  final UserStateService userStateService;

  const StateChangeLog({
    super.key,
    required this.userStateService,
  });

  String _getChangeTypeText(StateChangeType type) {
    switch (type) {
      case StateChangeType.status:
        return 'Estado';
      case StateChangeType.location:
        return 'Ubicación';
      case StateChangeType.profile:
        return 'Perfil';
      case StateChangeType.activity:
        return 'Actividad';
    }
  }

  IconData _getChangeTypeIcon(StateChangeType type) {
    switch (type) {
      case StateChangeType.status:
        return Icons.circle;
      case StateChangeType.location:
        return Icons.location_on;
      case StateChangeType.profile:
        return Icons.person;
      case StateChangeType.activity:
        return Icons.play_circle_outline;
    }
  }

  Color _getChangeTypeColor(StateChangeType type) {
    switch (type) {
      case StateChangeType.status:
        return Colors.green;
      case StateChangeType.location:
        return Colors.red;
      case StateChangeType.profile:
        return Colors.blue;
      case StateChangeType.activity:
        return Colors.orange;
    }
  }

  String _formatValue(dynamic value) {
    if (value == null) return 'N/A';
    if (value is UserStatus) {
      switch (value) {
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
    if (value is UserLocation) {
      return value.address;
    }
    if (value is UserProfile) {
      return value.name;
    }
    if (value is UserActivity) {
      return value.activity;
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<StateChange>(
      stream: userStateService.stateChangeStream,
      builder: (context, snapshot) {
        return Card(
          elevation: 2,
          margin: EdgeInsets.all(16),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: Colors.purple,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Historial de Cambios',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: StreamBuilder<StateChange>(
                    stream: userStateService.stateChangeStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final change = snapshot.data!;
                        return ListView(
                          padding: EdgeInsets.all(12),
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _getChangeTypeColor(change.type).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _getChangeTypeColor(change.type).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        _getChangeTypeIcon(change.type),
                                        color: _getChangeTypeColor(change.type),
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        _getChangeTypeText(change.type),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: _getChangeTypeColor(change.type),
                                        ),
                                      ),
                                      Spacer(),
                                      Text(
                                        _formatDateTime(change.timestamp),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        'De: ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          _formatValue(change.oldValue),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'A: ',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          _formatValue(change.newValue),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: _getChangeTypeColor(change.type),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      } else {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history,
                                color: Colors.grey[400],
                                size: 48,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No hay cambios registrados',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Hace un momento';
    } else if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} minutos';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} horas';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
