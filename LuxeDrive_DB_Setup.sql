
-- 1. Tạo cơ sở dữ liệu nếu chưa có
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'LuxeDrive')
BEGIN
    CREATE DATABASE LuxeDrive;
END
GO

USE LuxeDrive;
GO

-- 2. Tạo bảng Account (Tài khoản)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Account')
BEGIN
    CREATE TABLE Account (
        id INT IDENTITY(1,1) PRIMARY KEY,
        username VARCHAR(50) NOT NULL UNIQUE,
        password VARCHAR(255) NOT NULL,
        role INT NOT NULL DEFAULT 3, -- 1: Admin, 2: Staff, 3: Customer
        fullname NVARCHAR(100) NOT NULL,
        phone VARCHAR(20) NOT NULL,
        email VARCHAR(100) NOT NULL UNIQUE,
        driver_license VARCHAR(50) NULL
    );
END
GO

-- Đảm bảo cột driver_license tồn tại nếu bảng Account đã được tạo từ trước
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Account') AND name = 'driver_license')
BEGIN
    ALTER TABLE Account ADD driver_license VARCHAR(50) NULL;
END
GO

-- 3. Tạo bảng Brand (Hãng xe)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Brand')
BEGIN
    CREATE TABLE Brand (
        id INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(100) NOT NULL UNIQUE,
        logoUrl NVARCHAR(255) NULL
    );
END
GO

-- 4. Tạo bảng Car (Danh sách xe / Mặt hàng cho thuê + Thông số kỹ thuật + Lịch bảo dưỡng)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Car')
BEGIN
    CREATE TABLE Car (
        id INT IDENTITY(1,1) PRIMARY KEY,
        brandId INT NOT NULL,
        name NVARCHAR(150) NOT NULL,
        pricePerDay FLOAT NOT NULL,
        category NVARCHAR(50) NOT NULL, -- Sedan, SUV, Supercar, Coupe, Convertible
        status INT NOT NULL DEFAULT 1,  -- 1: Available, 2: Renting, 3: Maintenance
        imageUrl NVARCHAR(500) NOT NULL,
        description NVARCHAR(MAX) NULL,
        seats INT NOT NULL DEFAULT 4,
        transmission NVARCHAR(60) NOT NULL DEFAULT N'Tự động 8 cấp',
        fuelType NVARCHAR(50) NOT NULL DEFAULT N'Xăng RON 95-V',
        engine NVARCHAR(100) NOT NULL DEFAULT N'V8 4.0L Twin-Turbo',
        maintenanceSchedule NVARCHAR(255) NULL DEFAULT N'Bảo dưỡng định kỳ tiêu chuẩn hãng',
        CONSTRAINT FK_Car_Brand FOREIGN KEY (brandId) REFERENCES Brand(id)
    );
END
GO

-- Bổ sung các cột Thông số kỹ thuật & Lịch bảo dưỡng cho bảng Car nếu bảng đã tạo từ trước
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Car') AND name = 'seats')
    ALTER TABLE Car ADD seats INT NOT NULL DEFAULT 4;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Car') AND name = 'transmission')
    ALTER TABLE Car ADD transmission NVARCHAR(60) NOT NULL DEFAULT N'Tự động 8 cấp';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Car') AND name = 'fuelType')
    ALTER TABLE Car ADD fuelType NVARCHAR(50) NOT NULL DEFAULT N'Xăng RON 95-V';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Car') AND name = 'engine')
    ALTER TABLE Car ADD engine NVARCHAR(100) NOT NULL DEFAULT N'V8 4.0L Twin-Turbo';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Car') AND name = 'maintenanceSchedule')
    ALTER TABLE Car ADD maintenanceSchedule NVARCHAR(255) NULL DEFAULT N'Bảo dưỡng định kỳ tiêu chuẩn hãng';
GO

-- 5. Tạo bảng ServiceAddon (Quản lý Dịch vụ đi kèm: Tài xế, Bảo hiểm, Giao xe, Xe cưới)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'ServiceAddon')
BEGIN
    CREATE TABLE ServiceAddon (
        id INT IDENTITY(1,1) PRIMARY KEY,
        code VARCHAR(50) NOT NULL UNIQUE,
        name NVARCHAR(120) NOT NULL,
        price FLOAT NOT NULL,
        unit NVARCHAR(50) NOT NULL DEFAULT N'Theo ngày',
        description NVARCHAR(255) NULL,
        status INT NOT NULL DEFAULT 1 -- 1: Đang hoạt động, 0: Tạm ngưng
    );
