USE sports_booking_db;

-- Insert sample fields
INSERT INTO fields (name, address, sport_type, price_per_hour, description, facilities, images, rating, total_reviews, latitude, longitude) VALUES
(
    'GOR Badminton Garuda',
    'Jl. Garuda No. 123, Jakarta Selatan',
    'Badminton',
    30000.00,
    'GOR Badminton Garuda adalah fasilitas olahraga modern dengan lapangan badminton berkualitas tinggi. Dilengkapi dengan pencahayaan LED yang optimal dan lantai kayu berkualitas premium.',
    '["AC", "Parking", "Shower", "Locker", "Canteen", "WiFi"]',
    '["/images/gor-garuda-1.jpg", "/images/gor-garuda-2.jpg", "/images/gor-garuda-3.jpg"]',
    4.8,
    127,
    -6.2088,
    106.8456
),
(
    'Gor Badminton Sentosa',
    'Jl. Sentosa Raya No. 45, Jakarta Pusat',
    'Badminton',
    25000.00,
    'Lapangan badminton dengan fasilitas lengkap dan harga terjangkau. Cocok untuk bermain bersama keluarga dan teman.',
    '["Parking", "Shower", "Canteen"]',
    '["/images/gor-sentosa-1.jpg", "/images/gor-sentosa-2.jpg"]',
    4.5,
    89,
    -6.1751,
    106.8650
),
(
    'Arena Futsal Champion',
    'Jl. Sudirman No. 78, Jakarta Selatan',
    'Futsal',
    50000.00,
    'Arena futsal indoor dengan rumput sintetis berkualitas tinggi. Dilengkapi dengan sistem pencahayaan profesional.',
    '["AC", "Parking", "Shower", "Locker", "Sound System"]',
    '["/images/futsal-champion-1.jpg", "/images/futsal-champion-2.jpg"]',
    4.7,
    203,
    -6.2297,
    106.8230
);
