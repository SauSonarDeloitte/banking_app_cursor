import 'package:get_it/get_it.dart';
import 'package:talker/talker.dart';

import '../core/network/dio_client.dart';
import '../core/config/app_config.dart';
import '../core/mock/mock_bank_store.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/accounts/data/repositories/accounts_repository_impl.dart';
import '../features/accounts/domain/repositories/accounts_repository.dart';
import '../features/accounts/presentation/cubit/dashboard_cubit.dart';
import '../features/transfers/data/repositories/transfers_repository_impl.dart';
import '../features/transfers/domain/repositories/transfers_repository.dart';
import '../features/transfers/presentation/cubit/transfer_cubit.dart';
import '../features/cards/data/repositories/cards_repository_impl.dart';
import '../features/cards/domain/repositories/cards_repository.dart';
import '../features/cards/presentation/cubit/cards_cubit.dart';
import '../features/bill_payments/data/repositories/bill_payments_repository_impl.dart';
import '../features/bill_payments/domain/repositories/bill_payments_repository.dart';
import '../features/bill_payments/presentation/cubit/bill_payments_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> setupLocator() async {
  // Core
  sl.registerLazySingleton<AppConfig>(() => AppConfig());
  sl.registerLazySingleton<Talker>(() => Talker());
  sl.registerLazySingleton<DioClient>(() => DioClient(sl<AppConfig>(), sl<Talker>()));
  sl.registerLazySingleton<MockBankStore>(() => MockBankStore());

  // Auth
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl<MockBankStore>()));
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(authRepository: sl<AuthRepository>()));

  // Accounts
  sl.registerLazySingleton<AccountsRepository>(
    () => AccountsRepositoryImpl(sl<MockBankStore>()),
  );
  sl.registerFactory<DashboardCubit>(() => DashboardCubit(repository: sl<AccountsRepository>()));

  // Transfers
  sl.registerLazySingleton<TransfersRepository>(
    () => TransfersRepositoryImpl(sl<MockBankStore>()),
  );
  sl.registerFactory<TransferCubit>(() => TransferCubit(repository: sl<TransfersRepository>()));

  // Cards
  sl.registerLazySingleton<CardsRepository>(() => CardsRepositoryImpl(sl<MockBankStore>()));
  sl.registerFactory<CardsCubit>(() => CardsCubit(repository: sl<CardsRepository>()));

  // Bill payments
  sl.registerLazySingleton<BillPaymentsRepository>(
    () => BillPaymentsRepositoryImpl(sl<MockBankStore>()),
  );
  sl.registerFactory<BillPaymentsCubit>(
    () => BillPaymentsCubit(repository: sl<BillPaymentsRepository>()),
  );
}
