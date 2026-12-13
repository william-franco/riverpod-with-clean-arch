import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/result_pattern.dart';
import 'package:riverpod_with_clean_arch/src/common/patterns/state_pattern.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/data/data.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/domain/domain.dart';
import 'package:riverpod_with_clean_arch/src/features/settings/presentation/view_models/setting_view_model.dart';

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
  group('SettingViewModelImpl', () {
    late MockReadThemeUseCase mockReadThemeUseCase;
    late MockUpdateThemeUseCase mockUpdateThemeUseCase;
    late MockOpenUrlUseCase mockOpenUrlUseCase;
    late SettingViewModelImpl viewModel;

    setUpAll(() {
      registerFallbackValue(Uri.parse('https://example.com'));
      registerFallbackValue(
        SuccessResult<SettingModel, SettingException>(
          value: SettingModel(isDarkTheme: false),
        ),
      );
      registerFallbackValue(
        ErrorResult<SettingModel, SettingException>(
          error: SettingException('dummy'),
        ),
      );
      registerFallbackValue(
        SuccessResult<void, SettingException>(value: null),
      );
      registerFallbackValue(
        ErrorResult<void, SettingException>(error: SettingException('dummy')),
      );
    });

    setUp(() {
      mockReadThemeUseCase = MockReadThemeUseCase();
      mockUpdateThemeUseCase = MockUpdateThemeUseCase();
      mockOpenUrlUseCase = MockOpenUrlUseCase();
      viewModel = SettingViewModelImpl(
        readThemeUseCase: mockReadThemeUseCase,
        updateThemeUseCase: mockUpdateThemeUseCase,
        openUrlUseCase: mockOpenUrlUseCase,
      );
    });

    tearDown(() => viewModel.dispose());

    test('starts with InitialState', () {
      expect(viewModel.state, isA<InitialState>());
    });

    test('getTheme emits LoadingState then SuccessState on success', () async {
      when(() => mockReadThemeUseCase.call()).thenAnswer(
        (_) async => SuccessResult(value: SettingModel(isDarkTheme: true)),
      );

      final states = <SettingsState>[];
      viewModel.addListener(() => states.add(viewModel.state));

      await viewModel.getTheme();

      expect(states.length, 2);
      expect(states[0], isA<LoadingState>());
      expect(states[1], isA<SuccessState>());
    });

    test('getTheme emits LoadingState then ErrorState on failure', () async {
      when(
        () => mockReadThemeUseCase.call(),
      ).thenAnswer((_) async => ErrorResult(error: SettingException('failed')));

      final states = <SettingsState>[];
      viewModel.addListener(() => states.add(viewModel.state));

      await viewModel.getTheme();

      expect(states.length, 2);
      expect(states[1], isA<ErrorState>());
    });

    test(
      'changeTheme emits LoadingState then SuccessState on success',
      () async {
        when(() => mockUpdateThemeUseCase.call(isDarkTheme: any(named: 'isDarkTheme')))
            .thenAnswer((_) async => SuccessResult(value: null));

        final states = <SettingsState>[];
        viewModel.addListener(() => states.add(viewModel.state));

        await viewModel.changeTheme(isDarkTheme: true);

        expect(states.length, 2);
        expect(states[1], isA<SuccessState>());
      },
    );
    group('openUrl', () {
      test('delegates url to openUrlUseCase', () async {
        // arrange
        final url = Uri.parse('https://github.com/william-franco');
        when(() => mockOpenUrlUseCase.call(url: any(named: 'url')))
            .thenAnswer((_) async {});

        // act
        await viewModel.openUrl(url: url);

        // assert
        verify(() => mockOpenUrlUseCase.call(url: url)).called(1);
      });
    });
  });
}
