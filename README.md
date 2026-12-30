# Course Data Manager (`flutter_ui_fundamentals`)

- **Nama:** Made Darma Krisaryawan
- **NIM:** 2415051081
- **Kelas:** PTI 5B
- **Program Studi:** Pendidikan Teknik Informatika, Undiksha

Aplikasi manajemen data mata kuliah berbasis **Flutter** dengan **Provider**, **Repository Pattern**, serta integrasi **REST API** dan **Supabase (PostgreSQL)**.

# flutter_ui_fundamentals

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Worksheet Pertemuan 6: State Management & Mobile Application Architecture

- **Nama Mahasiswa**: Made Darma Krisaryawan
- **NIM**: 2415051081

### Tahap 1: Identifikasi Local State vs Shared State

Berikut minimal 5 state yang teridentifikasi pada aplikasi **Course Explorer**:

| No | State | Jenis | Alasan |
|----|-------|-------|--------|
| 1 | `_isExpanded` (show/hide detail pada kartu course) | **Local State** | Hanya memengaruhi tampilan satu `CourseCardWithLocalState` dan tidak dibutuhkan widget/screen lain. |
| 2 | `currentIndex` (tab navigasi aktif pada `MainNavigationPage`) | **Local State** | Hanya dipakai oleh `NavigationBar` di `MainNavigationPage` untuk menentukan halaman aktif. |
| 3 | Visibilitas teks / filter sementara di form lokal | **Local State** | Bersifat sementara (*ephemeral*) dan cukup dikelola oleh widget terkait. |
| 4 | `favoriteIds` (daftar ID course favorit) | **Shared State** | Digunakan bersama oleh daftar course, kartu course, halaman detail, dan halaman favorit agar tetap sinkron. |
| 5 | `courses` (daftar data mata kuliah) | **Shared State** | Sumber data utama lintas halaman (Home, Courses, Detail, Favorites). |
| 6 | `isLoading` & `error` (status pemuatan data async) | **Shared State** | Menentukan kondisi UI (loading, error, success) saat data dimuat dari data source. |

Contoh implementasi **Local State** dengan `setState()` terdapat pada `CourseCardWithLocalState` di `lib/main.dart`, yaitu toggle `_isExpanded` untuk menampilkan atau menyembunyikan deskripsi mata kuliah.

### Tahap 2: Masalah `setState()` Saat Aplikasi Membesar (Prop Drilling)

- State `favoriteIds` dimiliki oleh parent `MainNavigationPage` beserta method `toggleFavorite()` dan `clearFavorites()`.
- State dan callback tersebut harus diteruskan melalui constructor ke dua child utama (`HomeScreen` dan `CoursesScreen`), lalu diteruskan ulang ke `CourseSummary` dan `CourseCardWithLocalState`.
- Bagian yang mulai berulang/sulit diikuti: parameter constructor (`favoriteIds`, `onToggleFavorite`, `onClearFavorites`) ditulis berulang kali di widget perantara meskipun widget tersebut tidak memodifikasi state secara langsung.

### Tahap 3: Lifting State Up dan Single Source of Truth

- Kepemilikan state `favoriteIds` ditempatkan di ancestor terdekat (`_MainNavigationPageState`) sebagai *single source of truth*.
- Widget child (`CourseCard`, `CourseSummary`, `HomeScreen`, `CoursesScreen`, `ProfileScreen`) tidak menyimpan salinan state favorite sendiri.
- Data dikirim turun melalui constructor (`isFavorite`, `favoriteCount`) dan aksi perubahan dikirim naik melalui callback (`onFavoriteChanged`, `onClearFavorites`), sehingga seluruh tampilan tetap sinkron.
- Tampilan UI juga disesuaikan mengikuti desain mockup pada Worksheet Pertemuan 6 (header biru, banner `NIM • Nama`, kartu ringkasan `Courses` dan `Favorites`, serta kartu course berbingkai bersih).

### Tahap 4: `ValueNotifier` dan `ValueListenableBuilder`

- Menambahkan `ValueNotifier<int> favoriteCountNotifier` pada `_MainNavigationPageState` (beserta `dispose()`).
- Menampilkan jumlah favorite di `CourseSummary` dan `FavoriteCounterExperiment` menggunakan `ValueListenableBuilder<int>`.
- Tombol `-` dan `+` pada `FavoriteCounterExperiment` mengubah `counter.value` secara langsung tanpa memanggil `setState()` pada parent.

