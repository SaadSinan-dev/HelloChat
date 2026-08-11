import 'package:get_it/get_it.dart';
import 'package:hello_chat/core/logging/app_logger.dart';
import 'package:hello_chat/features/calls/data/datasources/call_local_data_source.dart';
import 'package:hello_chat/features/calls/data/repositories/call_repository_impl.dart';
import 'package:hello_chat/features/calls/domain/repositories/call_repository.dart';
import 'package:hello_chat/features/calls/presentation/cubit/calls_cubit.dart';
import 'package:hello_chat/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:hello_chat/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:hello_chat/features/chat/domain/repositories/chat_repository.dart';
import 'package:hello_chat/features/chat/domain/usecases/delete_message.dart';
import 'package:hello_chat/features/chat/domain/usecases/get_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/manage_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/send_message.dart';
import 'package:hello_chat/features/chat/domain/usecases/start_direct_conversation.dart';
import 'package:hello_chat/features/chat/domain/usecases/watch_conversations.dart';
import 'package:hello_chat/features/chat/domain/usecases/watch_messages.dart';
import 'package:hello_chat/features/chat/presentation/conversations/cubit/conversations_cubit.dart';
import 'package:hello_chat/features/chat/presentation/thread/cubit/thread_cubit.dart';
import 'package:hello_chat/features/contacts/data/datasources/contact_local_data_source.dart';
import 'package:hello_chat/features/contacts/data/repositories/contact_repository_impl.dart';
import 'package:hello_chat/features/contacts/domain/repositories/contact_repository.dart';
import 'package:hello_chat/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:hello_chat/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:hello_chat/features/settings/domain/repositories/settings_repository.dart';
import 'package:hello_chat/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The composition root.
///
/// `getIt` is referenced here and in the router, and nowhere else. Every class
/// below this file receives its collaborators through its constructor, which is
/// what keeps them constructible in a test without any container at all.
final GetIt getIt = GetIt.instance;

/// Wires the object graph. Called once, from `bootstrap`, before `runApp`.
Future<void> configureDependencies() async {
  // Awaited rather than registered as an async singleton so that everything
  // downstream can depend on a ready instance instead of a Future.
  final preferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerLazySingleton<AppLogger>(DeveloperLogger.new)

    // --- Data sources ----------------------------------------------------
    // Singletons: the chat source owns the in-memory store and its change
    // stream, so a second instance would mean two disagreeing copies.
    ..registerLazySingleton<ChatLocalDataSource>(
      () => ChatLocalDataSourceImpl(
        preferences: getIt<SharedPreferences>(),
        logger: getIt<AppLogger>(),
      ),
      // Cancels the pending delivery-acknowledgement timers and closes the
      // change stream if the container is ever reset — which is what a widget
      // test that rebuilds the graph between cases does.
      dispose: (dataSource) => dataSource.dispose(),
    )
    ..registerLazySingleton<ContactLocalDataSource>(
      ContactLocalDataSourceImpl.new,
    )
    ..registerLazySingleton<CallLocalDataSource>(CallLocalDataSourceImpl.new)

    // --- Repositories ----------------------------------------------------
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositoryImpl(
        dataSource: getIt<ChatLocalDataSource>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(
        dataSource: getIt<ContactLocalDataSource>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<CallRepository>(
      () => CallRepositoryImpl(
        dataSource: getIt<CallLocalDataSource>(),
        logger: getIt<AppLogger>(),
      ),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        preferences: getIt<SharedPreferences>(),
        logger: getIt<AppLogger>(),
      ),
    )

    // --- Use cases -------------------------------------------------------
    // Stateless, so a single instance is shared.
    ..registerLazySingleton(() => WatchConversations(getIt<ChatRepository>()))
    ..registerLazySingleton(() => WatchMessages(getIt<ChatRepository>()))
    ..registerLazySingleton(() => GetConversation(getIt<ChatRepository>()))
    ..registerLazySingleton(() => SendMessage(getIt<ChatRepository>()))
    ..registerLazySingleton(() => DeleteMessage(getIt<ChatRepository>()))
    ..registerLazySingleton(
      () => StartDirectConversation(getIt<ChatRepository>()),
    )
    ..registerLazySingleton(
      () => MarkConversationAsRead(getIt<ChatRepository>()),
    )
    ..registerLazySingleton(
      () => SetConversationPinned(getIt<ChatRepository>()),
    )
    ..registerLazySingleton(() => SetConversationMuted(getIt<ChatRepository>()))
    ..registerLazySingleton(
      () => SetConversationArchived(getIt<ChatRepository>()),
    )
    ..registerLazySingleton(() => DeleteConversation(getIt<ChatRepository>()))

    // --- State holders ---------------------------------------------------
    // Factories: each screen gets its own cubit, disposed with the route.
    ..registerFactory(
      () => ConversationsCubit(
        watchConversations: getIt<WatchConversations>(),
        setConversationPinned: getIt<SetConversationPinned>(),
        setConversationMuted: getIt<SetConversationMuted>(),
        setConversationArchived: getIt<SetConversationArchived>(),
        markConversationAsRead: getIt<MarkConversationAsRead>(),
        deleteConversation: getIt<DeleteConversation>(),
      ),
    )
    ..registerFactory(
      () => ContactsCubit(
        repository: getIt<ContactRepository>(),
        startDirectConversation: getIt<StartDirectConversation>(),
      ),
    )
    ..registerFactory(() => CallsCubit(repository: getIt<CallRepository>()))

    // Parameterised: a thread cubit is meaningless without its conversation.
    ..registerFactoryParam<ThreadCubit, String, void>(
      (conversationId, _) => ThreadCubit(
        conversationId: conversationId,
        watchMessages: getIt<WatchMessages>(),
        getConversation: getIt<GetConversation>(),
        sendMessage: getIt<SendMessage>(),
        deleteMessage: getIt<DeleteMessage>(),
        markConversationAsRead: getIt<MarkConversationAsRead>(),
      ),
    )

    // Singleton: settings drive the theme and locale of the whole app, so
    // there is exactly one, living above the router.
    ..registerLazySingleton(
      () => SettingsCubit(repository: getIt<SettingsRepository>()),
    );
}
