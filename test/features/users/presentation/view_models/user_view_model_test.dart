import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/result_pattern.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/state_pattern.dart';
import 'package:riverpod_with_clean_arch/src/features/users/data/data.dart';
import 'package:riverpod_with_clean_arch/src/features/users/domain/domain.dart';
import 'package:riverpod_with_clean_arch/src/features/users/presentation/view_models/user_view_model.dart';

import 'package:riverpod_with_clean_arch/src/common/services/connection_service.dart';
import 'package:riverpod_with_clean_arch/src/common/services/http_service.dart';
import 'package:riverpod_with_clean_arch/src/common/services/storage_service.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/data/data_sources/setting_data_source.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/repositories/setting_repository.dart';
import 'package:riverpod_with_clean_arch/src/features/users/data/data_sources/user_data_source.dart';
import 'package:riverpod_with_clean_arch/src/features/users/domain/repositories/user_repository.dart';
import 'package:riverpod_with_clean_arch/src/features/users/domain/use_cases/get_all_users_use_case.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/read_theme_use_case.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/update_theme_use_case.dart';

class MockConnectionService extends Mock implements ConnectionService {}
class MockHttpService extends Mock implements HttpService {}
class MockStorageService extends Mock implements StorageService {}
class MockUserDataSource extends Mock implements UserDataSource {}
class MockUserRepository extends Mock implements UserRepository {}
class MockGetAllUsersUseCase extends Mock implements GetAllUsersUseCase {}
class MockSettingDataSource extends Mock implements SettingDataSource {}
class MockSettingRepository extends Mock implements SettingRepository {}
class MockReadThemeUseCase extends Mock implements ReadThemeUseCase {}
class MockUpdateThemeUseCase extends Mock implements UpdateThemeUseCase {}



void main() {
  group('UserViewModelImpl', () {
    late MockGetAllUsersUseCase mockGetAllUsersUseCase;
    late UserViewModelImpl viewModel;

    final tUsers = [UserModel(id: 1, name: 'Leanne Graham')];

    setUpAll(() {
      registerFallbackValue(
        SuccessResult<List<UserEntity>, UserException>(value: []),
      );
      registerFallbackValue(
        ErrorResult<List<UserEntity>, UserException>(
          error: UserException('dummy'),
        ),
      );
    });

    setUp(() {
      mockGetAllUsersUseCase = MockGetAllUsersUseCase();
      viewModel = UserViewModelImpl(getAllUsersUseCase: mockGetAllUsersUseCase);
    });

    test('starts with InitialState', () {
      expect(viewModel.state, isA<InitialState>());
    });

    test('emits LoadingState then SuccessState on success', () async {
      when(() => mockGetAllUsersUseCase.call())
          .thenAnswer((_) async => SuccessResult(value: tUsers));

      final states = <UsersState>[];
      viewModel.addListener(() => states.add(viewModel.state));

      await viewModel.getAllUsers();

      expect(states.length, 2);
      expect(states[0], isA<LoadingState>());
      expect(states[1], isA<SuccessState>());
    });

    test('emits LoadingState then ErrorState on failure', () async {
      when(() => mockGetAllUsersUseCase.call())
          .thenAnswer((_) async => ErrorResult(error: UserException('failed')));

      final states = <UsersState>[];
      viewModel.addListener(() => states.add(viewModel.state));

      await viewModel.getAllUsers();

      expect(states.length, 2);
      expect(states[1], isA<ErrorState>());
    });
  });
}
