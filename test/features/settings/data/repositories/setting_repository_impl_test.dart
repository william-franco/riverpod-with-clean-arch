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
  group('SettingRepositoryImpl', () {
    late MockSettingDataSource mockSettingDataSource;
    late MockUrlLauncherService mockUrlLauncherService;
    late SettingRepositoryImpl repository;

    setUpAll(() {
      registerFallbackValue(Uri.parse('https://example.com'));
      registerFallbackValue(
        SuccessResult<SettingModel, SettingException>(
          value: SettingModel(isDarkTheme: false),
        ),
      );
      registerFallbackValue(
        SuccessResult<void, SettingException>(value: null),
      );
    });

    setUp(() {
      mockSettingDataSource = MockSettingDataSource();
      mockUrlLauncherService = MockUrlLauncherService();
      repository = SettingRepositoryImpl(
        settingDataSource: mockSettingDataSource,
        urlLauncherService: mockUrlLauncherService,
      );
    });

    test('delegates readTheme to data source', () async {
      final expected = SuccessResult<SettingModel, SettingException>(
        value: SettingModel(isDarkTheme: true),
      );
      when(() => mockSettingDataSource.readTheme()).thenAnswer((_) async => expected);

      final result = await repository.readTheme();

      expect(result, expected);
      verify(() => mockSettingDataSource.readTheme()).called(1);
    });

    test('delegates updateTheme to data source', () async {
      final expected = SuccessResult<void, SettingException>(value: null);
      when(
        () => mockSettingDataSource.updateTheme(isDarkTheme: any(named: 'isDarkTheme')),
      ).thenAnswer((_) async => expected);

      final result = await repository.updateTheme(isDarkTheme: false);

      expect(result, expected);
      verify(() => mockSettingDataSource.updateTheme(isDarkTheme: false)).called(1);
    });
    group('openUrl', () {
      test('delegates url to urlLauncherService', () async {
        // arrange
        final url = Uri.parse('https://github.com/william-franco');
        when(() => mockUrlLauncherService.openUrl(url: any(named: 'url')))
            .thenAnswer((_) async {});

        // act
        await repository.openUrl(url: url);

        // assert
        verify(() => mockUrlLauncherService.openUrl(url: url)).called(1);
      });

      test('throws when urlLauncherService throws', () async {
        // arrange
        when(() => mockUrlLauncherService.openUrl(url: any(named: 'url')))
            .thenThrow(Exception('Launch failure'));

        // act & assert
        expect(
          () => repository.openUrl(
            url: Uri.parse('https://github.com/william-franco'),
          ),
          throwsException,
        );
      });
    });
  });
}
