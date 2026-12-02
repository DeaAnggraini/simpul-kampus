<?php
require __DIR__ . '/kelas_util.php';
$saya = penggunaDariToken();
$folder = __DIR__ . '/uploads/materi/';

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    if (!aksesKelas($saya, (int) ($_GET['kelas_id'] ?? 0))) kirim(404, ['pesan' => 'Kelas tidak ditemukan.']);
    $q = db()->prepare('SELECT id, judul, nama_asli, ukuran, dibuat FROM materi WHERE kelas_id = ? ORDER BY id DESC');
    $q->execute([(int) $_GET['kelas_id']]);
    kirim(200, ['data' => $q->fetchAll()]);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') kirim(405, ['pesan' => 'Metode tidak didukung.']);
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Hanya dosen yang dapat mengunggah materi.']);
$kelasId = (int) ($_POST['kelas_id'] ?? 0);
if (!aksesKelas($saya, $kelasId)) kirim(404, ['pesan' => 'Kelas tidak ditemukan.']);

$judul = trim((string) ($_POST['judul'] ?? ''));
if ($judul === '' || mb_strlen($judul) > 150) kirim(422, ['pesan' => 'Judul wajib diisi, maksimal 150 karakter.']);

$f = $_FILES['berkas'] ?? null;
if (!$f || $f['error'] !== UPLOAD_ERR_OK) kirim(422, ['pesan' => 'Berkas gagal diunggah. Maksimal 5 MB.']);
if ($f['size'] > 5 * 1024 * 1024) kirim(422, ['pesan' => 'Ukuran berkas maksimal 5 MB.']);

$izin = [
    'pdf'  => ['application/pdf'],
    'docx' => ['application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'application/zip'],
    'doc'  => ['application/msword', 'application/CDFV2'],
];
$ext = strtolower(pathinfo($f['name'], PATHINFO_EXTENSION));
$mime = (new finfo(FILEINFO_MIME_TYPE))->file($f['tmp_name']);
if (!isset($izin[$ext]) || !in_array($mime, $izin[$ext], true)) {
    kirim(422, ['pesan' => 'Hanya berkas PDF, DOC, atau DOCX.']);
}

if (!is_dir($folder)) mkdir($folder, 0775, true);
$baru = bin2hex(random_bytes(12)) . '.' . $ext; // nama dari pengguna tidak pernah dipakai di disk
if (!move_uploaded_file($f['tmp_name'], $folder . $baru)) kirim(500, ['pesan' => 'Gagal menyimpan berkas.']);

// shortcut: materi belum bisa dihapus atau diganti oleh dosen
db()->prepare('INSERT INTO materi (kelas_id, judul, nama_asli, berkas, ukuran) VALUES (?, ?, ?, ?, ?)')
    ->execute([$kelasId, $judul, mb_substr(basename($f['name']), 0, 150), $baru, (int) $f['size']]);
kirim(200, ['pesan' => 'Materi terunggah.']);