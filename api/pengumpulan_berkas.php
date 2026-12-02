<?php
require __DIR__ . '/kelas_util.php';
require __DIR__ . '/berkas_util.php';
if ($_SERVER['REQUEST_METHOD'] !== 'POST') kirim(405, ['pesan' => 'Gunakan metode POST.']);
$saya = penggunaDariToken();
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Hanya mahasiswa yang dapat mengumpulkan tugas.']);

$tid = (int) ($_POST['tugas_id'] ?? 0);
$q = db()->prepare('SELECT id, kelas_id, (tenggat < NOW()) AS lewat FROM tugas WHERE id = ?');
$q->execute([$tid]);
$tugas = $q->fetch();
if (!$tugas || !aksesKelas($saya, (int) $tugas['kelas_id'])) kirim(404, ['pesan' => 'Tugas tidak ditemukan.']);
if ((int) $tugas['lewat'] === 1) kirim(422, ['pesan' => 'Tenggat sudah lewat.']);

[$baru, $asli, $ukuran] = simpanBerkas($_FILES['berkas'] ?? null, __DIR__ . '/uploads/tugas/');

$q = db()->prepare('SELECT berkas FROM pengumpulan_berkas WHERE tugas_id = ? AND mahasiswa_id = ?');
$q->execute([$tid, $saya['id']]);
$lama = (string) $q->fetchColumn();

db()->prepare(
    'INSERT INTO pengumpulan_berkas (tugas_id, mahasiswa_id, nama_asli, berkas, ukuran) VALUES (?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE nama_asli = ?, berkas = ?, ukuran = ?, dikirim = NOW()'
)->execute([$tid, $saya['id'], $asli, $baru, $ukuran, $asli, $baru, $ukuran]);
if ($lama !== '') @unlink(__DIR__ . '/uploads/tugas/' . basename($lama));
kirim(200, ['pesan' => 'Berkas tugas terkirim.']);