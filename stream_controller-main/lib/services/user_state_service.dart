import 'dart:async';

// Enum para definir los diferentes estados del usuario
enum UserStatus {
  online,
  offline,
  away,
  busy,
  doNotDisturb,
}

// Enum para definir el tipo de cambio de estado
enum StateChangeType {
  status,
  location,
  profile,
  activity,
}

// Clase para representar la ubicación del usuario
class UserLocation {
  final double latitude;
  final double longitude;
  final String address;
  final DateTime timestamp;

  UserLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'UserLocation(lat: $latitude, lng: $longitude, address: $address)';
  }
}

// Clase para representar el perfil del usuario
class UserProfile {
  final String name;
  final String email;
  final String avatar;
  final String bio;
  final DateTime lastUpdated;

  UserProfile({
    required this.name,
    required this.email,
    required this.avatar,
    required this.bio,
    required this.lastUpdated,
  });

  @override
  String toString() {
    return 'UserProfile(name: $name, email: $email)';
  }
}

// Clase para representar la actividad del usuario
class UserActivity {
  final String activity;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  UserActivity({
    required this.activity,
    required this.timestamp,
    required this.metadata,
  });

  @override
  String toString() {
    return 'UserActivity(activity: $activity, timestamp: $timestamp)';
  }
}

// Clase para representar un cambio de estado
class StateChange {
  final StateChangeType type;
  final dynamic oldValue;
  final dynamic newValue;
  final DateTime timestamp;

  StateChange({
    required this.type,
    required this.oldValue,
    required this.newValue,
    required this.timestamp,
  });

  @override
  String toString() {
    return 'StateChange(type: $type, old: $oldValue, new: $newValue)';
  }
}

class UserStateService {
  // StreamControllers para diferentes tipos de estado
  final StreamController<UserStatus> _statusController = 
      StreamController<UserStatus>.broadcast();
  final StreamController<UserLocation> _locationController = 
      StreamController<UserLocation>.broadcast();
  final StreamController<UserProfile> _profileController = 
      StreamController<UserProfile>.broadcast();
  final StreamController<UserActivity> _activityController = 
      StreamController<UserActivity>.broadcast();
  final StreamController<StateChange> _stateChangeController = 
      StreamController<StateChange>.broadcast();

  // Estado actual del usuario
  UserStatus _currentStatus = UserStatus.offline;
  UserLocation? _currentLocation;
  UserProfile? _currentProfile;
  UserActivity? _currentActivity;

  // Getters para los streams
  Stream<UserStatus> get statusStream => _statusController.stream;
  Stream<UserLocation> get locationStream => _locationController.stream;
  Stream<UserProfile> get profileStream => _profileController.stream;
  Stream<UserActivity> get activityStream => _activityController.stream;
  Stream<StateChange> get stateChangeStream => _stateChangeController.stream;

  // Getters para el estado actual
  UserStatus get currentStatus => _currentStatus;
  UserLocation? get currentLocation => _currentLocation;
  UserProfile? get currentProfile => _currentProfile;
  UserActivity? get currentActivity => _currentActivity;

  // Método para cambiar el estado del usuario
  void updateStatus(UserStatus newStatus) {
    if (_currentStatus != newStatus) {
      final oldStatus = _currentStatus;
      _currentStatus = newStatus;
      
      // Emitir el nuevo estado
      _statusController.add(newStatus);
      
      // Emitir el cambio de estado
      _stateChangeController.add(StateChange(
        type: StateChangeType.status,
        oldValue: oldStatus,
        newValue: newStatus,
        timestamp: DateTime.now(),
      ));
    }
  }

  // Método para actualizar la ubicación
  void updateLocation(UserLocation newLocation) {
    final oldLocation = _currentLocation;
    _currentLocation = newLocation;
    
    // Emitir la nueva ubicación
    _locationController.add(newLocation);
    
    // Emitir el cambio de estado
    _stateChangeController.add(StateChange(
      type: StateChangeType.location,
      oldValue: oldLocation,
      newValue: newLocation,
      timestamp: DateTime.now(),
    ));
  }