| Aspek | `setState()` | `ValueNotifier` + `ValueListenableBuilder` |
|-------|--------------|--------------------------------------------|
| Cakupan rebuild | Seluruh subtree `build()` milik widget pemilik state | Hanya widget di dalam `builder` `ValueListenableBuilder` |
| Cocok untuk | Local UI state sederhana di dalam 1 widget | 1 nilai sederhana yang ingin dipantau secara spesifik |
| Pemicu update | Memanggil `setState(() { ... })` | Mengubah properti `.value` |

### Tahap 5: `ChangeNotifier` dan `notifyListeners()`

- Membuat file `lib/course_provider.dart` berisi class `CourseProvider extends ChangeNotifier`.
- Menyimpan collection `final Set<String> favorites = {};`.
- Menyediakan helper `isFavorite(String id)`, getter `favoriteCount`, serta method `toggleFavorite(String id)` dan `clearFavorites()` yang masing-masing memanggil `notifyListeners()` setelah state berubah.

### Tahap 6: Memasang `Provider` pada Widget Tree

- Menambahkan dependency `provider: ^6.1.2` pada `pubspec.yaml` dan menjalankan `flutter pub get`.
- Membungkus root widget `CourseExplorerApp` di `lib/main.dart` menggunakan `ChangeNotifierProvider(create: (_) => CourseProvider(), child: const CourseExplorerApp())` agar `CourseProvider` dapat diakses oleh seluruh screen di bawahnya.

### Tahap 7: `context.watch()`, `context.read()`, dan `Consumer`

- **`context.watch<CourseProvider>()`**: digunakan pada `CourseSummary` untuk menampilkan `favoriteCount` secara reaktif.
- **`context.read<CourseProvider>()`**: digunakan di callback `onPressed` tombol favorit (`toggleFavorite`) dan tombol `Reset` (`clearFavorites`).
- **`Consumer<CourseProvider>`**: membungkus ikon favorit di `CourseCard` agar area rebuild terbatas hanya pada ikon tombol tersebut.
- Prop drilling `favoriteIds` dan callback di `MainNavigationPage`, `HomeScreen`, `CoursesScreen`, dan `ProfileScreen` kini berhasil dihilangkan.

### Tahap 8: Model `Course` dan Parsing JSON

- Membuat file `lib/models/course.dart` berisi model `Course` dengan field `code`, `title`, `credits`, dan `status`.
- Menambahkan factory constructor `Course.fromJson(Map<String, dynamic> json)` serta method `toJson()`.
- Mengubah data `courseList` di `lib/main.dart` agar diparsing menjadi object `Course` menggunakan `Course.fromJson(...)` dan menampilkannya di `CourseCard`.

### Tahap 9: Service / Data Source

- Membuat file `lib/services/course_service.dart` berisi class `CourseService`.
- Memindahkan proses `rootBundle.loadString('assets/data/student_data.json')` dan `jsonDecode()` ke dalam method `Future<List<Course>> loadCourses()`.
- Memastikan asset `assets/data/` sudah terdaftar di `pubspec.yaml` dan menguji `CourseService` sementara melalui `debugPrint` saat aplikasi dimulai.

### Tahap 10: Repository Pattern

- Membuat file `lib/repositories/course_repository.dart` berisi class `CourseRepository` yang menerima `CourseService` melalui constructor.
- Menyediakan method `Future<List<Course>> getCourses()` sebagai abstraksi data.
- Menghubungkan `CourseProvider` ke `CourseRepository` (bukan langsung ke `rootBundle` atau `CourseService`), dan menyuntikkannya dari `main.dart`.

### Tahap 11: Provider untuk Async State

- Memperbarui `CourseProvider` dengan state `courses`, `isLoading`, `error`, dan method async `loadCourses()`.
- Menampilkan `CircularProgressIndicator` saat `isLoading == true`, pesan error + tombol `Coba Lagi` saat `error != null`, dan daftar course dari `assets/data/student_data.json` saat sukses.
- Menghapus data `courseList` hardcoded dari `lib/main.dart`.

### Tahap 12: Refactor Struktur Folder

