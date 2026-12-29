import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadirku_mobile/main.dart';
import 'package:hadirku_mobile/models/dashboard_models.dart';
import 'package:hadirku_mobile/screens/auth_screens.dart';
import 'package:hadirku_mobile/screens/dashboard_shell.dart';
import 'package:hadirku_mobile/screens/profil_screens.dart';
import 'package:hadirku_mobile/widgets/hadirku_components.dart';

void main() {
  testWidgets('Beranda starts clean with empty states and 4 employee tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const HadirkuApp());

    expect(find.text('Halo'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HadirkuBadge),
        matching: find.text('Belum absen'),
      ),
      findsOneWidget,
    );
    expect(find.text('Lokasi kantor belum dimuat'), findsOneWidget);
    expect(find.text('Absen masuk'), findsOneWidget);
    expect(find.text('Jatah cuti tahunan'), findsOneWidget);
    expect(find.text('0 dari 0 hari'), findsOneWidget);
    expect(find.text('Pengajuan terakhir'), findsOneWidget);
    expect(find.text('Belum ada pengajuan.'), findsOneWidget);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Pengajuan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Persetujuan'), findsNothing);
  });

  testWidgets(
      'Check-in, out-of-radius, check-out, and 3s auto-reset work without dummy data',
      (tester) async {
    await tester.pumpWidget(const HadirkuApp());

    // 02 -> 03 Konfirmasi absen masuk
    await tester.tap(find.text('Absen masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Radius 50 m'), findsOneWidget);
    expect(find.text('Kantor (WFO)'), findsOneWidget);
    expect(find.text('Di luar radius'), findsNothing);

    // 03 -> 05 Di luar radius (via map tap) -> back to 03
    await tester.tap(find.byType(OfficeRadiusMap));
    await tester.pumpAndSettle();
    expect(find.text('Di luar radius'), findsOneWidget);
    expect(find.text('Anda di luar radius kantor'), findsOneWidget);
    await tester.tap(find.text('Perbarui lokasi'));
    await tester.pumpAndSettle();

    // 03 -> 04 Absen masuk tercatat
    await tester.tap(find.text('Konfirmasi absen masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Absen masuk tercatat'), findsOneWidget);

    // 04 -> 06 Beranda, sudah masuk
    await tester.tap(find.text('Kembali ke beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Hari ini, WFO'), findsOneWidget);
    expect(find.text('Absen pulang'), findsOneWidget);

    // 06 -> 06a Konfirmasi absen pulang -> Konfirmasi
    await tester.tap(find.text('Absen pulang'));
    await tester.pumpAndSettle();
    expect(find.text('Konfirmasi absen pulang'), findsOneWidget);
    await tester.tap(find.text('Konfirmasi absen pulang'));
    await tester.pumpAndSettle();
    expect(find.text('Absen pulang tercatat'), findsOneWidget);
    expect(find.text('Sudah absen pulang'), findsOneWidget);

    // Automatically refreshes back to Absen masuk after 3 seconds.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Absen masuk'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(HadirkuBadge),
        matching: find.text('Belum absen'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Riwayat, Pengajuan, Ajukan izin, and Profil empty states work',
      (tester) async {
    await tester.pumpWidget(const HadirkuApp());

    // 07 Riwayat empty state
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada data riwayat presensi.'), findsOneWidget);

    // 08 Pengajuan empty state -> 09 Ajukan izin -> submit new item
    await tester.tap(find.text('Pengajuan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pengajuan.'), findsOneWidget);

    await tester.tap(find.text('Ajukan izin'));
    await tester.pumpAndSettle();
    expect(find.text('Jenis izin'), findsOneWidget);
    expect(find.text('Urutan persetujuan'), findsOneWidget);

    // Pick date & enter reason since form starts empty
    await tester.tap(find.widgetWithText(TextField, 'Pilih tanggal izin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hari ini'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tulis alasan singkat'),
      'Keperluan keluarga',
    );
    await tester.tap(find.text('Kirim pengajuan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengajuan berhasil dikirim'), findsOneWidget);
    expect(find.text('Belum ada pengajuan.'), findsNothing);

    // 11 Profil -> Ganti sandi, Perangkat terdaftar, Foto profil, Keluar -> Masuk
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Karyawan'), findsWidgets);

    await tester.tap(find.text('Ganti sandi'));
    await tester.pumpAndSettle();
    expect(find.text('Ketentuan sandi'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perangkat terdaftar'));
    await tester.pumpAndSettle();
    expect(find.text('Aktivitas terakhir'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Foto profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Foto profil'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih dari galeri'), findsOneWidget);
    expect(find.text('Ambil foto dari kamera'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Hadirku'), findsOneWidget);
    expect(find.text('Akun percobaan (dummy)'), findsNothing);

    // 01 Masuk -> 01a Lupa sandi
    await tester.tap(find.text('Lupa sandi'));
    await tester.pumpAndSettle();
    expect(find.text('Cara kerja reset sandi'), findsOneWidget);
    await tester.tap(find.text('Kembali ke Masuk'));
    await tester.pumpAndSettle();
  });

  testWidgets('Manager screens render clean empty states without dummy data',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardShell(initialPreset: DashboardPreset.atasanTim),
      ),
    );

    expect(find.text('Beranda tim'), findsOneWidget);
    expect(find.text('Belum ada anggota tim.'), findsOneWidget);
    expect(find.text('Belum ada pengajuan yang perlu persetujuan.'),
        findsOneWidget);
    expect(find.text('Persetujuan'), findsOneWidget);

    await tester.tap(find.text('Persetujuan'));
    await tester.pumpAndSettle();
    expect(find.text('0 menunggu'), findsOneWidget);
    expect(find.text('Belum ada pengajuan yang menunggu persetujuan.'),
        findsOneWidget);

    await tester.tap(find.text('Sudah diputuskan'));
    await tester.pumpAndSettle();
    expect(find.text('0 bulan ini'), findsOneWidget);
    expect(find.text('Belum ada pengajuan yang sudah diputuskan.'),
        findsOneWidget);
  });

  testWidgets('MasukScreen starts empty and handles very small viewport heights',
      (tester) async {
    tester.view.physicalSize = const Size(390, 24);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(home: MasukScreen(onLoginSuccess: (_) {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Hadirku'), findsOneWidget);
    final fields = find.byType(TextField);
    expect(tester.widget<TextField>(fields.at(0)).controller!.text, isEmpty);
    expect(tester.widget<TextField>(fields.at(1)).controller!.text, isEmpty);
  });

  testWidgets(
      'GantiSandiScreen starts empty, toggles password eye, and highlights rules in blue when met',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GantiSandiScreen()),
    );

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      final tf = tester.widget<TextField>(fields.at(i));
      expect(tf.controller!.text, isEmpty);
      expect(tf.obscureText, isTrue);
    }

    await tester.tap(find.byTooltip('Lihat sandi').at(1));
    await tester.pump();
    expect(tester.widget<TextField>(fields.at(1)).obscureText, isFalse);

    await tester.enterText(fields.at(0), 'SandiLama1');
    await tester.enterText(fields.at(1), 'SandiBaru99');
    await tester.pump();

    expect(
      tester.widget<Text>(find.text('Minimal 8 karakter')).style!.color,
      HadirkuColors.blueInk,
    );
    expect(
      tester.widget<Text>(find.text('Mengandung huruf dan angka')).style!.color,
      HadirkuColors.blueInk,
    );
    expect(
      tester.widget<Text>(find.text('Berbeda dari sandi saat ini')).style!.color,
      HadirkuColors.blueInk,
    );

    await tester.enterText(fields.at(1), 'SandiBaru12345678901234567890');
    await tester.pump();
    expect(tester.widget<TextField>(fields.at(1)).controller!.text.length, 20);
  });

  testWidgets(
      'CheckInSuccessIllustration keeps exact 4:3 aspect ratio in any container size',
      (tester) async {
    for (final boxSize in const [
      Size(400, 120),
      Size(160, 300),
      Size(320, 260),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: boxSize.width,
                height: boxSize.height,
                child: const CheckInSuccessIllustration(progress: 1.0),
              ),
            ),
          ),
        ),
      );
      final paintSize = tester.getSize(
        find.descendant(
          of: find.byType(CheckInSuccessIllustration),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(
        paintSize.width / paintSize.height,
        moreOrLessEquals(240 / 180, epsilon: 0.01),
      );
    }
  });

  testWidgets('Top notifications validate login and stay unified across flows',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: MasukScreen(onLoginSuccess: (_) {})),
    );
    final fields = find.byType(TextField);

    // Both fields start empty -> tapping Masuk warns username first.
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Username belum diisi'), findsOneWidget);

    // Fill username only -> warns password and replaces previous banner cleanly.
    await tester.enterText(fields.at(0), 'karyawan01');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Sandi belum diisi'), findsOneWidget);
    expect(find.text('Username belum diisi'), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Sandi belum diisi'), findsNothing);
  });
}
