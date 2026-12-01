import 'dotenv/config'
import bcrypt from 'bcrypt'
import express from 'express';
import cors from 'cors';
import pool from './config/database.js'
import upload from './middleware/upload.js';

const app = express();
app.use(cors());
app.use(express.json());

const port = process.env.PORT || 3000;

app.get('/cek-db', async (req, res) => {
  try{
    const result = await pool.query('SELECT NOW()');
    res.json({pesan : 'database terhubung', waktu: result.rows[0].now})
  }catch (err){
    res.status(500).json({error: err.message})
  }
});

app.post('/register', async (req, res) =>{
   const { name, email, password } = req.body;

   if (!name || !email || !password) {
    return res.status(400).json({error: 'name, email, dan password wajib diisi'})
   }

   try {
    const hashedPassword = await bcrypt.hash(password, 10);

    const result = await pool.query(
      'INSERT INTO users (name, email, password) VALUES ($1, $2, $3) RETURNING id, name, email',
      [name, email, hashedPassword]
    );
    res.status(201).json({pesan : 'Registrasi Berhasil', user: result.rows[0]});
   }catch(err){
    // 23505 = kode PostgreSQL untuk data UNIQUE yang duplikat
    if (err.code === '23505'){
      return res.status(409).json({error: 'Email sudah terdaftar'})
    }
    res.status(500).json({error: err.message});
   }
});