Merapikan `lib/` berdasarkan tanggung jawab (*separation of concerns*):
- `lib/constants.dart`: konstanta identitas mahasiswa (`studentName`, `studentId`).
- `lib/models/course.dart`: model data `Course` dan `fromJson()`.
- `lib/services/course_service.dart`: pembacaan JSON asset dengan `rootBundle` dan `jsonDecode`.
- `lib/repositories/course_repository.dart`: abstraksi akses data bagi Provider.
- `lib/providers/course_provider.dart`: state management `ChangeNotifier` (courses, loading, error, favorites).
- `lib/screens/`: halaman `home_page.dart`, `courses_page.dart`, `course_detail_page.dart`, dan `profile_page.dart`.
- `lib/widgets/`: komponen UI reusable (`course_card.dart`, `course_summary.dart`, `student_identity_banner.dart`, `async_course_list_section.dart`).

### Tahap 13: Shared Favorites di Beberapa Screen

- Menambahkan halaman `lib/screens/favorites_page.dart` (`FavoritesPage`) yang hanya menampilkan daftar course favorit dari `CourseProvider.favoriteCourses`.
- Memperbarui `CourseDetailPage` dengan ikon favorit di AppBar, status chip `Favorit / Biasa`, serta tombol toggle favorit.
- Mengganti tab ketiga navigasi menjadi **`Favorites`** (Home, Courses, Favorites) sesuai mockup worksheet.
- Perubahan status favorit di `CourseCard`, `CourseDetailPage`, atau `FavoritesPage` langsung sinkron karena bersumber dari satu `CourseProvider`.

### Tahap 14: Mini Project Integrasi — Course Explorer v2

- Mengintegrasikan seluruh fitur menjadi **Course Explorer v2** dengan judul `Course Explorer v2`.
- Mempertahankan *responsive navigation* menggunakan `LayoutBuilder` (`NavigationBar` untuk layar `< 600px`, `NavigationRail` untuk layar `>= 600px`) dengan tab **Home**, **Courses**, dan **Favorites**.
- Seluruh alur data berjalan melalui `Provider -> Repository -> Service`, UI menangani kondisi loading/error/success, dan identitas `2415051081 • Made Darma Krisaryawan` tampil jelas di setiap halaman.
- Memperbarui `test/widget_test.dart` agar sesuai dengan arsitektur `ChangeNotifierProvider`.

### Tahap 15: Debugging State Management

Hasil simulasi dan pengecekan 4 kasus umum pada `ChangeNotifier` / `Provider`:

| Kasus | Skenario | Gejala / Efek | Penyebab & Perbaikan |
|-------|----------|---------------|----------------------|
| **A** | Menghapus `notifyListeners()` sementara di `toggleFavorite()` | Data `favorites` berubah di memori, tetapi angka `Favorites` dan ikon hati di UI tidak ikut berubah. | Listener tidak diberi notifikasi. **Perbaikan:** pastikan `notifyListeners()` selalu dipanggil setelah mutasi state. |
| **B** | Memanggil `context.watch<CourseProvider>()` dari `BuildContext` di atas `ChangeNotifierProvider` | Muncul runtime error `ProviderNotFoundException: Could not find the correct Provider<CourseProvider>`. | `BuildContext` belum berada di bawah `ChangeNotifierProvider`. **Perbaikan:** tempatkan `ChangeNotifierProvider` di ancestor yang lebih tinggi (root `runApp()`) atau gunakan widget child/`Builder`. |
| **C** | Sengaja memicu error di `CourseService.loadCourses()` (mis. path asset salah / `throw Exception`) | UI tidak crash; tampil kotak pesan error **`Gagal memuat courses: ...`** beserta tombol **`Coba Lagi`**. | `CourseProvider.loadCourses()` menangkap exception pada blok `catch (e)` dan mengisi field `error`, lalu memanggil `notifyListeners()` di `finally`. **Perbaikan:** kembalikan path asset ke `'assets/data/student_data.json'`. |
| **D** | Memanggil `setState()` pada `StatefulWidget` lokal setelah operasi `await` async | Jika widget keburu di-dispose saat async selesai, muncul error `setState() called after dispose()`. | Lifecycle widget sudah berakhir. **Perbaikan:** selalu cek `if (!mounted) return;` sebelum memanggil `setState()`. |

Seluruh kode saat ini telah dipastikan berada pada kondisi normal dan berjalan dengan baik.

