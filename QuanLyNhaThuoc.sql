-- ============================================================
--  XÓA DATABASE CŨ NẾU TỒN TẠI
-- ============================================================
USE master  -- Bắt buộc: chuyển về master trước khi DROP
GO
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'QuanLyNhaThuoc')
BEGIN
    ALTER DATABASE QuanLyNhaThuoc SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE QuanLyNhaThuoc;
    PRINT N'Đã xóa database cũ: QuanLyNhaThuoc';
END
GO

-- ============================================================
--   HỆ THỐNG QUẢN LÝ BÁN THUỐC (Theo sơ đồ thực thể - ER)
--   Gồm: NHANVIEN, KHACHHANG, THUOC, PHIEUNHAP, HOADON
-- ============================================================
CREATE DATABASE QuanLyNhaThuoc
GO
USE QuanLyNhaThuoc
GO

-- ============================================================
--  TẠO CÁC BẢNG THEO ĐÚNG SƠ ĐỒ THỰC THỂ (ER)
-- ============================================================

-- 1. NHANVIEN: maNV (PK), tenNV, ngaysinh, sodienthoai, diachi, Gioitinh, chucvu, HSL, luong, CMND
CREATE TABLE NHANVIEN (
    maNV        NVARCHAR(10)    PRIMARY KEY,
    tenNV       NVARCHAR(100)   NOT NULL,
    ngaysinh    DATE,
    sodienthoai NVARCHAR(15),
    diachi      NVARCHAR(200),
    Gioitinh    NVARCHAR(10),
    chucvu      NVARCHAR(50),
    HSL         FLOAT           DEFAULT 1.0,    -- Hệ số lương
    luong       AS (HSL * 1800000),              -- Thuộc tính dẫn xuất (computed)
    CMND        NVARCHAR(20)
)
GO

-- 2. KHACHHANG: maKH (PK), tenKH, Diachi, SDT
CREATE TABLE KHACHHANG (
    maKH        NVARCHAR(10)    PRIMARY KEY,
    tenKH       NVARCHAR(100)   NOT NULL,
    Diachi      NVARCHAR(200),
    SDT         NVARCHAR(15)
)
GO

-- 3. THUOC: mathuoc (PK), tenthuoc, soluongtrongkho, NSX, HSD
CREATE TABLE THUOC (
    mathuoc         NVARCHAR(10)    PRIMARY KEY,
    tenthuoc        NVARCHAR(100)   NOT NULL,
    soluongtrongkho INT             DEFAULT 0,
    NSX             NVARCHAR(100),              -- Nhà sản xuất
    HSD             DATE                        -- Hạn sử dụng
)
GO

-- 4. PHIEUNHAP: maPhieu (PK), Ngaynhap, nhacungcap, soluongnhap, tongtien
CREATE TABLE PHIEUNHAP (
    maPhieu     NVARCHAR(10)    PRIMARY KEY,
    Ngaynhap    DATETIME        DEFAULT GETDATE(),
    nhacungcap  NVARCHAR(100),
    soluongnhap INT             DEFAULT 0,
    tongtien    MONEY
)
GO

-- 5. HOADON: mahoadon (PK), ngaylap, tenkhachhang, SDT, tongtien, loaithuoc
CREATE TABLE HOADON (
    mahoadon        NVARCHAR(10)    PRIMARY KEY,
    ngaylap         DATETIME        DEFAULT GETDATE(),
    tenkhachhang    NVARCHAR(100),
    SDT             NVARCHAR(15),
    tongtien        MONEY,
    loaithuoc       NVARCHAR(100)
)
GO

-- ============================================================
--  CÁC BẢNG QUAN HỆ (LIÊN KẾT)
-- ============================================================