app.post('/login', async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'email dan password wajib diisi' });
  }

  try {
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Email atau password salah' });
    }

    const user = result.rows[0];
    const cocok = await bcrypt.compare(password, user.password);

    if (!cocok) {
      return res.status(401).json({ error: 'Email atau password salah' });
    }

    res.json({
      pesan: 'Login berhasil',
      user: { id: user.id, name: user.name, email: user.email, foto: user.foto },
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/toko', async (req, res) => {
  try {
    const result = await pool.query(`
      SELECT t.id, t.nama, t.alamat, t.deskripsi,t.kategori, t.gambar,
        t.latitude, t.longitude,
        t.rating::float AS rating,
        COALESCE(
          json_agg(
            json_build_object(
              'id', m.id,
              'nama', m.nama,
              'harga', m.harga,
              'harga_normal', m.harga_normal,
              'deskripsi', m.deskripsi,
              'batas_jual', m.batas_jual,
              'gambar', m.gambar,
              'stok', m.stok
            ) ORDER BY m.id
          ) FILTER (
           WHERE m.id IS NOT NULL AND m.aktif AND m.stok > 0
              AND (m.batas_jual IS NULL OR m.batas_jual > NOW())
              ),
          '[]'
        ) AS menu
      FROM toko t
      LEFT JOIN menu m ON m.toko_id = t.id
      GROUP BY t.id
      HAVING COUNT(m.id) FILTER (
        WHERE m.aktif AND m.stok > 0
          AND (m.batas_jual IS NULL OR m.batas_jual > NOW())
      ) > 0
      ORDER BY t.id
    `);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/toko/terdekat', async (req, res) => {
  const lat = parseFloat(req.query.lat);
  const lng = parseFloat(req.query.lng);
  const radius = parseFloat(req.query.radius) || 5; // km

  if (isNaN(lat) || isNaN(lng)) {
    return res.status(400).json({ error: 'lat dan lng wajib diisi' });
  }

  try {
    const result = await pool.query(
      `SELECT * FROM (
         SELECT t.id, t.nama, t.alamat, t.latitude, t.longitude,
           6371 * acos(LEAST(1, GREATEST(-1,
             cos(radians($1)) * cos(radians(t.latitude)) *
             cos(radians(t.longitude) - radians($2)) +
             sin(radians($1)) * sin(radians(t.latitude))
           ))) AS jarak_km
         FROM toko t
         WHERE t.latitude IS NOT NULL AND t.longitude IS NOT NULL
       ) x
       WHERE jarak_km <= $3
       ORDER BY jarak_km`,
      [lat, lng, radius]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.use('/uploads', express.static('uploads'));

app.post('/toko', upload.single('gambar'), async (req, res) => {
  const { nama, alamat, deskripsi, kategori, latitude, longitude, pemilik_id } = req.body;

  if (!nama || !alamat || !pemilik_id) {
    return res.status(400).json({ error: 'nama, alamat, dan pemilik wajib diisi' });
  }

  const gambar = req.file ? `/uploads/${req.file.filename}` : null;

  try {
    const result = await pool.query(
      `INSERT INTO toko (nama, alamat, deskripsi, kategori, latitude, longitude, gambar, pemilik_id)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING *`,
      [nama, alamat, deskripsi, kategori, latitude || null, longitude || null, gambar, pemilik_id]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ganti foto profil
app.post('/users/:id/foto', upload.single('foto'), async (req, res) => {
  if (!req.file) return res.status(400).json({ error: 'Foto wajib dipilih' });
  const foto = `/uploads/${req.file.filename}`;
  try {
    const result = await pool.query(
      'UPDATE users SET foto = $1 WHERE id = $2 RETURNING id, name, email, foto',
      [foto, req.params.id]
    );
    if (result.rows.length === 0)
      return res.status(404).json({ error: 'User tidak ditemukan' });
    res.json({ user: result.rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// toko milik user
app.get('/users/:id/toko', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, nama, alamat, gambar FROM toko WHERE pemilik_id = $1 ORDER BY id',
      [req.params.id]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------- helper: cek apakah user pemilik toko ----------
async function cekPemilik(tokoId, userId) {
  if (!tokoId || !userId) return false;
  const r = await pool.query(
    'SELECT 1 FROM toko WHERE id = $1 AND pemilik_id = $2',
    [tokoId, userId]
  );
  return r.rowCount > 0;
}

// ---------- dashboard kelola toko ----------
app.get('/toko/:id/dashboard', async (req, res) => {
  const tokoId = req.params.id;
  try {
    if (!(await cekPemilik(tokoId, req.query.user_id))) {
      return res.status(403).json({ error: 'Kamu bukan pemilik toko ini' });
    }

    const diambilHariIni = `p.status = 'diambil' AND (p.diambil_pada AT TIME ZONE 'Asia/Jakarta')::date = (NOW() AT TIME ZONE 'Asia/Jakarta')::date`;

    const menu = await pool.query(
      `SELECT m.id, m.nama, m.deskripsi, m.harga, m.harga_normal, m.stok,
              m.gambar, m.batas_jual, m.aktif,
        COALESCE((
          SELECT SUM(p.jumlah) FROM pesanan p
          WHERE p.menu_id = m.id AND ${diambilHariIni}
        ), 0)::int AS terjual_hari_ini
       FROM menu m WHERE m.toko_id = $1 ORDER BY m.id DESC`,
      [tokoId]
    );

    const ringkasan = await pool.query(
      `SELECT
        COALESCE(SUM(p.jumlah) FILTER (WHERE ${diambilHariIni}), 0)::int AS terjual,
        COALESCE(SUM(p.total)  FILTER (WHERE ${diambilHariIni}), 0)::int AS pendapatan,
        COUNT(*) FILTER (
          WHERE p.status = 'dipesan' AND (p.batas_jual IS NULL OR p.batas_jual > NOW())
        )::int AS menunggu
      FROM pesanan p WHERE p.toko_id = $1`,
      [tokoId]
    );

    const pesanan = await pool.query(
      `SELECT p.id, p.nama_menu, p.jumlah, p.total, p.dibuat_pada, u.name AS pemesan,
        CASE WHEN p.status = 'dipesan' AND p.batas_jual IS NOT NULL AND p.batas_jual <= NOW()
              THEN 'kedaluwarsa' ELSE p.status END AS status
      FROM pesanan p JOIN users u ON u.id = p.user_id
      WHERE p.toko_id = $1 AND NOT COALESCE(p.hapus_toko, FALSE)
      ORDER BY (p.status = 'dipesan' AND (p.batas_jual IS NULL OR p.batas_jual > NOW())) DESC,
                p.dibuat_pada DESC
      LIMIT 50`,
      [tokoId]
    );

    res.json({
      ringkasan: ringkasan.rows[0],
      menu: menu.rows,
      pesanan: pesanan.rows,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------- tambah menu ----------
app.post('/toko/:id/menu', upload.single('gambar'), async (req, res) => {
  const { user_id, nama, deskripsi, harga, harga_normal, stok, batas_jual } = req.body;
  try {
    if (!(await cekPemilik(req.params.id, user_id))) {
      return res.status(403).json({ error: 'Kamu bukan pemilik toko ini' });
    }
    if (!nama || !harga || !batas_jual) {
      return res.status(400).json({ error: 'nama, harga, dan batas jual wajib diisi' });
    }
    const batas = new Date(batas_jual);
    if (isNaN(batas) || batas <= new Date()) {
      return res.status(400).json({ error: 'Batas jual harus di waktu yang akan datang' });
    }

    const gambar = req.file ? `/uploads/${req.file.filename}` : null;
    const result = await pool.query(
      `INSERT INTO menu (toko_id, nama, deskripsi, harga, harga_normal, stok, batas_jual, gambar)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING *`,
      [req.params.id, nama, deskripsi || null, parseInt(harga),
       harga_normal ? parseInt(harga_normal) : null,
       parseInt(stok) || 0, batas, gambar]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------- ubah menu ----------
app.put('/menu/:id', upload.single('gambar'), async (req, res) => {
  const { user_id, nama, deskripsi, harga, harga_normal, stok, batas_jual, aktif } = req.body;
  try {
    const m = await pool.query('SELECT toko_id FROM menu WHERE id = $1', [req.params.id]);
    if (m.rows.length === 0) return res.status(404).json({ error: 'Menu tidak ditemukan' });
    if (!(await cekPemilik(m.rows[0].toko_id, user_id))) {
      return res.status(403).json({ error: 'Kamu bukan pemilik toko ini' });
    }

    const batas = batas_jual ? new Date(batas_jual) : null;
    if (batas && isNaN(batas)) return res.status(400).json({ error: 'Batas jual tidak valid' });

    const gambar = req.file ? `/uploads/${req.file.filename}` : null;
    const result = await pool.query(
      `UPDATE menu SET nama=$1, deskripsi=$2, harga=$3, harga_normal=$4,
         stok=$5, batas_jual=$6, aktif=$7, gambar=COALESCE($8, gambar)
       WHERE id=$9 RETURNING *`,
      [nama, deskripsi || null, parseInt(harga),
       harga_normal ? parseInt(harga_normal) : null,
       parseInt(stok) || 0, batas, aktif !== 'false', gambar, req.params.id]
    );
    res.json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------- hapus menu ----------
app.delete('/menu/:id', async (req, res) => {
  try {
    const m = await pool.query('SELECT toko_id FROM menu WHERE id = $1', [req.params.id]);
    if (m.rows.length === 0) return res.status(404).json({ error: 'Menu tidak ditemukan' });
    if (!(await cekPemilik(m.rows[0].toko_id, req.query.user_id))) {
      return res.status(403).json({ error: 'Kamu bukan pemilik toko ini' });
    }
    await pool.query('DELETE FROM menu WHERE id = $1', [req.params.id]);
    res.json({ pesan: 'Menu dihapus' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------- pembeli membuat pesanan ----------
app.post('/pesanan', async (req, res) => {
  const { user_id, menu_id } = req.body;
  const jumlah = parseInt(req.body.jumlah);
  if (!user_id || !menu_id || !(jumlah >= 1)) {
    return res.status(400).json({ error: 'user_id, menu_id, dan jumlah wajib diisi' });
  }

  const client = await pool.connect();
  try {
    await client.query('BEGIN');

    // FOR UPDATE: kunci baris menu agar dua pembeli tidak mengambil stok terakhir bersamaan
    const r = await client.query(
      'SELECT id, toko_id, nama, harga, stok, batas_jual, aktif FROM menu WHERE id = $1 FOR UPDATE',
      [menu_id]
    );
    const m = r.rows[0];

    if (!m) throw { status: 404, msg: 'Menu tidak ditemukan' };
    if (!m.aktif) throw { status: 400, msg: 'Menu sedang tidak dijual' };
    if (m.batas_jual && new Date(m.batas_jual) <= new Date())
      throw { status: 400, msg: 'Batas waktu penjualan menu ini sudah lewat' };
    if (m.stok < jumlah) throw { status: 400, msg: `Stok tersisa ${m.stok}` };

    await client.query('UPDATE menu SET stok = stok - $1 WHERE id = $2', [jumlah, m.id]);
    const p = await client.query(
      `INSERT INTO pesanan (user_id, toko_id, menu_id, nama_menu, harga_satuan, jumlah, total, batas_jual)
      VALUES ($1,$2,$3,$4,$5,$6,$7,$8) RETURNING *`,
      [user_id, m.toko_id, m.id, m.nama, m.harga, jumlah, m.harga * jumlah, m.batas_jual]
    );

    await client.query('COMMIT');
    res.status(201).json(p.rows[0]);
  } catch (err) {
    await client.query('ROLLBACK');
    if (err.status) return res.status(err.status).json({ error: err.msg });
    res.status(500).json({ error: err.message });
  } finally {
    client.release();
  }
});

// ---------- pemilik mengubah status pesanan ----------
app.patch('/pesanan/:id/status', async (req, res) => {
  const { user_id, status } = req.body;
  if (!['diambil', 'dibatalkan'].includes(status)) {
    return res.status(400).json({ error: 'Status tidak valid' });
  }
  try {
    const r = await pool.query('SELECT * FROM pesanan WHERE id = $1', [req.params.id]);
    const p = r.rows[0];
    if (!p) return res.status(404).json({ error: 'Pesanan tidak ditemukan' });
    if (!(await cekPemilik(p.toko_id, user_id))) {
      return res.status(403).json({ error: 'Kamu bukan pemilik toko ini' });
    }
    if (p.status !== 'dipesan') {
      return res.status(400).json({ error: 'Pesanan sudah diproses' });
    }
    if (status === 'diambil' && p.batas_jual && new Date(p.batas_jual) <= new Date()) {
      return res.status(400).json({ error: 'Waktu pengambilan sudah habis' });
    }

    await pool.query(
      `UPDATE pesanan SET status = $1::varchar,
          diambil_pada = CASE WHEN $1::varchar = 'diambil' THEN NOW() ELSE NULL END
      WHERE id = $2`,
      [status, p.id]
    );

    res.json({ pesan: 'Status diperbarui' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/users/:id/pesanan', async (req, res) => {
  try {
    const r = await pool.query(
      `SELECT p.id, p.nama_menu, p.jumlah, p.total, p.dibuat_pada,
              CASE WHEN p.status = 'dipesan' AND p.batas_jual IS NOT NULL AND p.batas_jual <= NOW()
                   THEN 'kedaluwarsa' ELSE p.status END AS status,
              t.id AS toko_id, t.nama AS toko_nama, t.alamat AS toko_alamat,
              t.gambar AS toko_gambar, t.latitude, t.longitude
       FROM pesanan p JOIN toko t ON t.id = p.toko_id
       WHERE p.user_id = $1
         AND NOT COALESCE(p.hapus_pembeli, FALSE)
         AND (p.dibuat_pada AT TIME ZONE 'Asia/Jakarta')::date =
             (NOW() AT TIME ZONE 'Asia/Jakarta')::date
       ORDER BY p.dibuat_pada DESC`,
      [req.params.id]
    );
    const jumlah = r.rows.filter(
      (x) => x.status !== 'dibatalkan' && x.status !== 'kedaluwarsa'
    ).length;
    res.json({ jumlah, pesanan: r.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.delete('/pesanan/:id', async (req, res) => {
  const { user_id, peran } = req.query;
  try {
    const r = await pool.query('SELECT * FROM pesanan WHERE id = $1', [req.params.id]);
    const p = r.rows[0];
    if (!p) return res.status(404).json({ error: 'Pesanan tidak ditemukan' });

    const aktif = p.status === 'dipesan' &&
      (!p.batas_jual || new Date(p.batas_jual) > new Date());
    if (aktif) {
      return res.status(400).json({ error: 'Pesanan masih aktif, selesaikan atau batalkan dulu' });
    }

    if (peran === 'toko') {
      if (!(await cekPemilik(p.toko_id, user_id))) {
        return res.status(403).json({ error: 'Kamu bukan pemilik toko ini' });
      }
      await pool.query('UPDATE pesanan SET hapus_toko = TRUE WHERE id = $1', [p.id]);
    } else {
      if (String(p.user_id) !== String(user_id)) {
        return res.status(403).json({ error: 'Ini bukan pesananmu' });
      }
      await pool.query('UPDATE pesanan SET hapus_pembeli = TRUE WHERE id = $1', [p.id]);
    }
    res.json({ pesan: 'Pesanan dihapus' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.listen(port, () => {
  console.log(`Example app listening on port ${port}`);
});