### Tahap 16: Audit Architecture dan Dependency Direction

Arah dependency pada aplikasi ini sudah mengikuti pola satu arah:
`Screen / Widget -> Provider -> Repository -> Service -> JSON Asset`

#### Tanggung Jawab Setiap Folder di `lib/`
| Folder / File | Tanggung Jawab |
|---------------|----------------|
| `lib/main.dart` | Entry point aplikasi, tema, dependency injection (`Service -> Repository -> Provider`), dan navigasi responsif. |
| `lib/constants.dart` | Menyimpan konstanta identitas mahasiswa (`studentName`, `studentId`). |
| `lib/models/` | Representasi data terstruktur (`Course`) dan parsing JSON (`fromJson`/`toJson`). |
| `lib/services/` | Akses teknis ke sumber data eksternal/lokal (`rootBundle`, `jsonDecode`). |
| `lib/repositories/` | Abstraksi data yang menjadi jembatan antara `Provider` dan `Service`. |
| `lib/providers/` | State management (`ChangeNotifier`) untuk `courses`, `isLoading`, `error`, dan `favorites`. |
| `lib/screens/` | Halaman utama aplikasi (`HomePage`, `CoursesPage`, `CourseDetailPage`, `FavoritesPage`, `ProfilePage`). |
| `lib/widgets/` | Komponen UI reusable (`CourseCard`, `CourseSummary`, `StudentIdentityBanner`, `AsyncCourseListSection`). |

#### Hasil Audit
- Pemanggilan `rootBundle` / `jsonDecode` di `lib/screens/` dan `lib/widgets/`: **Tidak ditemukan (Bersih)**
- Kode UI / `Widget` / `material.dart` di `lib/services/course_service.dart`: **Tidak ditemukan (Bersih)**
- Penyimpanan `BuildContext` / `Widget` di `lib/providers/course_provider.dart`: **Tidak ditemukan (Bersih)**

### Tahap 17: Final Git, Log, dan Pengumpulan

- Seluruh tahapan Worksheet Pertemuan 6 (Tahap 0–17) telah selesai diimplementasikan, di-commit per tahap, dan di-push ke remote GitHub.
- Working tree bersih, tidak mengandung secret, token, keystore, atau file build.
- Aplikasi akhir: **Course Explorer v2** dengan identitas **Made Darma Krisaryawan (`2415051081`)**.

---

## Worksheet Pertemuan 7: RESTful API, Backend Services & Database Integration

- **Nama Mahasiswa**: Made Darma Krisaryawan
- **NIM**: 2415051081
- **Branch Utama**: `main` (lanjutan langsung dari Pertemuan 6; snapshot akhir Pertemuan 6 ditandai tag `pertemuan-6-final` pada commit `95ce995`).

### Tahap 0: Persiapan Project, Repository, dan Dependency

- Menggunakan project **Course Explorer v2** dari Pertemuan 6 sebagai basis **Course Data Manager**.
- Menambahkan dependency `http` (`flutter pub add http`) dan menjalankan `flutter pub get`.
- Struktur layer Pertemuan 6 (`models/`, `services/`, `repositories/`, `providers/`, `screens/`, `widgets/`) dan identitas mahasiswa tetap terjaga.

### Tahap 1: Membaca REST Endpoint dan JSON

Pengujian endpoint REST API praktikum (**Course API - Pertemuan 7**) dilakukan menggunakan `curl`:

- **Base URL (`apiBaseUrl`)**: `https://course-api-pearl.vercel.app`
- **URL Endpoint GET**: `https://course-api-pearl.vercel.app/courses`
- **HTTP Method**: `GET`
- **Resource**: `courses`
- **Status Code**: `200 OK`
- **Content-Type**: `application/json; charset=utf-8`
- **Daftar Operasi yang Didukung**: `GET /courses`, `GET /courses?status=active`, `GET /courses/:id`, `POST /courses`, `PUT /courses/:id`, `PATCH /courses/:id`, `DELETE /courses/:id` (error code: `400`, `404`, `409`).

#### Contoh Response Body
```json
[
  {
    "id": 5,
    "code": "MOB05",
    "title": "REST API & Database",
    "credits": 2,
    "status": "active",
    "created_at": "2026-10-21T03:28:09.790592Z"
  }
]
```

