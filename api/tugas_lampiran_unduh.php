<?php
require __DIR__ . '/kelas_util.php';
$saya = penggunaDariToken();
$q = db()->prepare(
    'SELECT t.kelas_id, l.nama_asli, l.berkas
     FROM tugas t JOIN tugas_lampiran l ON l.tugas_id = t.id WHERE t.id = ?'
);
$q->execute([(int) ($_GET['tugas_id'] ?? 0)]);
$b = $q->fetch();
// Kelas yang bukan milik Anda dijawab sama seperti lampiran yang tidak ada
if (!$b || !aksesKelas($saya, (int) $b['kelas_id'])) kirim(404, ['pesan' => 'Lampiran tidak ditemukan.']);
$jalur = __DIR__ . '/uploads/lampiran/' . basename($b['berkas']);
if (!is_file($jalur)) kirim(404, ['pesan' => 'Berkas tidak ditemukan di server.']);
header('Content-Type: application/octet-stream');
header('Content-Length: ' . filesize($jalur));
header('Content-Disposition: attachment; filename="' . rawurlencode($b['nama_asli']) . '"');
readfile($jalur);