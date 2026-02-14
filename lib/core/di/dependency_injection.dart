import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';

// Data Sources
import '../../data/datasources/firebase_auth_datasource.dart';
import '../../data/datasources/firestore_datasource.dart';
import '../../data/datasources/local_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';

import '../../domain/repository/auth_repository.dart';
import '../../domain/repository/chat_repository.dart';
import '../../domain/repository/user_repository.dart';

import '../../presentation/controllers/auth_controller.dart';


// Repositories
import '../../data/repositories/chat_repository_impl.dart';
import '../../data/repositories/user_repository_impl.dart';

// Use Cases
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../../domain/usecases/user_usecases.dart';
//
// // Controllers
import '../../presentation/controllers/chat_controller.dart';
import '../../presentation/controllers/user_controller.dart';

final getIt = GetIt.instance;

Future<void> setupDependencyInjection() async {
  // External dependencies
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());

  // Data Sources
  getIt.registerLazySingleton<FirebaseAuthDataSource>(
        () => FirebaseAuthDataSourceImpl(getIt<FirebaseAuth>()),
  );

  getIt.registerLazySingleton<FirestoreDataSource>(
        () => FirestoreDataSourceImpl(getIt<FirebaseFirestore>()),
  );

  getIt.registerLazySingleton<LocalDataSource>(
        () => LocalDataSourceImpl(),
  );

  // Initialize local data source
  await getIt<LocalDataSource>().initialize();

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
      getIt<FirebaseAuthDataSource>(),
      getIt<FirestoreDataSource>(),
      getIt<LocalDataSource>(),
    ),
  );

  getIt.registerLazySingleton<UserRepository>(
        () => UserRepositoryImpl(
      getIt<FirestoreDataSource>(),
      getIt<LocalDataSource>(),
      getIt<Connectivity>(),
    ),
  );

  getIt.registerLazySingleton<ChatRepository>(
        () => ChatRepositoryImpl(
      getIt<FirestoreDataSource>(),
      getIt<LocalDataSource>(),
      getIt<Connectivity>(),
    ),
  );

  // Auth Use Cases
  getIt.registerLazySingleton(() => SignUpUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LoginUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => LogoutUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => GetCurrentUserUseCase(getIt<AuthRepository>()));
  getIt.registerLazySingleton(() => GetAuthStateChangesUseCase(getIt<AuthRepository>()));

  // User Use Cases
  getIt.registerLazySingleton(() => FetchUsersUseCase(getIt<UserRepository>()));
  getIt.registerLazySingleton(() => GetUserUseCase(getIt<UserRepository>()));
  getIt.registerLazySingleton(() => UpdateUserOnlineStatusUseCase(getIt<UserRepository>()));
  getIt.registerLazySingleton(() => SyncUsersUseCase(getIt<UserRepository>()));
  //
  // // Chat Use Cases
  getIt.registerLazySingleton(() => SendMessageUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => ListenToChatMessagesUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => GetChatMessagesUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => GetLastMessageUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => MarkMessagesAsReadUseCase(getIt<ChatRepository>()));
  getIt.registerLazySingleton(() => SyncPendingMessagesUseCase(getIt<ChatRepository>()));

  // Controllers (using factory to get new instance each time)
  getIt.registerFactory(() => AuthController());
  getIt.registerFactory(() => UserController());
  getIt.registerFactory(() => ChatController());
}
