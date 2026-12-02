<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Khusus dosen.']);
$dir = __DIR__ . '/uploads/foto/';

$q = db()->prepare('SELECT foto FROM dosen_profil WHERE pengguna_id = ?');
$q->execute([$saya['id']]);
$lama = $q->fetchColumn() ?: null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $f = $_FILES['foto'] ?? null;
    if (!$f || $f['error'] !== UPLOAD_ERR_OK) kirim(422, ['pesan' => 'Pilih foto terlebih dahulu.']);
    if ($f['size'] > 2 * 1024 * 1024) kirim(422, ['pesan' => 'Ukuran foto maksimal 2 MB.']);
    $mime = (new finfo(FILEINFO_MIME_TYPE))->file($f['tmp_name']);
    $ekstensi = ['image/jpeg' => 'jpg', 'image/png' => 'png'][$mime] ?? null;
    if (!$ekstensi) kirim(422, ['pesan' => 'Foto harus berformat JPG atau PNG.']);
    if (!is_dir($dir)) mkdir($dir, 0775, true);
    $nama = 'd' . $saya['id'] . '_' . bin2hex(random_bytes(8)) . '.' . $ekstensi;
    if (!move_uploaded_file($f['tmp_name'], $dir . $nama)) kirim(500, ['pesan' => 'Foto gagal disimpan.']);
    db()->prepare(
        'INSERT INTO dosen_profil (pengguna_id, foto) VALUES (?, ?)
         ON DUPLICATE KEY UPDATE foto = VALUES(foto)'
    )->execute([$saya['id'], $nama]);
    if ($lama && preg_match('/^[\w.]+$/', $lama)) @unlink($dir . $lama);
    kirim(200, ['pesan' => 'Foto diperbarui.']);
}

if (!$lama || !preg_match('/^[\w.]+$/', $lama) || !is_file($dir . $lama)) {
    kirim(404, ['pesan' => 'Belum ada foto.']);
}
header('Content-Type: ' . (str_ends_with($lama, '.png') ? 'image/png' : 'image/jpeg'));
readfile($dir . $lama);