#### Identifikasi Field JSON
| Field JSON | Tipe | Keterangan |
|------------|------|------------|
| `id` | `int` | Primary key / ID unik course |
| `code` | `String` | Kode course unik (contoh: `MOB05`) |
| `title` | `String` | Nama / judul course |
| `credits` | `int` | Jumlah SKS |
| `status` | `String` | Status course (`planned`, `active`, atau `done`) |
| `created_at` | `String` | Timestamp ISO-8601 waktu pembuatan data |

### Tahap 2: HTTP GET dari Flutter

- Menambahkan konstanta `apiBaseUrl = 'https://course-api-pearl.vercel.app'` dan `apiUrl = '$apiBaseUrl/courses'` di `lib/main.dart`.
- Menambahkan function asynchronous sementara `fetchCourses()` menggunakan `http.get(Uri.parse(apiUrl))` yang memeriksa `statusCode == 200` dan mem-parsing `jsonDecode(response.body) as List<dynamic>`.
- Jumlah item ditampilkan melalui `debugPrint` saat aplikasi dimulai.
- Pengujian endpoint salah (`/coursez`) mengembalikan status `404` dan memicu `Exception('HTTP 404: ...')`; setelah uji selesai, endpoint dikembalikan ke `/courses`.

### Tahap 3: Model Dart (`Course.fromJson()` dan `toJson()`)

- Memperbarui `lib/models/course.dart` dengan field `id` (`int?` nullable), `code`, `title`, `credits`, dan `status` (default `'planned'`).
- Menyesuaikan `Course.fromJson()` agar aman jika `status` bernilai null (`?? 'planned'`).
- Memperbarui `fetchCourses()` di `lib/main.dart` agar mengonversi response JSON menjadi `List<Course>`.
- Menampilkan `code`, `credits`, `title`, dan `status` pada `CourseCard`.

### Tahap 4: Memindahkan HTTP ke Service Layer

- Membuat `lib/services/course_api_service.dart` berisi class `CourseApiService(baseUrl)` dengan method `Future<List<Course>> getCourses()`.
- Memindahkan seluruh pemanggilan `http.get` dan `jsonDecode` dari `lib/main.dart` ke `CourseApiService`.
- Mengubah dependency `CourseRepository` dari `CourseService` menjadi `CourseApiService` (`loadCourses()` → `getCourses()`).
- Menghapus `lib/services/course_service.dart` dengan `git rm` karena sudah digantikan oleh `CourseApiService`.

### Tahap 5: Loading, Success, Empty, dan Error State

- Membuat widget reusable `lib/widgets/error_view.dart` (`ErrorView`) berisi pesan error dan tombol `Coba Lagi` (retry).
- Memperbarui `AsyncCourseListSection` untuk menangani 4 kondisi async secara eksplisit: `isLoading` (`CircularProgressIndicator`), `error != null` (`ErrorView`), `courses.isEmpty` (`Data course belum tersedia`), dan success (daftar `CourseCard`).
- `loadCourses()` tetap dipanggil sekali saat `CourseProvider` dibuat di `main.dart` (bukan di dalam `build()`).

### Tahap 6: HTTP POST — Membuat Resource Baru

- Menambahkan method `createCourse(Course course)` pada `CourseApiService`, `CourseRepository`, dan `CourseProvider` (setelah berhasil langsung memanggil `loadCourses()`).
- Membuat form `lib/screens/course_form_page.dart` untuk input `code`, `title`, `credits`, dan `status` (`planned`/`active`/`done`) lengkap dengan validasi.
- Menonaktifkan tombol **Simpan Course** saat `_isSaving == true` untuk mencegah submit ganda, menampilkan `SnackBar`, dan memeriksa `if (!mounted) return;` setelah `await`.
- Menambahkan tombol **`+ Tambah Course`** pada `HomePage` dan `CoursesPage` sesuai mockup worksheet (**Course Data Manager**).

### Tahap 11: Skema Database Supabase (`courses`)

Tabel `public.courses` dibuat pada Supabase (PostgreSQL) dengan struktur:

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | `bigint (identity)` | Primary key |
| `code` | `text` | Kode course (`unique`, `not null`) |
| `title` | `text` | Judul course (`not null`) |
| `credits` | `integer` | Jumlah SKS (`check > 0`) |
| `status` | `text` | `planned` / `active` / `done` (`CHECK constraint`) |
| `created_at` | `timestamp with time zone` | Waktu pembuatan (otomatis) |