-- 6. Quan hệ NHANVIEN - PHIEUNHAP (nhân viên lập phiếu nhập)
CREATE TABLE NHANVIEN_PHIEUNHAP (
    maNV        NVARCHAR(10)    NOT NULL,
    maPhieu     NVARCHAR(10)    NOT NULL,
    PRIMARY KEY (maNV, maPhieu),
    FOREIGN KEY (maNV)    REFERENCES NHANVIEN(maNV),
    FOREIGN KEY (maPhieu) REFERENCES PHIEUNHAP(maPhieu)
)
GO

-- 7. Quan hệ PHIEUNHAP - THUOC (chi tiết phiếu nhập)
CREATE TABLE PHIEUNHAP_THUOC (
    maPhieu     NVARCHAR(10)    NOT NULL,
    mathuoc     NVARCHAR(10)    NOT NULL,
    soluongnhap INT             DEFAULT 0,
    gianhap     MONEY,
    PRIMARY KEY (maPhieu, mathuoc),
    FOREIGN KEY (maPhieu) REFERENCES PHIEUNHAP(maPhieu),
    FOREIGN KEY (mathuoc) REFERENCES THUOC(mathuoc)
)
GO

-- 8. Quan hệ KHACHHANG - HOADON (khách hàng mua)
CREATE TABLE KHACHHANG_HOADON (
    maKH        NVARCHAR(10)    NOT NULL,
    mahoadon    NVARCHAR(10)    NOT NULL,
    PRIMARY KEY (maKH, mahoadon),
    FOREIGN KEY (maKH)     REFERENCES KHACHHANG(maKH),
    FOREIGN KEY (mahoadon) REFERENCES HOADON(mahoadon)
)
GO

-- 9. Quan hệ NHANVIEN - HOADON (nhân viên lập hóa đơn)
CREATE TABLE NHANVIEN_HOADON (
    maNV        NVARCHAR(10)    NOT NULL,
    mahoadon    NVARCHAR(10)    NOT NULL,
    PRIMARY KEY (maNV, mahoadon),
    FOREIGN KEY (maNV)     REFERENCES NHANVIEN(maNV),
    FOREIGN KEY (mahoadon) REFERENCES HOADON(mahoadon)
)
GO

-- 10. Quan hệ HOADON - THUOC (chi tiết hóa đơn)
CREATE TABLE HOADON_THUOC (
    mahoadon    NVARCHAR(10)    NOT NULL,
    mathuoc     NVARCHAR(10)    NOT NULL,
    soluongban  INT             DEFAULT 0,
    giaban      MONEY,
    PRIMARY KEY (mahoadon, mathuoc),
    FOREIGN KEY (mahoadon) REFERENCES HOADON(mahoadon),
    FOREIGN KEY (mathuoc)  REFERENCES THUOC(mathuoc)
)
GO

-- ============================================================
--  NHẬP DỮ LIỆU MẪU
-- ============================================================

-- Nhân viên
INSERT INTO NHANVIEN (maNV, tenNV, ngaysinh, sodienthoai, diachi, Gioitinh, chucvu, HSL, CMND) VALUES
('NV001', N'Nguyễn Thị Lan',   '1990-05-15', '0901111111', N'Hà Nội',    N'Nữ',  N'Dược sĩ',       2.34, '001090012345'),
('NV002', N'Trần Văn Hùng',    '1985-08-20', '0902222222', N'TP.HCM',    N'Nam', N'Quản lý',       3.00, '079085023456'),
('NV003', N'Lê Thị Mai',       '1995-03-10', '0903333333', N'Đà Nẵng',   N'Nữ',  N'Thu ngân',      1.86, '048095034567'),
('NV004', N'Phạm Minh Tuấn',   '1992-11-25', '0904444444', N'Hải Phòng', N'Nam', N'Dược sĩ',       2.34, '031092045678'),
('NV005', N'Hoàng Thị Hồng',   '1998-07-07', '0905555555', N'Cần Thơ',   N'Nữ',  N'Nhân viên kho', 1.50, '092098056789')
GO

