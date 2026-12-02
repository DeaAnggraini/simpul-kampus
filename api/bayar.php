<?php
require __DIR__ . '/koneksi.php';
if ($_SERVER['REQUEST_METHOD'] !== 'POST') kirim(405, ['pesan' => 'Gunakan metode POST.']);
$saya = penggunaDariToken();
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa.']);

// shortcut: simulasi. Di sistem nyata status lunas datang dari notifikasi penyedia pembayaran, bukan dari ponsel.
$q = db()->prepare(
    "UPDATE tagihan SET status = 'lunas', dibayar_pada = NOW()
     WHERE id = ? AND mahasiswa_id = ? AND status = 'belum'"
);
$q->execute([(int) (bacaJson()['tagihan_id'] ?? 0), (int) $saya['id']]);
if ($q->rowCount() === 0) kirim(404, ['pesan' => 'Tagihan tidak ditemukan atau sudah lunas.']);
kirim(200, ['pesan' => 'Pembayaran simulasi tercatat.']);