**Catatan Keamanan (RLS):** Row Level Security (RLS) diaktifkan dengan policy permisif (`using (true)`, `with check (true)`) **khusus untuk kebutuhan praktikum/laboratorium**, bukan pola produksi.

### Tahap 16: Integrasi Course Data Manager

Aplikasi **Course Data Manager** (pengembangan dari Course Explorer v2) telah selesai diintegrasikan dengan backend **Supabase** menggunakan arsitektur:
`UI / Screens` → `CourseProvider` → `CourseRepository` → `CourseDataSource` → `CourseSupabaseService`

**Hasil Pengujian Integrasi:**
- Read / SELECT: Berhasil memuat data awal dari tabel `courses`.
- Create / INSERT: Berhasil menambah course baru dan tersimpan di database.
- Update / UPDATE: Berhasil mengubah data course dan ter-refresh di UI.
- Delete / DELETE: Berhasil menghapus course dengan dialog konfirmasi dan membersihkan favorites.
- Error & Retry State: Teruji tanpa crash saat nama tabel/koneksi salah.

### Tahap 17: Debugging, Network Failure & Security Check

**Pengujian Kasus Error:**
- **Kasus A (Path Salah / 404):** Diuji dengan mengubah nama tabel sementara; `ErrorView` tampil informatif dengan tombol Retry tanpa crash.
- **Kasus B (Offline / Network Failure):** Diuji dalam kondisi tanpa koneksi; aplikasi tidak crash dan menampilkan pesan error.
- **Kasus D (RLS / Permission `42501`):** Teruji saat role `anon` belum diberi `GRANT`; aplikasi menampilkan pesan error PostgreSQL dengan rapi.
- **Kasus E (Duplicate Data):** Penambahan `code` duplikat ditolak constraint `unique` di database dan ditampilkan via `SnackBar`.

**Security Checklist:**
- Tidak ada `service_role` key, password database, atau file `.env` rahasia di dalam repository.
- Policy RLS permisif hanya digunakan untuk lingkungan praktikum.

---

## Worksheet 9: Authentication, Authorization & Push Notifications

- **Branch**: `feature/auth-notification`
- **Studi Kasus**: Pengembangan langsung dari project **Course Data Manager** (bukan project baru KosFinder).

### Praktik 1: Authentication Flow

- Menambahkan `lib/services/auth_service.dart` (`AuthService`) untuk `register`, `login`, `logout`, `currentUser`, dan `currentSession` menggunakan Supabase Auth.
- Menambahkan `lib/screens/register_page.dart` (`RegisterPage`) dengan input email, password, konfirmasi password, dan validasi.
- Menambahkan `lib/screens/login_page.dart` (`LoginPage`) dengan input email, password, navigasi ke Register, dan redirect ke `MainNavigationPage` setelah login berhasil.
- Mengarahkan `home` pada `lib/main.dart` ke `LoginPage`.

### Praktik 2: Logout dan Session

- Menambahkan `lib/app_keys.dart` (`navigatorKey` dan `messengerKey`) untuk navigasi/SnackBar global.
- Menambahkan pengecekan session saat aplikasi dimulai (`AuthService.instance.isLoggedIn`): otomatis masuk ke `MainNavigationPage` jika session aktif, atau `LoginPage` jika belum login.
- Menambahkan listener `onAuthStateChange` di `main.dart` untuk redirect otomatis saat `AuthChangeEvent.signedOut`.
- Menambahkan tombol **Logout** (`Icons.logout`) pada AppBar `HomePage`.

### Praktik 3: Menambahkan Role Pengguna

- Menambahkan script SQL `supabase/sql/praktik_3_profiles.sql` (tabel `public.profiles`, RLS `profiles_select_own`, dan trigger `handle_new_user()`).
- Memperbarui `AuthService.register()` agar mengirim `name` dan `role` (`seeker` / `owner`) ke metadata user.
- Memperbarui `RegisterPage` dengan input **Nama Lengkap** dan dropdown **Daftar sebagai** (`seeker` / `owner`).
- Menambahkan `lib/services/profile_service.dart` (`UserProfile` dan `ProfileService.getMyProfile()`).
- Memperbarui `HomePage` untuk menampilkan kartu profil pengguna aktif (Nama, Email, dan Role).