-- Khách hàng
INSERT INTO KHACHHANG (maKH, tenKH, Diachi, SDT) VALUES
('KH001', N'Nguyễn Văn An',    N'Hà Nội',                          '0911111111'),
('KH002', N'Trần Thị Bích',    N'TP.HCM',                          '0922222222'),
('KH003', N'Lê Minh Cường',    N'12 Lê Lợi, Q.1, TP.HCM',         '0933333333'),
('KH004', N'Phạm Thị Dung',    N'78 Điện Biên Phủ, Bình Thạnh',    '0944444444'),
('KH005', N'Hoàng Văn Em',     N'90 Cách Mạng Tháng 8, Q.10',      '0955555555'),
('KH006', N'Vũ Thị Phương',    N'100 Nam Kỳ Khởi Nghĩa, Q.3',      '0966666666')
GO

-- Thuốc
INSERT INTO THUOC (mathuoc, tenthuoc, soluongtrongkho, NSX, HSD) VALUES
('TH001', N'Paracetamol 500mg',   200, N'Dược Hậu Giang',  '2027-06-30'),
('TH002', N'Amoxicillin 500mg',   150, N'Imexpharm',        '2026-12-31'),
('TH003', N'Ibuprofen 400mg',     120, N'Pymepharco',       '2027-03-31'),
('TH004', N'Vitamin C 1000mg',    300, N'Dược Hậu Giang',  '2027-09-30'),
('TH005', N'Omeprazole 20mg',      80, N'Imexpharm',        '2026-08-31'),
('TH006', N'Cetirizine 10mg',      90, N'Sanofi',           '2027-01-31'),
('TH007', N'Siro ho Benadryl',     60, N'Sanofi',           '2026-05-31'),
('TH008', N'Oresol (Gói bột)',    500, N'Dược Hậu Giang',  '2027-12-31')
GO

-- Phiếu nhập
INSERT INTO PHIEUNHAP (maPhieu, Ngaynhap, nhacungcap, soluongnhap, tongtien) VALUES
('PN001', '2026-01-10', N'Công ty PP Miền Nam',  260, 5500000),
('PN002', '2026-02-05', N'Công ty PP Miền Bắc',  210, 3300000),
('PN003', '2026-03-15', N'Công ty PP Trung Tâm', 170, 8800000)
GO

-- Quan hệ nhân viên - phiếu nhập
INSERT INTO NHANVIEN_PHIEUNHAP (maNV, maPhieu) VALUES
('NV005', 'PN001'),
('NV005', 'PN002'),
('NV005', 'PN003')
GO

-- Chi tiết phiếu nhập
INSERT INTO PHIEUNHAP_THUOC (maPhieu, mathuoc, soluongnhap, gianhap) VALUES
('PN001', 'TH001', 100, 1500),
('PN001', 'TH002', 100, 4000),
('PN002', 'TH003',  60, 3000),
('PN002', 'TH004', 150, 3000),
('PN003', 'TH005',  50, 6000),
('PN003', 'TH006',  80, 4500),
('PN003', 'TH007',  40, 38000)
GO

-- Hóa đơn
INSERT INTO HOADON (mahoadon, ngaylap, tenkhachhang, SDT, tongtien, loaithuoc) VALUES
('HD001', '2026-01-15', N'Nguyễn Văn An',   '0911111111',  50000, N'Thuốc thường'),
('HD002', '2026-02-10', N'Trần Thị Bích',   '0922222222',  75000, N'Thuốc kê đơn'),
('HD003', '2026-03-20', N'Lê Minh Cường',   '0933333333', 120000, N'Thuốc thường'),
('HD004', '2026-04-01', N'Phạm Thị Dung',   '0944444444',  36000, N'Thuốc thường'),
('HD005', '2026-04-10', N'Hoàng Văn Em',    '0955555555',  90000, N'Thuốc kê đơn'),
('HD006', '2026-04-12', N'Vũ Thị Phương',   '0966666666',  45000, N'Thuốc thường')
GO

