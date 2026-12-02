<?php
require __DIR__ . '/koneksi.php';
penggunaDariToken(); // semua peran yang login boleh melihat
$data = db()->query(
    'SELECT id, judul, mulai, selesai, jenis FROM kalender_akademik ORDER BY mulai LIMIT 300'
)->fetchAll();
kirim(200, ['data' => $data]);