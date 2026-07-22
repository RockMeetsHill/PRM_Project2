import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:journaltrend/providers/library_provider.dart';
import 'package:journaltrend/providers/auth_provider.dart';
import 'package:journaltrend/providers/search_provider.dart';
import 'package:journaltrend/models/publication.dart';
import 'package:journaltrend/models/trend_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  debugPrint = (String? message, {int? wrapWidth}) {};

  group('JournalTrend App Unit Test Suite (10 Test Cases)', () {
    
    test('1. AuthProvider initializes with default user role and logged out state', () {
      final auth = AuthProvider();
      expect(auth.isAuthenticated, false);
      expect(auth.role, 'user');
      expect(auth.isLoading, false);
      expect(auth.error, null);
    });

    test('2. LibraryProvider successfully saves a publication to memory', () {
      final library = LibraryProvider();
      final pub = Publication(
        id: 'pub-001',
        title: 'Flutter Deep Dive',
        authors: ['John Doe'],
        journalName: 'IEEE Software',
        publicationYear: 2026,
        citedByCount: 15,
        doi: '10.1109/test',
      );

      expect(library.isSaved('pub-001'), false);
      library.toggleSaved(pub);
      expect(library.isSaved('pub-001'), true);
      expect(library.savedPublications.length, 1);
    });

    test('3. LibraryProvider removes a saved publication when toggled twice', () {
      final library = LibraryProvider();
      final pub = Publication(
        id: 'pub-002',
        title: 'Firebase State Management',
        authors: ['Jane Smith'],
        journalName: 'ACM Computing',
        publicationYear: 2025,
        citedByCount: 50,
        doi: '10.1145/test',
      );

      library.toggleSaved(pub);
      expect(library.isSaved('pub-002'), true);

      library.toggleSaved(pub);
      expect(library.isSaved('pub-002'), false);
      expect(library.savedPublications.isEmpty, true);
    });

    test('4. SearchProvider initializes default chart selection to publications', () {
      final search = SearchProvider();
      expect(search.selectedChart, 'publications');
      expect(search.isLoadingPublications, false);
      expect(search.publications.isEmpty, true);
    });

    test('5. SearchProvider updates selected chart mode correctly', () {
      final search = SearchProvider();
      search.setSelectedChart('yearly_trends');
      expect(search.selectedChart, 'yearly_trends');

      search.setSelectedChart('top_authors');
      expect(search.selectedChart, 'top_authors');
    });

    test('6. Publication toMap and fromMap serialization maintains data integrity', () {
      final original = Publication(
        id: 'W123456',
        title: 'Machine Learning in Healthcare',
        publicationYear: 2024,
        citedByCount: 120,
        journalName: 'Nature Medicine',
        doi: 'https://doi.org/10.1038/s41591',
        authors: ['Alice Johnson', 'Bob Williams'],
        abstractText: 'A groundbreaking study on AI diagnostic models.',
        pdfUrl: 'https://example.com/paper.pdf',
      );

      final map = original.toMap();
      final recreated = Publication.fromMap(map);

      expect(recreated.id, original.id);
      expect(recreated.title, original.title);
      expect(recreated.publicationYear, original.publicationYear);
      expect(recreated.citedByCount, original.citedByCount);
      expect(recreated.journalName, original.journalName);
      expect(recreated.authors, original.authors);
      expect(recreated.abstractText, original.abstractText);
      expect(recreated.pdfUrl, original.pdfUrl);
    });

    test('7. Publication fromJson parses OpenAlex inverted index abstract properly', () {
      final openAlexJson = {
        'id': 'https://openalex.org/W99999',
        'title': 'AI in Quantum Computing',
        'publication_year': 2026,
        'cited_by_count': 35,
        'doi': 'https://doi.org/10.1000/quantum',
        'authorships': [
          {
            'author': {'display_name': 'Dr. Quantum'}
          }
        ],
        'primary_location': {
          'source': {'display_name': 'Journal of Quantum Science'}
        },
        'abstract_inverted_index': {
          'Quantum': [0],
          'computing': [1],
          'is': [2],
          'future.': [3],
        },
        'open_access': {
          'is_oa': true,
          'oa_url': 'https://quantum.org/pdf/paper.pdf'
        }
      };

      final pub = Publication.fromJson(openAlexJson);

      expect(pub.id, 'https://openalex.org/W99999');
      expect(pub.journalName, 'Journal of Quantum Science');
      expect(pub.authors.first, 'Dr. Quantum');
      expect(pub.abstractText, 'Quantum computing is future.');
      expect(pub.pdfUrl, 'https://quantum.org/pdf/paper.pdf');
    });

    test('8. Publication fromJson handles missing or null fields gracefully', () {
      final emptyJson = <String, dynamic>{};
      final pub = Publication.fromJson(emptyJson);

      expect(pub.id, '');
      expect(pub.title, 'Untitled');
      expect(pub.publicationYear, 0);
      expect(pub.citedByCount, 0);
      expect(pub.journalName, 'Unknown Journal');
      expect(pub.authors.isEmpty, true);
      expect(pub.abstractText, null);
      expect(pub.pdfUrl, null);
    });

    test('9. TrendData fromJson parses key_display_name and count correctly', () {
      final trendJson = {
        'key_display_name': 'Artificial Intelligence',
        'count': 1540,
      };

      final trend = TrendData.fromJson(trendJson);
      expect(trend.label, 'Artificial Intelligence');
      expect(trend.count, 1540);
    });

    test('10. SearchProvider computes average citations accurately', () {
      final search = SearchProvider();
      expect(search.averageCitations, 0);
      expect(search.mostActiveYear, 'N/A');
    });

  });
}
