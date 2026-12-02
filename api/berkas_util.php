<?php
require_once __DIR__ . '/koneksi.php';

/** Validasi dan simpan PDF/DOC/DOCX (maks 5 MB). Hasil: [nama_di_disk, nama_asli, ukuran]. */
function simpanBerkas(?array $f, string $folder): array
{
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
    $baru = bin2hex(random_bytes(12)) . '.' . $ext;
    if (!move_uploaded_file($f['tmp_name'], $folder . $baru)) kirim(500, ['pesan' => 'Gagal menyimpan berkas.']);
    return [$baru, mb_substr(basename($f['name']), 0, 150), (int) $f['size']];
}

function kirimBerkas(string $path, string $namaAsli): never
{
    if (!is_file($path)) kirim(404, ['pesan' => 'Berkas tidak ditemukan.']);
    $tipe = [
        'pdf'  => 'application/pdf',
        'doc'  => 'application/msword',
        'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    ][strtolower(pathinfo($path, PATHINFO_EXTENSION))] ?? 'application/octet-stream';
    header('Content-Type: ' . $tipe);
    header('Content-Length: ' . filesize($path));
    header("Content-Disposition: attachment; filename*=UTF-8''" . rawurlencode($namaAsli));
    readfile($path);
    exit;
}