END
GO

-- 6. Tạo bảng Booking (Đơn đặt thuê xe)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Booking')
BEGIN
    CREATE TABLE Booking (
        id INT IDENTITY(1,1) PRIMARY KEY,
        accountId INT NOT NULL,
        carId INT NOT NULL,
        startDate DATE NOT NULL,
        endDate DATE NOT NULL,
        totalAmount FLOAT NOT NULL,
        status INT NOT NULL DEFAULT 1, -- 1: Chờ duyệt, 2: Đã cọc, 3: Đang thuê, 4: Hoàn thành, 5: Đã hủy
        createdAt DATETIME DEFAULT GETDATE(),
        pickupLocation NVARCHAR(255) NULL DEFAULT N'Showroom Hà Nội – 36 Tràng Tiền, Hoàn Kiếm',
        returnLocation NVARCHAR(255) NULL DEFAULT N'Showroom Hà Nội – 36 Tràng Tiền, Hoàn Kiếm',
        extras NVARCHAR(255) NULL,
        paymentMethod VARCHAR(30) NULL DEFAULT 'CASH', -- CASH: Tiền mặt, ONLINE: Chuyển khoản QR / Sandbox
        paymentStatus VARCHAR(30) NULL DEFAULT 'UNPAID', -- UNPAID, DEPOSIT_PAID, PAID
        transactionCode VARCHAR(50) NULL,
        idCard VARCHAR(30) NULL,
        note NVARCHAR(500) NULL,
        CONSTRAINT FK_Booking_Account FOREIGN KEY (accountId) REFERENCES Account(id),
        CONSTRAINT FK_Booking_Car FOREIGN KEY (carId) REFERENCES Car(id)
    );
END
GO

-- Bổ sung các cột mở rộng cho bảng Booking nếu bảng đã được tạo từ trước
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'pickupLocation')
    ALTER TABLE Booking ADD pickupLocation NVARCHAR(255) NULL DEFAULT N'Showroom Hà Nội – 36 Tràng Tiền, Hoàn Kiếm';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'returnLocation')
    ALTER TABLE Booking ADD returnLocation NVARCHAR(255) NULL DEFAULT N'Showroom Hà Nội – 36 Tràng Tiền, Hoàn Kiếm';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'extras')
    ALTER TABLE Booking ADD extras NVARCHAR(255) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'paymentMethod')
    ALTER TABLE Booking ADD paymentMethod VARCHAR(30) NULL DEFAULT 'CASH';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'paymentStatus')
    ALTER TABLE Booking ADD paymentStatus VARCHAR(30) NULL DEFAULT 'UNPAID';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'transactionCode')
    ALTER TABLE Booking ADD transactionCode VARCHAR(50) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'idCard')
    ALTER TABLE Booking ADD idCard VARCHAR(30) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'note')
    ALTER TABLE Booking ADD note NVARCHAR(500) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractStatus')
    ALTER TABLE Booking ADD contractStatus VARCHAR(30) NULL DEFAULT 'UNSIGNED';
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractCode')
    ALTER TABLE Booking ADD contractCode VARCHAR(60) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractSignedBy')
    ALTER TABLE Booking ADD contractSignedBy NVARCHAR(150) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractSignedAt')
    ALTER TABLE Booking ADD contractSignedAt DATETIME NULL;
GO

-- 7. Tạo bảng Review (Đánh giá & Bình luận xe sau chuyến đi + Phản hồi Admin & Duyệt hiển thị)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Review')
BEGIN
    CREATE TABLE Review (
        id INT IDENTITY(1,1) PRIMARY KEY,
        accountId INT NOT NULL,
        carId INT NOT NULL,
        rating INT NOT NULL DEFAULT 5, -- 1 đến 5 sao
        comment NVARCHAR(1000) NOT NULL,
        createdAt DATETIME DEFAULT GETDATE(),
        adminReply NVARCHAR(1000) NULL,
        status INT NOT NULL DEFAULT 1, -- 1: Đã duyệt hiển thị, 0: Ẩn / Chờ duyệt
        CONSTRAINT FK_Review_Account FOREIGN KEY (accountId) REFERENCES Account(id),
        CONSTRAINT FK_Review_Car FOREIGN KEY (carId) REFERENCES Car(id)
    );
