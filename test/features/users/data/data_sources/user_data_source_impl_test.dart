import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/result_pattern.dart';
import 'package:riverpod_with_clean_arch/src/features/users/data/data.dart';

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
  group('UserDataSourceImpl', () {
    late MockConnectionService mockConnectionService;
    late MockHttpService mockHttpService;
    late UserDataSourceImpl dataSource;

    final tUserJson = [
      {
        'id': 1,
        'name': 'Leanne Graham',
        'username': 'Bret',
        'email': 'Sincere@april.biz',
        'phone': '1-770-736-0860',
        'website': 'hildegard.org',
        'address': {
          'street': 'Kulas Light',
          'suite': 'Apt. 556',
          'city': 'Gwenborough',
          'zipcode': '92998-3874',
          'geo': {'lat': '-37.3159', 'lng': '81.1496'},
        },
        'company': {
          'name': 'Romaguera-Crona',
          'catchPhrase': 'Multi-layered client-server neural-net',
          'bs': 'harness real-time e-markets',
        },
      },
    ];

    setUp(() {
      mockConnectionService = MockConnectionService();
      mockHttpService = MockHttpService();
      dataSource = UserDataSourceImpl(
        connectionService: mockConnectionService,
        httpService: mockHttpService,
      );
    });

    test('returns SuccessResult when connected and API returns 200', () async {
      when(() => mockConnectionService.checkConnection()).thenAnswer((_) async {});
      when(() => mockConnectionService.isConnected).thenReturn(true);
      when(() => mockHttpService.getData(path: any(named: 'path'))).thenAnswer(
        (_) async => (statusCode: 200, data: tUserJson, error: null),
      );

      final result = await dataSource.findAllUsers();

      expect(result, isA<SuccessResult<List<UserModel>, UserException>>());
      expect(
        (result as SuccessResult<List<UserModel>, UserException>)
            .value
            .first
            .name,
        'Leanne Graham',
      );
    });

    test('returns ErrorResult when device is not connected', () async {
      when(() => mockConnectionService.checkConnection()).thenAnswer((_) async {});
      when(() => mockConnectionService.isConnected).thenReturn(false);

      final result = await dataSource.findAllUsers();

      expect(result, isA<ErrorResult<List<UserModel>, UserException>>());
    });

    test('returns ErrorResult when API fails', () async {
      when(() => mockConnectionService.checkConnection()).thenAnswer((_) async {});
      when(() => mockConnectionService.isConnected).thenReturn(true);
      when(() => mockHttpService.getData(path: any(named: 'path'))).thenAnswer(
        (_) async => (statusCode: 500, data: null, error: 'Server error'),
      );

      final result = await dataSource.findAllUsers();

      expect(result, isA<ErrorResult<List<UserModel>, UserException>>());
    });
  });
}
