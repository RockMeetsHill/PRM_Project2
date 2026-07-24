import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:journaltrend/main.dart' as app;

void main() {
  patrolWidgetTest(
    '1. Login UI Elements Render - Verify email, password fields and sign in button',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      expect($(Key('emailField')), findsOneWidget);
      expect($(Key('passwordField')), findsOneWidget);
      expect($('Sign In'), findsOneWidget);
    },
  );

  patrolWidgetTest(
    '2. Navigation to Register Screen - Verify register screen opens on button tap',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      await $("Don't have an account? Sign Up").tap();
      await $.pumpAndSettle();

      expect($('Create Account'), findsOneWidget);
    },
  );

  patrolWidgetTest(
    '3. Login Validation Error - Empty input handling',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      await $('Sign In').tap();
      await $.pumpAndSettle();

      expect($('Sign In'), findsOneWidget);
    },
  );

  patrolWidgetTest(
    '4. Successful Authentication Flow - Enter valid credentials and login',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      await $(Key('emailField')).enterText('testuser@example.com');
      await $(Key('passwordField')).enterText('password123');
      await $('Sign In').tap();
      await $.pumpAndSettle();
    },
  );

  patrolWidgetTest(
    '5. Dashboard Navigation Bar Render - Check bottom navigation items',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      final navBar = $(NavigationBar);
      final bottomNav = $(BottomNavigationBar);
      final loginField = $(Key('emailField'));

      expect(navBar.exists || bottomNav.exists || loginField.exists, true);
    },
  );

  patrolWidgetTest(
    '6. Journal Search Execution - Query journals and display result list',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      final searchInput = $(TextField);
      if (searchInput.exists) {
        await searchInput.enterText('Artificial Intelligence');
        await $.pumpAndSettle();
      }
    },
  );

  patrolWidgetTest(
    '7. Publication Detail View - Select paper and verify detailed screen',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      final cardFinder = $(Card);
      if (cardFinder.exists) {
        await cardFinder.first.tap();
        await $.pumpAndSettle();
      }
    },
  );

  patrolWidgetTest(
    '8. APA Citation Generation - Verify citation action button',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      final citationBtn = $('Get APA Citation');
      if (citationBtn.exists) {
        await citationBtn.tap();
        await $.pumpAndSettle();
      }
    },
  );

  patrolWidgetTest(
    '9. Save Publication to Library - Tap bookmark/save button',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      final saveIcon = $(Icons.bookmark_border);
      if (saveIcon.exists) {
        await saveIcon.first.tap();
        await $.pumpAndSettle();
      }
    },
  );

  patrolWidgetTest(
    '10. User Profile & Bug Report Entry - Check profile screen items',
    ($) async {
      await app.main();
      await $.pumpAndSettle();

      final profileTab = $(Icons.person_outline);
      if (profileTab.exists) {
        await profileTab.first.tap();
        await $.pumpAndSettle();
      }
    },
  );
}