END
GO

IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Review') AND name = 'adminReply')
    ALTER TABLE Review ADD adminReply NVARCHAR(1000) NULL;
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Review') AND name = 'status')
    ALTER TABLE Review ADD status INT NOT NULL DEFAULT 1;
GO

-- ====================================================================
-- DỮ LIỆU MẪU (SEED DATA)
-- ====================================================================

-- 1. Thêm tài khoản mẫu
IF NOT EXISTS (SELECT * FROM Account WHERE username = 'admin')
BEGIN
    INSERT INTO Account (username, password, role, fullname, phone, email) 
    VALUES ('admin', '123456', 1, N'Quản Trị Viên LuxeDrive', '0912345678', 'admin@luxedrive.vn');
END

IF NOT EXISTS (SELECT * FROM Account WHERE username = 'staff')
BEGIN
    INSERT INTO Account (username, password, role, fullname, phone, email) 
    VALUES ('staff', '123456', 2, N'Điều Hành Đội Xe', '0988776655', 'staff@luxedrive.vn');
END

IF NOT EXISTS (SELECT * FROM Account WHERE username = 'khachhang')
BEGIN
    INSERT INTO Account (username, password, role, fullname, phone, email) 
    VALUES ('khachhang', '123456', 3, N'Nguyễn Hoàng Nam', '0909123456', 'nam.nguyen@gmail.com');
END
GO

-- 2. Thêm hãng xe mẫu
IF NOT EXISTS (SELECT * FROM Brand WHERE name = N'Rolls-Royce')
BEGIN
    INSERT INTO Brand (name, logoUrl) VALUES 
    (N'Rolls-Royce', 'assets/images/brands/rolls-royce.svg'),
    (N'Mercedes-Maybach', 'assets/images/brands/maybach.svg'),
    (N'Porsche', 'assets/images/brands/porsche.svg'),
    (N'Lamborghini', 'assets/images/brands/lamborghini.svg'),
    (N'Bentley', 'assets/images/brands/bentley.svg'),
    (N'Land Rover', 'assets/images/brands/landrover.svg');
END
IF NOT EXISTS (SELECT * FROM Brand WHERE name = N'Ferrari')
    INSERT INTO Brand (name, logoUrl) VALUES (N'Ferrari', 'assets/images/brands/ferrari.svg');
IF NOT EXISTS (SELECT * FROM Brand WHERE name = N'Aston Martin')
    INSERT INTO Brand (name, logoUrl) VALUES (N'Aston Martin', 'assets/images/brands/astonmartin.svg');
GO

