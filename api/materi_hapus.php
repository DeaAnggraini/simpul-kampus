<?php
require __DIR__ . '/kelas_util.php';
if ($_SERVER['REQUEST_METHOD'] !== 'POST') kirim(405, ['pesan' => 'Gunakan metode POST.']);
$saya = penggunaDariToken();
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Hanya dosen yang dapat menghapus materi.']);

$id = (int) (bacaJson()['id'] ?? 0);
$q = db()->prepare('SELECT kelas_id, berkas FROM materi WHERE id = ?');
$q->execute([$id]);
$m = $q->fetch();
if (!$m || !aksesKelas($saya, (int) $m['kelas_id'])) kirim(404, ['pesan' => 'Materi tidak ditemukan.']);

db()->prepare('DELETE FROM materi WHERE id = ?')->execute([$id]);
@unlink(__DIR__ . '/uploads/materi/' . basename($m['berkas']));
kirim(200, ['pesan' => 'Materi dihapus.']);