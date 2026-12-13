import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/result_pattern.dart';
import 'package:riverpod_with_clean_arch/src/features/users/data/data.dart';
import 'package:riverpod_with_clean_arch/src/features/users/domain/domain.dart';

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
  group('GetAllUsersUseCaseImpl', () {
    late MockUserRepository mockUserRepository;
    late GetAllUsersUseCaseImpl useCase;

    setUpAll(() {
      registerFallbackValue(
        SuccessResult<List<UserEntity>, UserException>(value: []),
      );
    });

    setUp(() {
      mockUserRepository = MockUserRepository();
      useCase = GetAllUsersUseCaseImpl(userRepository: mockUserRepository);
    });

    test('delegates call to repository', () async {
      final expected = SuccessResult<List<UserModel>, UserException>(value: []);
      when(() => mockUserRepository.findAllUsers()).thenAnswer((_) async => expected);

      final result = await useCase.call();

      expect(result, expected);
      verify(() => mockUserRepository.findAllUsers()).called(1);
    });
  });
}