-- 3. Thêm danh sách xe mẫu (18 mẫu xe siêu sang)
IF NOT EXISTS (SELECT * FROM Car WHERE name LIKE '%Phantom%')
BEGIN
    INSERT INTO Car (brandId, name, pricePerDay, category, status, imageUrl, description, seats, transmission, fuelType, engine, maintenanceSchedule) VALUES
    (1, N'Rolls-Royce Phantom VIII', 25000000, N'Sedan', 1, 'assets/images/cars/phantom.jpg', N'Động cơ V12 Twin-Turbo 6.75L, nội thất bespoke bọc da cao cấp, trần sao Starlight lộng lẫy và giảm xóc khí nén ma thuật.', 4, N'Tự động 8 cấp ZF', N'Xăng RON 95-V', N'V12 6.75L Twin-Turbo (563 HP)', N'Định kỳ: 20/11/2026 - Bảo dưỡng chính hãng Rolls-Royce'),
    (2, N'Mercedes-Maybach S 680 4MATIC', 20000000, N'Sedan', 1, 'assets/images/cars/maybach.jpg', N'Đỉnh cao sedan nước Đức với động cơ V12 6.0L 621 mã lực, hai ghế thương gia độc lập có massage đá nóng, tủ lạnh và ly champagne mạ bạc.', 4, N'Tự động 9G-TRONIC', N'Xăng RON 95-V', N'V12 6.0L Bi-Turbo (621 HP)', N'Định kỳ: 05/12/2026 - Kiểm tra hệ thống treo khí nén'),
    (4, N'Lamborghini Urus Performante', 22000000, N'SUV', 2, 'assets/images/cars/urus.jpg', N'Siêu SUV thể thao mạnh mẽ nhất với khối động cơ V8 4.0L Biturbo 666 mã lực, tăng tốc 0-100 km/h chỉ trong 3.3 giây.', 5, N'Tự động 8 cấp Thể thao', N'Xăng RON 95-V', N'V8 4.0L Bi-Turbo (666 HP)', N'Định kỳ: 15/11/2026 - Thay dầu động cơ & kiểm tra phanh gốm'),
    (3, N'Porsche 911 GT3 RS', 18000000, N'Supercar', 1, 'assets/images/cars/porsche.jpg', N'Biểu tượng đường đua thuần chất của Porsche, khí động học chủ động với cánh gió đuôi cỡ lớn và động cơ hút khí tự nhiên 518 mã lực.', 2, N'Tự động 7 cấp PDK', N'Xăng RON 98 / 95-V', N'Flat-6 4.0L Boxer (518 HP)', N'Định kỳ: 10/11/2026 - Cân chỉnh khí động học & lốp Michelin Cup 2'),
    (5, N'Bentley Flying Spur W12', 17000000, N'Sedan', 1, 'assets/images/cars/bentley.jpg', N'Sự kết hợp hoàn hảo giữa độ êm ái quý tộc Anh Quốc và sức mạnh vượt trội từ cỗ máy W12 danh tiếng.', 4, N'Tự động 8 cấp Ly hợp kép', N'Xăng RON 95-V', N'W12 6.0L TSI (626 HP)', N'Định kỳ: 25/11/2026 - Chăm sóc da nội thất Mulliner'),
    (6, N'Range Rover SV LWB', 15000000, N'SUV', 3, 'assets/images/cars/rangerover.jpg', N'Dòng SUV quý tộc sang trọng bậc nhất thế giới, trục cơ sở kéo dài với khoang thương gia tiện nghi và khả năng vượt địa hình huyền thoại.', 4, N'Tự động 8 cấp AWD', N'Xăng Hybrid MHEV', N'V8 4.4L Twin-Turbo (523 HP)', N'Đang bảo dưỡng: Spa ngoại thất & thay dầu hộp số (Hoàn tất 28/10/2026)');
END
GO

-- Bổ sung thêm 12 mẫu xe siêu sang mới vào bộ sưu tập
DECLARE @rrId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Rolls-Royce');
DECLARE @mbId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Mercedes-Maybach');
DECLARE @poId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Porsche');
DECLARE @laId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Lamborghini');
DECLARE @beId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Bentley');
DECLARE @feId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Ferrari');
DECLARE @amId INT = (SELECT TOP 1 id FROM Brand WHERE name = N'Aston Martin');

