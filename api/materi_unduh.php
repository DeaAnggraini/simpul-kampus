<?php
require __DIR__ . '/kelas_util.php';
$saya = penggunaDariToken();
$q = db()->prepare('SELECT kelas_id, nama_asli, berkas FROM materi WHERE id = ?');
$q->execute([(int) ($_GET['id'] ?? 0)]);
$m = $q->fetch();
if (!$m || !aksesKelas($saya, (int) $m['kelas_id'])) kirim(404, ['pesan' => 'Berkas tidak ditemukan.']);

$path = __DIR__ . '/uploads/materi/' . basename($m['berkas']);
if (!is_file($path)) kirim(404, ['pesan' => 'Berkas tidak ditemukan.']);

$tipe = [
    'pdf'  => 'application/pdf',
    'doc'  => 'application/msword',
    'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
][strtolower(pathinfo($path, PATHINFO_EXTENSION))] ?? 'application/octet-stream';
header('Content-Type: ' . $tipe);
header('Content-Length: ' . filesize($path));
header("Content-Disposition: attachment; filename*=UTF-8''" . rawurlencode($m['nama_asli']));
readfile($path);
exit;