  // Método para actualizar el perfil
  void updateProfile(UserProfile newProfile) {
    final oldProfile = _currentProfile;
    _currentProfile = newProfile;
    
    // Emitir el nuevo perfil
    _profileController.add(newProfile);
    
    // Emitir el cambio de estado
    _stateChangeController.add(StateChange(
      type: StateChangeType.profile,
      oldValue: oldProfile,
      newValue: newProfile,
      timestamp: DateTime.now(),
    ));
  }

  // Método para actualizar la actividad
  void updateActivity(UserActivity newActivity) {
    final oldActivity = _currentActivity;
    _currentActivity = newActivity;
    
    // Emitir la nueva actividad
    _activityController.add(newActivity);
    
    // Emitir el cambio de estado
    _stateChangeController.add(StateChange(
      type: StateChangeType.activity,
      oldValue: oldActivity,
      newValue: newActivity,
      timestamp: DateTime.now(),
    ));
  }

  // Método para simular cambios automáticos de estado
  void startAutoStateChanges() {
    Timer.periodic(Duration(seconds: 5), (timer) {
      // Simular cambios aleatorios de estado
      final random = DateTime.now().millisecond;
      if (random % 3 == 0) {
        final statuses = UserStatus.values;
        final randomStatus = statuses[random % statuses.length];
        updateStatus(randomStatus);
      }
      
      if (random % 4 == 0 && _currentProfile != null) {
        // Simular cambio de actividad
        final activities = [
          'Navegando en la app',
          'Escribiendo mensaje',
          'Revisando notificaciones',
          'Configurando perfil',
          'Explorando contenido',
        ];
        final randomActivity = activities[random % activities.length];
        updateActivity(UserActivity(
          activity: randomActivity,
          timestamp: DateTime.now(),
          metadata: {'source': 'auto_simulation'},
        ));
      }
    });
  }

  // Método para simular cambios de ubicación
  void simulateLocationChanges() {
    Timer.periodic(Duration(seconds: 10), (timer) {
      final locations = [
        UserLocation(
          latitude: 19.4326 + (DateTime.now().millisecond % 100) / 1000,
          longitude: -99.1332 + (DateTime.now().millisecond % 100) / 1000,
          address: 'Ciudad de México, México',
          timestamp: DateTime.now(),
        ),
        UserLocation(
          latitude: 40.7128 + (DateTime.now().millisecond % 100) / 1000,
          longitude: -74.0060 + (DateTime.now().millisecond % 100) / 1000,
          address: 'Nueva York, Estados Unidos',
          timestamp: DateTime.now(),
        ),
        UserLocation(
          latitude: 51.5074 + (DateTime.now().millisecond % 100) / 1000,
          longitude: -0.1278 + (DateTime.now().millisecond % 100) / 1000,
          address: 'Londres, Reino Unido',
          timestamp: DateTime.now(),
        ),
      ];
      
      final randomLocation = locations[DateTime.now().millisecond % locations.length];
      updateLocation(randomLocation);
    });
  }

  // Método para inicializar con datos de ejemplo
  void initializeWithSampleData() {
    // Establecer perfil inicial
    updateProfile(UserProfile(
      name: 'Juan Pérez',
      email: 'juan.perez@email.com',
      avatar: 'https://via.placeholder.com/150',
      bio: 'Desarrollador Flutter apasionado por la tecnología',
      lastUpdated: DateTime.now(),
    ));

    // Establecer ubicación inicial
    updateLocation(UserLocation(
      latitude: 19.4326,
      longitude: -99.1332,
      address: 'Ciudad de México, México',
      timestamp: DateTime.now(),
    ));

    // Establecer estado inicial
    updateStatus(UserStatus.online);

    // Establecer actividad inicial
    updateActivity(UserActivity(
      activity: 'Iniciando sesión',
      timestamp: DateTime.now(),
      metadata: {'source': 'initialization'},
    ));
  }

  // Método para limpiar recursos
  void dispose() {
    _statusController.close();
    _locationController.close();
    _profileController.close();
    _activityController.close();
    _stateChangeController.close();
  }
}