IF NOT EXISTS (SELECT * FROM Car WHERE name = N'Rolls-Royce Cullinan Black Badge')
BEGIN
    INSERT INTO Car (brandId, name, pricePerDay, category, status, imageUrl, description, seats, transmission, fuelType, engine, maintenanceSchedule) VALUES
    (@rrId, N'Rolls-Royce Cullinan Black Badge', 28000000, N'SUV', 1, 'assets/images/cars/cullinan.jpg', N'Viên kim cương đen trong thế giới siêu SUV với công suất 600 mã lực, khoang Viewing Suite độc bản và nội thất sợi carbon dệt thủ công.', 5, N'Tự động 8 cấp ZF', N'Xăng RON 95-V', N'V12 6.75L Twin-Turbo (600 HP)', N'Định kỳ: 18/11/2026 - Bảo dưỡng hệ thống treo Magic Carpet'),
    (@rrId, N'Rolls-Royce Spectre Coupe', 26000000, N'Coupe', 1, 'assets/images/cars/spectre.jpg', N'Siêu phẩm Coupe thuần điện đầu tiên của Rolls-Royce với cửa mở ngược Starlight Doors, vận hành êm ái tuyệt đối trong sự tĩnh lặng hoàn hảo.', 4, N'Tự động 1 cấp EV AWD', N'Điện 100% (EV)', N'Dual-Motor AWD (577 HP)', N'Định kỳ: 12/12/2026 - Kiểm tra pin cao áp & phần mềm Spirit'),
    (@mbId, N'Mercedes-Maybach GLS 600 4MATIC', 21000000, N'SUV', 1, 'assets/images/cars/gls600.jpg', N'Chuyên cơ mặt đất gầm cao với hệ thống nhún E-ACTIVE BODY CONTROL, bậc bước chân điện tự động và ghế thương gia ngả 43.5 độ.', 4, N'Tự động 9G-TRONIC', N'Xăng Hybrid EQ Boost', N'V8 4.0L Bi-Turbo (550 HP)', N'Định kỳ: 22/11/2026 - Bảo dưỡng hệ thống E-Active Body Control'),
    (@mbId, N'Mercedes-AMG G 63 Grand Edition', 16000000, N'SUV', 1, 'assets/images/cars/g63.jpg', N'Phiên bản giới hạn toàn cầu với các chi tiết mạ vàng Kalahari Gold, ống xả kép bên hông đầy uy lực và nội thất da Nappa Manufaktur.', 5, N'Tự động 9 cấp AMG Speedshift', N'Xăng RON 95-V', N'V8 4.0L Bi-Turbo (577 HP)', N'Định kỳ: 30/11/2026 - Kiểm tra khóa vi sai & phanh hiệu năng cao'),
    (@poId, N'Porsche Taycan Turbo GT', 15500000, N'Sedan', 1, 'assets/images/cars/taycan.jpg', N'Chiếc sedan điện thể thao nhanh nhất lịch sử Porsche với công nghệ Attack Mode và khả năng bứt tốc 0-100 km/h trong 2.2 giây.', 4, N'Tự động 2 cấp Thể thao', N'Điện 800V (EV)', N'Dual-Motor Overboost (1019 HP)', N'Định kỳ: 08/12/2026 - Kiểm tra hệ thống làm mát pin 800V'),
    (@poId, N'Porsche 911 Targa 4 GTS', 16500000, N'Convertible', 1, 'assets/images/cars/targa.jpg', N'Sự giao thoa hoàn mỹ giữa nét cổ điển vòm mui Targa bạc đặc trưng và cảm giác lái mui trần phóng khoáng trên những cung đường biển.', 2, N'Tự động 8 cấp PDK', N'Xăng RON 98 / 95-V', N'Flat-6 3.0L Twin-Turbo (473 HP)', N'Định kỳ: 14/11/2026 - Bảo dưỡng cơ cấu mui xếp điện Targa'),
    (@laId, N'Lamborghini Revuelto V12 Hybrid', 35000000, N'Supercar', 1, 'assets/images/cars/revuelto.jpg', N'Kỷ nguyên siêu xe HPEV mới thay thế Aventador, kết hợp khối động cơ V12 hút khí tự nhiên cùng 3 mô-tơ điện tạo ra 1.001 mã lực.', 2, N'Tự động 8 cấp Ly hợp kép', N'Xăng Plug-in Hybrid', N'V12 6.5L PHEV (1001 HP)', N'Định kỳ: 01/12/2026 - Chẩn đoán hệ thống Hybrid V12 chính hãng'),
    (@laId, N'Lamborghini Huracán Tecnica', 24000000, N'Supercar', 1, 'assets/images/cars/huracan.jpg', N'Tuyệt tác V10 5.2L hút khí tự nhiên với âm thanh ống xả gầm rú đầy mê hoặc và hệ thống đánh lái bánh sau LDVI chuẩn xác.', 2, N'Tự động 7 cấp LDF', N'Xăng RON 98 / 95-V', N'V10 5.2L N/A (631 HP)', N'Định kỳ: 19/11/2026 - Kiểm tra lốp Bridgestone Potenza Sport'),
    (@beId, N'Bentley Continental GT Speed Convertible', 19500000, N'Convertible', 1, 'assets/images/cars/continental.jpg', N'Mẫu Grand Tourer mui trần sang trọng bậc nhất Anh Quốc, mui vải 4 lớp đóng mở chỉ trong 19 giây cùng dàn âm thanh Naim 2.200W.', 4, N'Tự động 8 cấp Ly hợp kép', N'Xăng RON 95-V', N'W12 6.0L Twin-Turbo (650 HP)', N'Định kỳ: 28/11/2026 - Phủ nano chống thấm mui vải & dưỡng da'),
    (@feId, N'Ferrari SF90 Spider', 32000000, N'Convertible', 1, 'assets/images/cars/sf90.jpg', N'Siêu xe mui trần cứng RHT đầu bảng từ Maranello với tổng công suất 986 mã lực, mang trọn DNA đường đua Công thức 1 xuống phố.', 2, N'Tự động 8 cấp F1 DCT', N'Xăng Plug-in Hybrid', N'V8 4.0L PHEV (986 HP)', N'Định kỳ: 03/12/2026 - Kiểm tra phanh gốm Brembo CCM'),
    (@feId, N'Ferrari Purosangue V12', 30000000, N'SUV', 1, 'assets/images/cars/purosangue.jpg', N'Mẫu xe 4 cửa gầm cao đầu tiên trong lịch sử 75 năm của Ferrari với cửa mở ngược Welcome Doors và trái tim V12 715 mã lực.', 4, N'Tự động 8 cấp F1 DCT', N'Xăng RON 98 / 95-V', N'V12 6.5L N/A (715 HP)', N'Định kỳ: 16/11/2026 - Kiểm tra hệ thống treo Ferrari Active Suspension'),
    (@amId, N'Aston Martin DB12 Super Tourer', 21000000, N'Coupe', 1, 'assets/images/cars/db12.jpg', N'Biểu tượng lịch lãm phong cách điệp viên 007 với thiết kế cơ bắp quý tộc Anh Quốc, nội thất da Bridge of Weir khâu tay tỉ mỉ.', 4, N'Tự động 8 cấp ZF', N'Xăng RON 95-V', N'V8 4.0L Twin-Turbo (671 HP)', N'Định kỳ: 24/11/2026 - Bảo dưỡng định kỳ tiêu chuẩn Gaydon');
