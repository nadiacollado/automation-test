import 'package:flutter/material.dart';
import 'package:automation_test/features/profile/presentation/edit_user_profile_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils/localized_pump.dart';

class MockValueChanged extends Mock {
  void call(String value);
}

class MockVoidCallback extends Mock {
  void call();
}

void main() {
  late MockValueChanged mockUsernameChanged;
  late MockValueChanged mockFirstNameChanged;
  late MockValueChanged mockLastNameChanged;
  late MockValueChanged mockPronounsChanged;
  late MockValueChanged mockAgeChanged;
  late MockValueChanged mockLocationChanged;
  late MockValueChanged mockBioChanged;
  late MockVoidCallback mockSave;

  setUp(() {
    mockUsernameChanged = MockValueChanged();
    mockFirstNameChanged = MockValueChanged();
    mockLastNameChanged = MockValueChanged();
    mockPronounsChanged = MockValueChanged();
    mockAgeChanged = MockValueChanged();
    mockLocationChanged = MockValueChanged();
    mockBioChanged = MockValueChanged();
    mockSave = MockVoidCallback();
  });

  Finder findTextFieldByHint(WidgetTester tester, String hintText) {
    return find.byWidgetPredicate(
      (Widget widget) =>
          widget is TextField && widget.decoration?.hintText == hintText,
    );
  }

  const String testUser = 'testuser@example.com';
  const String testUsername = 'Test User';
  Future<Widget> createWidgetUnderTest(WidgetTester tester) async {
    await tester.localizedPump(
      EditUserProfileWidget(
        username: testUsername,
        email: testUser,
        onUsernameChanged: mockUsernameChanged.call,
        onSave: mockSave.call,
        onFirstNameChanged: mockFirstNameChanged.call,
        onLastNameChanged: mockLastNameChanged.call,
        onPronounsChanged: mockPronounsChanged.call,
        onAgeChanged: mockAgeChanged.call,
        onLocationChanged: mockLocationChanged.call,
        onBioChanged: mockBioChanged.call,
        disableSaveButtonExperiment: true,
      ),
    );

    return tester.firstWidget(find.byType(EditUserProfileWidget));
  }

  group('EditUserProfileWidget', () {
    testWidgets('calls onUsernameChanged when username is changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder usernameField =
          findTextFieldByHint(tester, tester.t.profile_username);

      await tester.enterText(usernameField, 'New Username');

      verify(() => mockUsernameChanged('New Username')).called(1);
    });

    testWidgets('calls onFirstNameChanged when first name is changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder firstNameField =
          findTextFieldByHint(tester, tester.t.profile_firstName);

      await tester.enterText(firstNameField, 'New First Name');

      verify(() => mockFirstNameChanged('New First Name')).called(1);
    });

    testWidgets('calls onLastNameChanged when last name is changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder lastNameField =
          findTextFieldByHint(tester, tester.t.profile_lastName);

      await tester.enterText(lastNameField, 'New Last Name');

      verify(() => mockLastNameChanged('New Last Name')).called(1);
    });

    testWidgets('calls onPronounsChanged when pronouns are changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder pronounsField =
          findTextFieldByHint(tester, tester.t.profile_pronouns);

      await tester.enterText(pronounsField, 'They/Them');

      verify(() => mockPronounsChanged('They/Them')).called(1);
    });

    testWidgets('calls onAgeChanged when age is changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, '30');

      verify(() => mockAgeChanged('30')).called(1);
    });

    testWidgets('calls onLocationChanged when location is changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder locationField = find.byWidgetPredicate(
        (Widget widget) =>
            widget is TextField &&
            widget.decoration?.hintText == tester.t.profile_location,
      );

      await tester.enterText(locationField, 'New York');

      verify(() => mockLocationChanged('New York')).called(1);
    });
    testWidgets('calls onBioChanged when bio is changed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder bioField = find.byWidgetPredicate(
        (Widget widget) =>
            widget is TextField &&
            widget.decoration?.hintText == tester.t.profile_bio,
      );

      await tester.enterText(bioField, 'New Bio');

      verify(() => mockBioChanged('New Bio')).called(1);
    });

    testWidgets('disables the save button until a value changes',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder saveButtonFinder = find.byType(ElevatedButton);
      final ElevatedButton saveButton =
          tester.widget<ElevatedButton>(saveButtonFinder);

      expect(saveButton.enabled, isFalse);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, '25');
      await tester.pump();

      final ElevatedButton updatedSaveButton =
          tester.widget<ElevatedButton>(saveButtonFinder);

      expect(updatedSaveButton.enabled, isTrue);
    });

    testWidgets('calls onSave when save button is pressed',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, '25');
      await tester.pump();

      final Finder saveButton = find.text(tester.t.profile_save);

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);

      verify(() => mockSave()).called(1);
    });

    testWidgets('displays error when invalid age is entered',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, 'Error');

      final Finder saveButton = find.text(tester.t.profile_save);

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      expect(find.text(tester.t.profile_ageError), findsOneWidget);
    });

    testWidgets('displays error when age is below 0',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, '-5');

      final Finder saveButton = find.text(tester.t.profile_save);

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      expect(find.text(tester.t.profile_ageError), findsOneWidget);
    });

    testWidgets('displays error when age is above 120',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, '150');

      final Finder saveButton = find.text(tester.t.profile_save);

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      expect(find.text(tester.t.profile_ageError), findsOneWidget);
    });

    testWidgets('does not display error when age is valid',
        (WidgetTester tester) async {
      await createWidgetUnderTest(tester);

      final Finder ageField = findTextFieldByHint(tester, tester.t.profile_age);

      await tester.enterText(ageField, '25');

      final Finder saveButton = find.text(tester.t.profile_save);

      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);

      await tester.pump();

      expect(find.text(tester.t.profile_ageError), findsNothing);
    });

    group('remote config button experiment', () {
      Future<Widget> createExperimentWidgetUnderTest(
        WidgetTester tester,
      ) async {
        await tester.localizedPump(
          EditUserProfileWidget(
            username: testUsername,
            email: testUser,
            onUsernameChanged: mockUsernameChanged.call,
            onSave: mockSave.call,
            onFirstNameChanged: mockFirstNameChanged.call,
            onLastNameChanged: mockLastNameChanged.call,
            onPronounsChanged: mockPronounsChanged.call,
            onAgeChanged: mockAgeChanged.call,
            onLocationChanged: mockLocationChanged.call,
            onBioChanged: mockBioChanged.call,
            disableSaveButtonExperiment: false,
          ),
        );

        return tester.firstWidget(find.byType(EditUserProfileWidget));
      }

      testWidgets('does not disable button on initial render',
          (WidgetTester tester) async {
        await createExperimentWidgetUnderTest(tester);

        final Finder saveButtonFinder = find.byType(ElevatedButton);
        final ElevatedButton saveButton =
            tester.widget<ElevatedButton>(saveButtonFinder);

        expect(saveButton.enabled, isTrue);
      });

      testWidgets('does not disable button after a change',
          (WidgetTester tester) async {
        await createExperimentWidgetUnderTest(tester);

        final Finder saveButtonFinder = find.byType(ElevatedButton);

        final Finder ageField =
            findTextFieldByHint(tester, tester.t.profile_age);

        await tester.enterText(ageField, '25');
        await tester.pump();

        final ElevatedButton updatedSaveButton =
            tester.widget<ElevatedButton>(saveButtonFinder);

        expect(updatedSaveButton.enabled, isTrue);
      });
    });
  });
}