-- Quan hệ nhân viên - hóa đơn
INSERT INTO NHANVIEN_HOADON (maNV, mahoadon) VALUES
('NV001', 'HD001'),
('NV001', 'HD002'),
('NV003', 'HD003'),
('NV004', 'HD004'),
('NV001', 'HD005'),
('NV003', 'HD006')
GO

-- Quan hệ khách hàng - hóa đơn
INSERT INTO KHACHHANG_HOADON (maKH, mahoadon) VALUES
('KH001', 'HD001'),
('KH002', 'HD002'),
('KH003', 'HD003'),
('KH004', 'HD004'),
('KH005', 'HD005'),
('KH006', 'HD006')
GO

-- Chi tiết hóa đơn
INSERT INTO HOADON_THUOC (mahoadon, mathuoc, soluongban, giaban) VALUES
('HD001', 'TH001', 10, 2000),
('HD001', 'TH003',  5, 4000),
('HD001', 'TH004',  5, 3500),
('HD002', 'TH002', 10, 5000),
('HD002', 'TH005',  5, 8000),
('HD003', 'TH001', 20, 2000),
('HD003', 'TH006', 10, 6000),
('HD004', 'TH008',  6, 5000),
('HD004', 'TH007',  1, 45000),
('HD005', 'TH003', 10, 4000),
('HD005', 'TH006',  6, 6000),
('HD006', 'TH004',  8, 3500),
('HD006', 'TH001',  5, 2000)
GO

-- ============================================================
--  KIỂM TRA DỮ LIỆU
-- ============================================================

PRINT N'=== DANH SÁCH NHÂN VIÊN ==='
SELECT maNV, tenNV, ngaysinh, sodienthoai, diachi, Gioitinh, chucvu, HSL, luong, CMND FROM NHANVIEN
GO

PRINT N'=== DANH SÁCH KHÁCH HÀNG ==='
SELECT * FROM KHACHHANG
GO

PRINT N'=== DANH SÁCH THUỐC (TỒN KHO) ==='
SELECT mathuoc, tenthuoc, soluongtrongkho, NSX, HSD FROM THUOC
GO

PRINT N'=== PHIẾU NHẬP + NHÂN VIÊN NHẬP ==='
SELECT
    p.maPhieu,
    n.tenNV         AS [Nhân viên nhập],
    p.Ngaynhap,
    p.nhacungcap    AS [Nhà cung cấp],
    p.soluongnhap   AS [Số lượng nhập],
    p.tongtien      AS [Tổng tiền]
FROM PHIEUNHAP p
JOIN NHANVIEN_PHIEUNHAP np ON p.maPhieu = np.maPhieu
JOIN NHANVIEN n ON np.maNV = n.maNV
GO

PRINT N'=== HÓA ĐƠN + KHÁCH HÀNG + NHÂN VIÊN ==='
SELECT
    h.mahoadon,
    n.tenNV         AS [Nhân viên bán],
    k.tenKH         AS [Khách hàng],
    h.ngaylap       AS [Ngày lập],
    h.loaithuoc     AS [Loại thuốc],
    h.tongtien      AS [Tổng tiền]
FROM HOADON h
JOIN NHANVIEN_HOADON nh  ON h.mahoadon = nh.mahoadon
JOIN NHANVIEN n          ON nh.maNV = n.maNV
JOIN KHACHHANG_HOADON kh ON h.mahoadon = kh.mahoadon
JOIN KHACHHANG k         ON kh.maKH = k.maKH
GO

PRINT N'=== CHI TIẾT HÓA ĐƠN HD001 ==='
SELECT
    ht.mahoadon,
    t.tenthuoc,
    ht.soluongban   AS [Số lượng],
    ht.giaban       AS [Giá bán],
    (ht.soluongban * ht.giaban) AS [Thành tiền]
FROM HOADON_THUOC ht
JOIN THUOC t ON ht.mathuoc = t.mathuoc
WHERE ht.mahoadon = 'HD001'
GO

PRINT N'=== HOÀN THÀNH TẠO DATABASE QuanLyNhaThuoc ==='
GO