END
GO

-- Cập nhật thông số kỹ thuật chuẩn cho các xe đã có sẵn trong DB
UPDATE Car SET seats = 4, transmission = N'Tự động 8 cấp ZF', fuelType = N'Xăng RON 95-V', engine = N'V12 6.75L Twin-Turbo (563 HP)', maintenanceSchedule = N'Định kỳ: 20/11/2026 - Bảo dưỡng chính hãng Rolls-Royce' WHERE id = 1;
UPDATE Car SET seats = 4, transmission = N'Tự động 9G-TRONIC', fuelType = N'Xăng RON 95-V', engine = N'V12 6.0L Bi-Turbo (621 HP)', maintenanceSchedule = N'Định kỳ: 05/12/2026 - Kiểm tra hệ thống treo khí nén' WHERE id = 2;
UPDATE Car SET seats = 5, transmission = N'Tự động 8 cấp Thể thao', fuelType = N'Xăng RON 95-V', engine = N'V8 4.0L Bi-Turbo (666 HP)', maintenanceSchedule = N'Định kỳ: 15/11/2026 - Kiểm tra phanh gốm Carbon' WHERE id = 3;
UPDATE Car SET seats = 2, transmission = N'Tự động 7 cấp PDK', fuelType = N'Xăng RON 95-V', engine = N'Flat-6 4.0L Boxer (518 HP)', maintenanceSchedule = N'Định kỳ: 10/11/2026 - Cân chỉnh khí động học DRS' WHERE id = 4;
UPDATE Car SET seats = 4, transmission = N'Tự động 8 cấp Ly hợp kép', fuelType = N'Xăng RON 95-V', engine = N'W12 6.0L TSI (626 HP)', maintenanceSchedule = N'Định kỳ: 25/11/2026 - Chăm sóc da nội thất Mulliner' WHERE id = 5;
UPDATE Car SET seats = 4, transmission = N'Tự động 8 cấp AWD', fuelType = N'Xăng Hybrid MHEV', engine = N'V8 4.4L Twin-Turbo (523 HP)', maintenanceSchedule = N'Đang bảo dưỡng: Spa ngoại thất & thay dầu hộp số' WHERE id = 6;
UPDATE Car SET imageUrl = 'assets/images/cars/porsche.jpg' WHERE imageUrl = 'assets/images/cars/gt3rs.jpg';
GO

-- 4. Thêm hoặc cập nhật dữ liệu Dịch vụ đi kèm (ServiceAddon)
IF NOT EXISTS (SELECT * FROM ServiceAddon)
BEGIN
    INSERT INTO ServiceAddon (code, name, price, unit, description, status) VALUES
    ('DRIVER', N'Thuê có tài xế riêng (Chauffeur VIP)', 2000000, N'Theo ngày', N'Tài xế mặc vest lịch sự, giao tiếp tiếng Anh, phục vụ 12 giờ/ngày', 1),
    ('INSURANCE', N'Gói bảo hiểm thân vỏ toàn diện VIP', 1500000, N'Theo ngày', N'Miễn trừ 100% trách nhiệm đền bù va quệt thân vỏ và thủy kích', 1),
    ('DELIVERY', N'Giao & Nhận xe tận nơi / Sân bay', 1000000, N'Theo lượt', N'Giao nhận xe đúng giờ tại Sân bay Nội Bài, Tân Sơn Nhất hoặc Khách sạn', 1),
    ('WEDDING', N'Trang trí xe cưới & Sự kiện thượng lưu', 3000000, N'Theo lượt', N'Hoa tươi nhập khẩu thiết kế riêng theo tông màu sự kiện kèm ruy-băng lụa', 1);
