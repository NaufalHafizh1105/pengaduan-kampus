const express = require('express');
const cors = require('cors');
const path = require('path');

const authRoutes = require('./routes/auth');
const pengaduanRoutes = require('./routes/pengaduan');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Folder upload foto
app.use(
  '/uploads',
  express.static(path.join(__dirname, '..', 'uploads'))
);

// Route utama
app.get('/', (req, res) => {
  res.json({
    message: 'API Pengaduan Kampus berjalan melalui Docker',
    status: 'success',
    endpoints: {
      auth: [
        'POST /api/auth/register',
        'POST /api/auth/login',
        'GET /api/auth/me'
      ],
      pengaduan: [
        'GET /api/pengaduan',
        'GET /api/pengaduan/:id',
        'POST /api/pengaduan',
        'PUT /api/pengaduan/:id/status',
        'DELETE /api/pengaduan/:id'
      ]
    }
  });
});

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/pengaduan', pengaduanRoutes);

// 404
app.use((req, res) => {
  res.status(404).json({
    message: `Endpoint ${req.method} ${req.url} tidak ditemukan`
  });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Server error:', err.message);

  res.status(err.status || 500).json({
    message: err.message || 'Terjadi kesalahan pada server'
  });
});

// Jalankan server
const PORT = process.env.PORT || 3000;

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Backend berjalan pada port ${PORT}`);
});
