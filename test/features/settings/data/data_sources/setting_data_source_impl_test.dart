import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/result_pattern.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/data/data.dart';

import 'package:riverpod_with_clean_arch/src/common/services/storage_service.dart';
import 'package:riverpod_with_clean_arch/src/common/services/url_launcher_service.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/data/data_sources/setting_data_source.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/repositories/setting_repository.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/read_theme_use_case.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/open_url_use_case.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/use_cases/update_theme_use_case.dart';

class MockStorageService extends Mock implements StorageService {}
class MockSettingDataSource extends Mock implements SettingDataSource {}
class MockSettingRepository extends Mock implements SettingRepository {}
class MockReadThemeUseCase extends Mock implements ReadThemeUseCase {}
class MockUpdateThemeUseCase extends Mock implements UpdateThemeUseCase {}
class MockOpenUrlUseCase extends Mock implements OpenUrlUseCase {}
class MockUrlLauncherService extends Mock implements UrlLauncherService {}



void main() {
  group('SettingDataSourceImpl', () {
    late MockStorageService mockStorageService;
    late SettingDataSourceImpl dataSource;

    setUp(() {
      mockStorageService = MockStorageService();
      dataSource = SettingDataSourceImpl(storageService: mockStorageService);
    });

    test('returns SuccessResult when storage read succeeds', () async {
      when(() => mockStorageService.getBoolValue(key: any(named: 'key')))
          .thenAnswer((_) async => true);

      final result = await dataSource.readTheme();

      expect(result, isA<SuccessResult<SettingModel, SettingException>>());
      expect(
        (result as SuccessResult<SettingModel, SettingException>)
            .value
            .isDarkTheme,
        isTrue,
      );
    });

    test('returns ErrorResult when storage read throws', () async {
      when(() => mockStorageService.getBoolValue(key: any(named: 'key')))
          .thenThrow(Exception('storage error'));

      final result = await dataSource.readTheme();

      expect(result, isA<ErrorResult<SettingModel, SettingException>>());
    });

    test('returns SuccessResult when storage write succeeds', () async {
      when(
        () => mockStorageService.setBoolValue(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});

      final result = await dataSource.updateTheme(isDarkTheme: true);

      expect(result, isA<SuccessResult<void, SettingException>>());
    });

    test('returns ErrorResult when storage write throws', () async {
      when(
        () => mockStorageService.setBoolValue(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenThrow(Exception('storage error'));

      final result = await dataSource.updateTheme(isDarkTheme: false);

      expect(result, isA<ErrorResult<void, SettingException>>());
    });
  });
}
