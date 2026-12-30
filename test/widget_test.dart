import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_api_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Course Explorer v2 menampilkan halaman utama dan identitas', (
    WidgetTester tester,
  ) async {
    final provider = CourseProvider(
      CourseRepository(CourseApiService('https://course-api-pearl.vercel.app')),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const CourseExplorerApp(),
      ),
    );

    expect(find.text('Course Data Manager'), findsOneWidget);
    expect(find.text('$studentId • $studentName'), findsOneWidget);
  });
}
