<?php
require __DIR__ . '/kelas_util.php';
require __DIR__ . '/berkas_util.php';
if ($_SERVER['REQUEST_METHOD'] !== 'POST') kirim(405, ['pesan' => 'Gunakan metode POST.']);
$saya = penggunaDariToken();
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Hanya dosen yang dapat melampirkan berkas tugas.']);

$tid = (int) ($_POST['tugas_id'] ?? 0);
$q = db()->prepare(
    'SELECT t.id FROM tugas t JOIN kelas k ON k.id = t.kelas_id
     WHERE t.id = ? AND k.dosen_id = ?'
);
$q->execute([$tid, $saya['id']]);
if (!$q->fetch()) kirim(404, ['pesan' => 'Tugas tidak ditemukan.']);

$dir = __DIR__ . '/uploads/lampiran/';
if (!is_dir($dir)) mkdir($dir, 0775, true);
[$baru, $asli, $ukuran] = simpanBerkas($_FILES['berkas'] ?? null, $dir);

$q = db()->prepare('SELECT berkas FROM tugas_lampiran WHERE tugas_id = ?');
$q->execute([$tid]);
$lama = (string) $q->fetchColumn();

db()->prepare(
    'INSERT INTO tugas_lampiran (tugas_id, nama_asli, berkas, ukuran) VALUES (?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE nama_asli = ?, berkas = ?, ukuran = ?, dibuat = NOW()'
)->execute([$tid, $asli, $baru, $ukuran, $asli, $baru, $ukuran]);
if ($lama !== '') @unlink($dir . basename($lama));
kirim(200, ['pesan' => 'Lampiran tugas terkirim.']);