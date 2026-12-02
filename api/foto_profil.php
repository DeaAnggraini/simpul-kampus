<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa.']);
$folder = __DIR__ . '/uploads/foto/';

$ambilNama = function () use ($saya) {
    $q = db()->prepare('SELECT foto FROM mahasiswa WHERE pengguna_id = ?');
    $q->execute([$saya['id']]);
    return (string) $q->fetchColumn();
};

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $nama = $ambilNama();
    $path = $folder . basename($nama);
    if ($nama === '' || !is_file($path)) kirim(404, ['pesan' => 'Foto belum ada.']);
    header('Content-Type: ' . mime_content_type($path));
    header('Cache-Control: private, max-age=86400'); // nama file unik per unggahan
    readfile($path);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') kirim(405, ['pesan' => 'Metode tidak didukung.']);

$f = $_FILES['foto'] ?? null;
if (!$f || $f['error'] !== UPLOAD_ERR_OK)
    kirim(422, ['pesan' => 'Foto gagal diunggah. Maksimal 2 MB.']);
if ($f['size'] > 2 * 1024 * 1024)
    kirim(422, ['pesan' => 'Ukuran foto maksimal 2 MB.']);

$mime = (new finfo(FILEINFO_MIME_TYPE))->file($f['tmp_name']);
$ext  = ['image/jpeg' => 'jpg', 'image/png' => 'png'][$mime] ?? null;
if (!$ext || !getimagesize($f['tmp_name']))
    kirim(422, ['pesan' => 'Hanya file JPG atau PNG.']);

if (!is_dir($folder)) mkdir($folder, 0775, true);
$baru = bin2hex(random_bytes(12)) . '.' . $ext;
if (!move_uploaded_file($f['tmp_name'], $folder . $baru))
    kirim(500, ['pesan' => 'Gagal menyimpan foto.']);

$lama = $ambilNama();
db()->prepare('UPDATE mahasiswa SET foto = ? WHERE pengguna_id = ?')
    ->execute([$baru, $saya['id']]);
if ($lama !== '') @unlink($folder . basename($lama));
kirim(200, ['foto' => $baru]);