END
ELSE
BEGIN
    UPDATE ServiceAddon SET name = N'Thuê có tài xế riêng (Chauffeur VIP)', unit = N'Theo ngày', description = N'Tài xế mặc vest lịch sự, giao tiếp tiếng Anh, phục vụ 12 giờ/ngày' WHERE code = 'DRIVER';
    UPDATE ServiceAddon SET name = N'Gói bảo hiểm thân vỏ toàn diện VIP', unit = N'Theo ngày', description = N'Miễn trừ 100% trách nhiệm đền bù va quệt thân vỏ và thủy kích' WHERE code = 'INSURANCE';
    UPDATE ServiceAddon SET name = N'Giao & Nhận xe tận nơi / Sân bay', unit = N'Theo lượt', description = N'Giao nhận xe đúng giờ tại Sân bay Nội Bài, Tân Sơn Nhất hoặc Khách sạn' WHERE code = 'DELIVERY';
    UPDATE ServiceAddon SET name = N'Trang trí xe cưới & Sự kiện thượng lưu', unit = N'Theo lượt', description = N'Hoa tươi nhập khẩu thiết kế riêng theo tông màu sự kiện kèm ruy-băng lụa' WHERE code = 'WEDDING';
END
GO

-- 5. Thêm hoặc cập nhật dữ liệu đánh giá mẫu (Review)
IF NOT EXISTS (SELECT * FROM Review)
BEGIN
    INSERT INTO Review (accountId, carId, rating, comment, adminReply, status) VALUES
    (3, 1, 5, N'Xe Rolls-Royce Phantom VIII đẹp xuất sắc, tài xế đến sớm 15 phút và rất lịch sự. Cả gia đình đều ấn tượng với bầu trời sao Starlight. Chắc chắn sẽ thuê lại!', N'Cảm ơn quý khách đã tin tưởng lựa chọn dịch vụ Chauffeur VIP của LUXE DRIVE. Hân hạnh được đón tiếp quý khách trong các hành trình tiếp theo!', 1),
    (3, 2, 5, N'Khoang thương gia của Maybach S680 cực kỳ êm ái, ghế massage đá nóng tuyệt vời cho chuyến công tác đón đối tác VIP.', N'LUXE DRIVE rất vui khi chiếc Maybach S680 mang lại sự hài lòng cho chuyến công tác của quý khách!', 1),
    (3, 4, 5, N'Cảm giác cầm lái Porsche 911 GT3 RS thật sự phấn khích, xe bảo dưỡng như mới, thủ tục nhận xe tại showroom rất nhanh gọn.', NULL, 1);
END
ELSE
BEGIN
    UPDATE Review SET comment = N'Xe Rolls-Royce Phantom VIII đẹp xuất sắc, tài xế đến sớm 15 phút và rất lịch sự. Cả gia đình đều ấn tượng với bầu trời sao Starlight. Chắc chắn sẽ thuê lại!', adminReply = N'Cảm ơn quý khách đã tin tưởng lựa chọn dịch vụ Chauffeur VIP của LUXE DRIVE. Hân hạnh được đón tiếp quý khách trong các hành trình tiếp theo!' WHERE id = 1;
    UPDATE Review SET comment = N'Khoang thương gia của Maybach S680 cực kỳ êm ái, ghế massage đá nóng tuyệt vời cho chuyến công tác đón đối tác VIP.', adminReply = N'LUXE DRIVE rất vui khi chiếc Maybach S680 mang lại sự hài lòng cho chuyến công tác của quý khách!' WHERE id = 2;
    UPDATE Review SET comment = N'Cảm giác cầm lái Porsche 911 GT3 RS thật sự phấn khích, xe bảo dưỡng như mới, thủ tục nhận xe tại showroom rất nhanh gọn.' WHERE id = 3;
END
GO

PRINT N'Cơ sở dữ liệu LuxeDrive đã được thiết lập thành công!';
