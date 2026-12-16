<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="lx" uri="/WEB-INF/tlds/luxedrive.tld" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Car" %>
<%@ page import="model.Account" %>
<%
    Car carObj = (Car) request.getAttribute("car");
    NumberFormat currencyFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
    String prefillStart = (String) request.getAttribute("prefillStartDate");
    String prefillEnd = (String) request.getAttribute("prefillEndDate");
    String prefillBranch = (String) request.getAttribute("prefillBranchId");
    String prefillDriver = (String) request.getAttribute("prefillDriver");
    String prefillChauffeur = (String) request.getAttribute("prefillChauffeurId");
    String prefillCarColor = (String) request.getAttribute("prefillCarColor");
    if (prefillStart == null) prefillStart = "";
    if (prefillEnd == null) prefillEnd = "";
    if (prefillBranch == null) prefillBranch = "1";
    if (prefillChauffeur == null || prefillChauffeur.trim().isEmpty()) prefillChauffeur = "DRV1";
    if (prefillCarColor == null || prefillCarColor.trim().isEmpty()) prefillCarColor = "Màu Nguyên Bản (Tiêu chuẩn hãng)";
    boolean checkDriver = (prefillDriver == null || "1".equals(prefillDriver));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đặt Thuê Xe Hạng Sang – LUXE DRIVE</title>
    <meta name="description" content="Hoàn tất đặt xe hạng sang tại LUXE DRIVE: chọn lịch thuê, địa điểm nhận trả xe, dịch vụ đi kèm và thanh toán Tiền mặt hoặc Online qua mã QR.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .payment-method-card {
            border: 1px solid rgba(201,169,110,0.22);
            border-radius: 14px;
            padding: 18px 20px;
            background: rgba(18,18,22,0.85);
            cursor: pointer;
            transition: all .25s ease;
            display: flex;
            align-items: flex-start;
            gap: 16px;
        }
        .payment-method-card:hover {
            border-color: rgba(201,169,110,0.55);
            background: rgba(201,169,110,0.06);
        }
        .payment-method-card.is-selected {
            border-color: var(--lx-gold);
            background: linear-gradient(135deg, rgba(201,169,110,0.14) 0%, rgba(18,18,22,0.95) 100%);
            box-shadow: 0 8px 24px rgba(201,169,110,0.15);
        }
        .payment-preview-box {
            border-radius: 12px;
            padding: 18px 22px;
            margin-top: 16px;
            border: 1px dashed rgba(201,169,110,0.4);
            background: rgba(12,12,15,0.75);
        }
        .formula-badge {
            background: rgba(201,169,110,0.1);
            border: 1px solid rgba(201,169,110,0.25);
            color: var(--lx-gold);
            border-radius: 8px;
            padding: 8px 12px;
            font-size: 12px;
        }
        .chauffeur-card {
            border: 1px solid rgba(201,169,110,0.22);
            border-radius: 12px;
            padding: 14px 16px;
            background: rgba(18,18,22,0.9);
            cursor: pointer;
            transition: all .25s ease;
            display: flex;
            align-items: flex-start;
            gap: 12px;
            height: 100%;
        }
        .chauffeur-card:hover {
            border-color: rgba(201,169,110,0.55);
            background: rgba(201,169,110,0.06);
        }
        .chauffeur-card.is-selected {
            border-color: var(--lx-gold);
            background: linear-gradient(135deg, rgba(201,169,110,0.16) 0%, rgba(18,18,22,0.95) 100%);
            box-shadow: 0 6px 20px rgba(201,169,110,0.15);
        }
        .chauffeur-avatar {
            width: 46px;
            height: 46px;
            border-radius: 50%;
            background: var(--lx-gold-gradient);
            color: #0b0b0c;
            font-weight: 700;
            font-size: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
    </style>
</head>
<body>

<!-- Header cho luồng đặt xe -->
<nav class="lx-nav is-solid">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <span class="small text-soft d-none d-md-inline"><i class="bi bi-shield-lock text-gold me-2"></i>Hệ thống Đặt xe & Thanh toán Bảo mật SSL</span>
        <div class="d-flex align-items-center gap-3">
            <a href="compare?car1=${car != null ? car.id : 1}" class="lx-icon-link d-none d-sm-inline-flex"><i class="bi bi-arrow-left-right"></i><span>So sánh xe</span></a>
            <a href="car-detail?id=${car != null ? car.id : 1}" class="lx-icon-link"><i class="bi bi-arrow-left"></i><span>Quay lại</span></a>
        </div>
    </div>
</nav>

<main style="padding-top: 120px;" class="pb-5">
    <div class="container">
        <div class="text-center mb-4 lx-fade-up">
            <span class="lx-eyebrow center">Phiếu Đặt Thuê Xe Hạng Sang</span>
            <h1 class="lx-title">Hoàn tất <em>đặt chỗ</em></h1>
        </div>

        <c:if test="${not empty error}">
            <div class="lx-alert lx-alert-danger mb-4" style="background:rgba(231,76,60,0.15);border:1px solid #e74c3c;color:#ff6b6b;padding:14px 20px;border-radius:12px;">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                <span>${error}</span>
            </div>
        </c:if>

        <ol class="lx-steps lx-fade-up d1">
            <li class="is-done"><span class="dot"><i class="bi bi-check-lg"></i></span><span class="txt">Chọn xe</span></li>
            <li class="is-active"><span class="dot">2</span><span class="txt">Lịch trình & Dịch vụ</span></li>
            <li><span class="dot">3</span><span class="txt">Thanh toán (Tiền mặt / QR)</span></li>
            <li><span class="dot">4</span><span class="txt">Xác nhận đơn</span></li>
        </ol>

        <form action="${pageContext.request.contextPath}/booking" method="post" data-price-calc="${car != null ? car.pricePerDay : 25000000}" id="bookingForm">
            <input type="hidden" name="carId" value="${car != null ? car.id : 1}">
            <div class="row g-5">
                <!-- ========== CỘT TRÁI: THÔNG TIN ĐẶT XE ========== -->
                <div class="col-lg-8">

                    <!-- 1. Chọn lịch thuê, Màu xe & Địa điểm nhận - trả xe (Chức năng #7 & #10) -->
                    <section class="lx-panel mb-4 reveal">
                        <h2 class="lx-panel-title"><span class="num">1</span>Lịch trình thuê, Màu xe & Địa điểm nhận / trả xe</h2>
                        <div class="row g-3">
                            <!-- Chọn màu ngoại thất xe -->
                            <div class="col-12">
                                <label class="lx-label"><i class="bi bi-palette-fill text-gold me-1"></i>Chọn Màu Ngoại Thất Xe Yêu Cầu</label>
                                <input type="hidden" name="carColor" id="bkCarColorInput" value="<%= prefillCarColor %>">
                                <div class="lx-color-swatches mt-1" id="bkColorSwatches">
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Nguyên Bản") ? "is-active" : "" %>"
                                            data-color="Màu Nguyên Bản (Tiêu chuẩn hãng)"
                                            data-filter="none"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: linear-gradient(135deg, #E6CF9F, #9E804A);"></span>
                                        <span>Nguyên Bản Hãng</span>
                                    </button>
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Đen") ? "is-active" : "" %>"
                                            data-color="Đen Huyền Bí (Obsidian Black)"
                                            data-filter="saturate(0.18) brightness(0.82) contrast(1.22)"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #4a4a52, #0d0d0f);"></span>
                                        <span>Đen Obsidian</span>
                                    </button>
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Trắng") ? "is-active" : "" %>"
                                            data-color="Trắng Ngọc Trai (Alpine Pearl White)"
                                            data-filter="saturate(0.15) brightness(1.16) contrast(1.06)"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #ffffff, #cfd2d6);"></span>
                                        <span>Trắng Ngọc Trai</span>
                                    </button>
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Đỏ") ? "is-active" : "" %>"
                                            data-color="Đỏ Thể Thao (Rosso Corsa)"
                                            data-filter="sepia(0.38) saturate(2.6) hue-rotate(-32deg) brightness(0.96) contrast(1.12)"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #ff4d4d, #8b0000);"></span>
                                        <span>Đỏ Thể Thao</span>
                                    </button>
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Xanh") ? "is-active" : "" %>"
                                            data-color="Xanh Hoàng Gia (Royal Sapphire)"
                                            data-filter="sepia(0.32) saturate(2.2) hue-rotate(175deg) brightness(0.96) contrast(1.12)"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #4facfe, #0f3460);"></span>
                                        <span>Xanh Hoàng Gia</span>
                                    </button>
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Vàng") ? "is-active" : "" %>"
                                            data-color="Vàng Champagne (Champagne Gold)"
                                            data-filter="sepia(0.55) saturate(1.65) hue-rotate(5deg) brightness(1.02) contrast(1.08)"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #f6d365, #9e804a);"></span>
                                        <span>Vàng Champagne</span>
                                    </button>
                                    <button type="button" class="lx-color-swatch <%= prefillCarColor.contains("Bạc") ? "is-active" : "" %>"
                                            data-color="Bạc Ánh Kim (Liquid Silver)"
                                            data-filter="grayscale(0.88) brightness(1.08) contrast(1.14)"
                                            onclick="selectBookingCarColor(this)">
                                        <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #f5f7fa, #7f8c8d);"></span>
                                        <span>Bạc Ánh Kim</span>
                                    </button>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkStart"><i class="bi bi-calendar-event text-gold me-1"></i>Ngày bắt đầu nhận xe <span class="text-danger">*</span></label>
                                <input type="date" class="lx-input" name="startDate" id="bkStart" value="<%= prefillStart %>" data-date-start="bkEnd" required>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkEnd"><i class="bi bi-calendar-check text-gold me-1"></i>Ngày kết thúc trả xe <span class="text-danger">*</span></label>
                                <input type="date" class="lx-input" name="endDate" id="bkEnd" value="<%= prefillEnd %>" required>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkPickup"><i class="bi bi-geo-alt text-gold me-1"></i>Địa điểm nhận xe</label>
                                <select class="lx-select" name="pickupLocation" id="bkPickup" onchange="handlePickupChange(this.value)">
                                    <option value="Showroom LuxeDrive Hà Nội (36 Tràng Tiền, Hoàn Kiếm)" <%= "1".equals(prefillBranch) ? "selected" : "" %>>Tại Showroom Hà Nội – 36 Tràng Tiền</option>
                                    <option value="Showroom LuxeDrive TP.HCM (15 Lê Duẩn, Quận 1)" <%= "2".equals(prefillBranch) ? "selected" : "" %>>Tại Showroom TP.HCM – 15 Lê Duẩn, Q.1</option>
                                    <option value="Sân bay Quốc tế Nội Bài – Sảnh VIP A">Tại Sân bay Quốc tế Nội Bài (Sảnh VIP)</option>
                                    <option value="Sân bay Quốc tế Tân Sơn Nhất – Sảnh Thương Gia" <%= "3".equals(prefillBranch) ? "selected" : "" %>>Tại Sân bay Quốc tế Tân Sơn Nhất</option>
                                    <option value="Giao tận nơi">Giao xe tận nơi (Nhà riêng / Khách sạn / Sự kiện)</option>
                                </select>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkReturn"><i class="bi bi-flag text-gold me-1"></i>Địa điểm trả xe</label>
                                <select class="lx-select" name="returnLocation" id="bkReturn">
                                    <option value="SAME">Trả xe tại cùng địa điểm nhận</option>
                                    <option value="Showroom LuxeDrive Hà Nội (36 Tràng Tiền, Hoàn Kiếm)">Tại Showroom Hà Nội – 36 Tràng Tiền</option>
                                    <option value="Showroom LuxeDrive TP.HCM (15 Lê Duẩn, Quận 1)">Tại Showroom TP.HCM – 15 Lê Duẩn, Q.1</option>
                                    <option value="Sân bay Quốc tế Nội Bài – Sảnh VIP A">Tại Sân bay Quốc tế Nội Bài</option>
                                    <option value="Sân bay Quốc tế Tân Sơn Nhất – Sảnh Thương Gia">Tại Sân bay Quốc tế Tân Sơn Nhất</option>
                                    <option value="Nhân viên Concierge thu hồi xe tận nơi">Nhân viên đến nhận xe tận nơi</option>
                                </select>
                            </div>
                            <div class="col-12" id="customAddressWrap" style="display:none;">
                                <label class="lx-label" for="customAddress"><i class="bi bi-pin-map-fill text-gold me-1"></i>Địa chỉ nhận xe tận nơi chi tiết <span class="text-danger">*</span></label>
                                <input type="text" class="lx-input" name="customAddress" id="customAddress" placeholder="Nhập số nhà, tên đường, khách sạn hoặc sảnh tòa nhà để Concierge giao xe...">
                            </div>
                        </div>
                    </section>

                    <!-- 2. Thông tin khách hàng -->
                    <section class="lx-panel mb-4 reveal">
                        <h2 class="lx-panel-title"><span class="num">2</span>Thông tin khách hàng đứng tên hợp đồng</h2>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="lx-label" for="bkName">Họ và tên khách hàng</label>
                                <input type="text" class="lx-input" name="fullName" id="bkName" value="${account != null ? account.fullname : ''}" required>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkPhone">Số điện thoại liên hệ</label>
                                <input type="tel" class="lx-input" name="phone" id="bkPhone" value="${account != null ? account.phone : ''}" required>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkEmail">Email nhận phiếu xác nhận</label>
                                <input type="email" class="lx-input" name="email" id="bkEmail" value="${account != null ? account.email : ''}" required>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-label" for="bkIdCard">Số CCCD / GPLX đối chiếu</label>
                                <input type="text" class="lx-input" name="idCard" id="bkIdCard" value="${account != null && not empty account.driverLicense ? account.driverLicense : ''}" placeholder="Nhập số CCCD hoặc GPLX (VD: 079198001234)" required>
                            </div>
                            <div class="col-12">
                                <label class="lx-label" for="bkNote">Ghi chú lịch trình / Yêu cầu đặc biệt</label>
                                <textarea class="lx-input" name="note" id="bkNote" rows="2" placeholder="VD: Đón đúng 8h30 sáng, chuẩn bị nước khoáng Evian, trang trí nơ trắng..."></textarea>
                            </div>
                        </div>
                    </section>

                    <!-- 3. Chọn tùy chọn dịch vụ đi kèm (Chức năng #6) -->
                    <section class="lx-panel mb-4 reveal">
                        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                            <h2 class="lx-panel-title mb-0"><span class="num">3</span>Tùy chọn dịch vụ đi kèm</h2>
                            <span class="small text-secondary">Tự động cộng vào tổng chi phí thuê xe</span>
                        </div>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="lx-option">
                                    <input type="checkbox" name="extras" value="DRIVER" id="chkDriver" data-extra="2000000" data-per-day <%= checkDriver ? "checked" : "" %> onchange="toggleChauffeurBox(this.checked)">
                                    <span class="lx-option-icon"><i class="bi bi-person-badge"></i></span>
                                    <span><strong>Thuê có tài xế riêng</strong><small>Chauffeur thông thạo tiếng Anh, phục vụ 12h/ngày</small></span>
                                    <span class="lx-option-price">+2tr/ngày</span>
                                </label>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-option">
                                    <input type="checkbox" name="extras" value="INSURANCE" id="chkInsurance" data-extra="1500000" data-per-day>
                                    <span class="lx-option-icon"><i class="bi bi-shield-check"></i></span>
                                    <span><strong>Gói bảo hiểm thân vỏ VIP</strong><small>Miễn trừ 100% rủi ro va quệt thân vỏ</small></span>
                                    <span class="lx-option-price">+1,5tr/ngày</span>
                                </label>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-option">
                                    <input type="checkbox" name="extras" value="DELIVERY" id="chkDelivery" data-extra="1000000">
                                    <span class="lx-option-icon"><i class="bi bi-truck"></i></span>
                                    <span><strong>Giao xe tận nơi</strong><small>Giao nhận xe tận Sân bay, Khách sạn, Biệt thự</small></span>
                                    <span class="lx-option-price">+1tr/lượt</span>
                                </label>
                            </div>
                            <div class="col-md-6">
                                <label class="lx-option">
                                    <input type="checkbox" name="extras" value="WEDDING" id="chkWedding" data-extra="3000000">
                                    <span class="lx-option-icon"><i class="bi bi-flower1"></i></span>
                                    <span><strong>Trang trí xe cưới / Sự kiện</strong><small>Hoa tươi nhập khẩu & bảng tên sự kiện</small></span>
                                    <span class="lx-option-price">+3tr/lượt</span>
                                </label>
                            </div>
                        </div>

                        <!-- Khung chọn Tài xế riêng (Chauffeur VIP) hiển thị khi tích chọn Thuê có tài xế -->
                        <div id="driverSelectionBox" class="mt-4 pt-3 border-top border-secondary border-opacity-25" style="display: <%= checkDriver ? "block" : "none" %>;">
                            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                                <div>
                                    <h6 class="text-gold mb-1"><i class="bi bi-person-vcard-fill me-2"></i>Chọn Tài Xế Riêng (Chauffeur VIP) Phục Vụ Chuyến Đi Của Bạn</h6>
                                    <div class="small text-secondary">Quý khách chủ động chọn tài xế phù hợp để biết trước thông tin người sẽ trực tiếp đón và phục vụ mình:</div>
                                </div>
                                <span class="badge bg-dark border border-warning text-gold"><i class="bi bi-patch-check-fill me-1"></i>Đã xác minh lý lịch & chứng chỉ VIP</span>
                            </div>

                            <div class="row g-3">
                                <!-- Tài xế 1 -->
                                <div class="col-md-6">
                                    <label class="chauffeur-card <%= "DRV1".equals(prefillChauffeur) ? "is-selected" : "" %>" id="chCard_DRV1" onclick="selectChauffeur('DRV1', 'Nguyễn Minh Quân (SĐT: 0903 881 268)')">
                                        <input type="radio" name="selectedChauffeur" value="Nguyễn Minh Quân - SĐT: 0903 881 268 (10 năm KN, Tiếng Anh IELTS 7.5)" id="rad_DRV1" <%= "DRV1".equals(prefillChauffeur) ? "checked" : "" %> style="display:none;">
                                        <div class="chauffeur-avatar">MQ</div>
                                        <div class="flex-grow-1">
                                            <div class="d-flex justify-content-between align-items-center">
                                                <strong class="text-white">Nguyễn Minh Quân (36 tuổi)</strong>
                                                <span class="badge bg-warning text-dark">5.0 ★</span>
                                            </div>
                                            <div class="small text-gold mt-1"><i class="bi bi-award me-1"></i>10 năm KN · Chuyên Rolls-Royce & Maybach</div>
                                            <div class="small text-secondary mt-1">
                                                <div><i class="bi bi-translate me-1"></i>Ngoại ngữ: Tiếng Anh lưu loát (IELTS 7.5)</div>
                                                <div><i class="bi bi-telephone-fill text-gold me-1"></i>SĐT liên hệ: <strong class="text-white">0903 881 268</strong> · 320 chuyến VIP</div>
                                            </div>
                                        </div>
                                    </label>
                                </div>

                                <!-- Tài xế 2 -->
                                <div class="col-md-6">
                                    <label class="chauffeur-card <%= "DRV2".equals(prefillChauffeur) ? "is-selected" : "" %>" id="chCard_DRV2" onclick="selectChauffeur('DRV2', 'Trần Hoàng Bảo (SĐT: 0918 662 945)')">
                                        <input type="radio" name="selectedChauffeur" value="Trần Hoàng Bảo - SĐT: 0918 662 945 (12 năm KN, Chuyên Sự Kiện & Lễ Cưới)" id="rad_DRV2" <%= "DRV2".equals(prefillChauffeur) ? "checked" : "" %> style="display:none;">
                                        <div class="chauffeur-avatar">HB</div>
                                        <div class="flex-grow-1">
                                            <div class="d-flex justify-content-between align-items-center">
                                                <strong class="text-white">Trần Hoàng Bảo (39 tuổi)</strong>
                                                <span class="badge bg-warning text-dark">4.9 ★</span>
                                            </div>
                                            <div class="small text-gold mt-1"><i class="bi bi-award me-1"></i>12 năm KN · Chuyên Xe Hoa & Sự Kiện Thượng Lưu</div>
                                            <div class="small text-secondary mt-1">
                                                <div><i class="bi bi-translate me-1"></i>Ngoại ngữ: Tiếng Anh · Tiếng Hàn</div>
                                                <div><i class="bi bi-telephone-fill text-gold me-1"></i>SĐT liên hệ: <strong class="text-white">0918 662 945</strong> · 410 chuyến VIP</div>
                                            </div>
                                        </div>
                                    </label>
                                </div>

                                <!-- Tài xế 3 -->
                                <div class="col-md-6">
                                    <label class="chauffeur-card <%= "DRV3".equals(prefillChauffeur) ? "is-selected" : "" %>" id="chCard_DRV3" onclick="selectChauffeur('DRV3', 'Lê Quốc Khánh (SĐT: 0989 415 302)')">
                                        <input type="radio" name="selectedChauffeur" value="Lê Quốc Khánh - SĐT: 0989 415 302 (8 năm KN, Chuyên SUV & Đón Sân Bay)" id="rad_DRV3" <%= "DRV3".equals(prefillChauffeur) ? "checked" : "" %> style="display:none;">
                                        <div class="chauffeur-avatar">QK</div>
                                        <div class="flex-grow-1">
                                            <div class="d-flex justify-content-between align-items-center">
                                                <strong class="text-white">Lê Quốc Khánh (33 tuổi)</strong>
                                                <span class="badge bg-warning text-dark">4.9 ★</span>
                                            </div>
                                            <div class="small text-gold mt-1"><i class="bi bi-award me-1"></i>8 năm KN · Chuyên SUV Hạng Sang & Sân Bay</div>
                                            <div class="small text-secondary mt-1">
                                                <div><i class="bi bi-translate me-1"></i>Ngoại ngữ: Tiếng Anh · Tiếng Trung</div>
                                                <div><i class="bi bi-telephone-fill text-gold me-1"></i>SĐT liên hệ: <strong class="text-white">0989 415 302</strong> · 265 chuyến VIP</div>
                                            </div>
                                        </div>
                                    </label>
                                </div>

                                <!-- Tài xế 4 -->
                                <div class="col-md-6">
                                    <label class="chauffeur-card <%= "DRV4".equals(prefillChauffeur) ? "is-selected" : "" %>" id="chCard_DRV4" onclick="selectChauffeur('DRV4', 'Phạm Đức Anh (SĐT: 0972 508 719)')">
                                        <input type="radio" name="selectedChauffeur" value="Phạm Đức Anh - SĐT: 0972 508 719 (9 năm KN, Chuyên Siêu Xe Thể Thao)" id="rad_DRV4" <%= "DRV4".equals(prefillChauffeur) ? "checked" : "" %> style="display:none;">
                                        <div class="chauffeur-avatar">ĐA</div>
                                        <div class="flex-grow-1">
                                            <div class="d-flex justify-content-between align-items-center">
                                                <strong class="text-white">Phạm Đức Anh (35 tuổi)</strong>
                                                <span class="badge bg-warning text-dark">5.0 ★</span>
                                            </div>
                                            <div class="small text-gold mt-1"><i class="bi bi-award me-1"></i>9 năm KN · Chuyên Ferrari, Lamborghini, Porsche</div>
                                            <div class="small text-secondary mt-1">
                                                <div><i class="bi bi-translate me-1"></i>Ngoại ngữ: Tiếng Anh giao tiếp</div>
                                                <div><i class="bi bi-telephone-fill text-gold me-1"></i>SĐT liên hệ: <strong class="text-white">0972 508 719</strong> · 195 chuyến VIP</div>
                                            </div>
                                        </div>
                                    </label>
                                </div>
                            </div>
                        </div>
                    </section>

                    <!-- 4. Chọn phương thức thanh toán: TIỀN MẶT vs ONLINE (Chức năng #11) -->
                    <section class="lx-panel reveal">
                        <h2 class="lx-panel-title"><span class="num">4</span>Phương thức thanh toán / Đặt cọc</h2>
                        <p class="text-secondary small mb-3">Quý khách vui lòng chọn 1 trong 2 hình thức thanh toán dưới đây:</p>

                        <div class="d-grid gap-3">
                            <!-- Loại 1: Thanh toán Online (QR Chuyển khoản / Cổng thanh toán) -->
                            <label class="payment-method-card is-selected" id="cardOnline" onclick="selectPaymentMethod('ONLINE')">
                                <input type="radio" name="paymentMethod" value="ONLINE" id="radOnline" checked class="mt-1" style="accent-color: var(--lx-gold); transform: scale(1.25);">
                                <span class="lx-option-icon" style="width:48px;height:48px;border-radius:12px;background:rgba(201,169,110,0.15);display:flex;align-items:center;justify-content:center;color:var(--lx-gold);font-size:22px;flex-shrink:0;">
                                    <i class="bi bi-qr-code-scan"></i>
                                </span>
                                <div class="flex-grow-1">
                                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                                        <strong class="text-white fs-6">1. Thanh toán Online (Mã QR Chuyển Khoản Ngân Hàng / VNPay)</strong>
                                        <span class="badge bg-warning text-dark">Khuyên dùng · Duyệt tự động</span>
                                    </div>
                                    <div class="small text-secondary mt-1">
                                        Hệ thống sinh <strong class="text-gold">Mã QR VietQR động</strong> kèm <strong class="text-gold">Mã nội dung chuyển khoản định danh</strong> cho đơn hàng của bạn. Hỗ trợ đặt cọc trước 30% hoặc thanh toán 100% giá trị đơn.
                                    </div>
                                </div>
                            </label>

                            <!-- Loại 2: Thanh toán bằng Tiền mặt -->
                            <label class="payment-method-card" id="cardCash" onclick="selectPaymentMethod('CASH')">
                                <input type="radio" name="paymentMethod" value="CASH" id="radCash" class="mt-1" style="accent-color: var(--lx-gold); transform: scale(1.25);">
                                <span class="lx-option-icon" style="width:48px;height:48px;border-radius:12px;background:rgba(111,175,139,0.15);display:flex;align-items:center;justify-content:center;color:#6faf8b;font-size:22px;flex-shrink:0;">
                                    <i class="bi bi-cash-coin"></i>
                                </span>
                                <div class="flex-grow-1">
                                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                                        <strong class="text-white fs-6">2. Thanh toán bằng Tiền mặt (Khi nhận xe / Tại Showroom)</strong>
                                        <span class="badge border border-secondary text-secondary">Thanh toán trực tiếp</span>
                                    </div>
                                    <div class="small text-secondary mt-1">
                                        Tạo phiếu giữ xe trên hệ thống và thanh toán trực tiếp bằng tiền mặt tại Quầy Thu Ngân Showroom hoặc cho nhân viên Concierge khi nhận bàn giao xe.
                                    </div>
                                </div>
                            </label>
                        </div>

                        <!-- Khung hướng dẫn chi tiết cho Thanh toán Online -->
                        <div id="previewOnline" class="payment-preview-box">
                            <div class="d-flex align-items-center gap-2 text-gold fw-semibold mb-2">
                                <i class="bi bi-bank2"></i> Thông tin tài khoản nhận chuyển khoản Online (sẽ hiển thị kèm mã QR ở bước kế tiếp):
                            </div>
                            <div class="row g-2 small">
                                <div class="col-sm-6 text-secondary">Ngân hàng thụ hưởng: <strong class="text-white">MB Bank (Ngân hàng Quân Đội)</strong></div>
                                <div class="col-sm-6 text-secondary">Số tài khoản: <strong class="text-gold font-monospace">0912345678</strong></div>
                                <div class="col-sm-6 text-secondary">Chủ tài khoản: <strong class="text-white">CONG TY CP LUXE DRIVE VIET NAM</strong></div>
                                <div class="col-sm-6 text-secondary">Mã chuyển khoản: <strong class="text-warning font-monospace">LUXEDRIVE BK[Mã_Đơn]</strong> (Cấp tự động)</div>
                            </div>
                        </div>

                        <!-- Khung hướng dẫn chi tiết cho Thanh toán Tiền mặt -->
                        <div id="previewCash" class="payment-preview-box" style="display:none; border-color: rgba(111,175,139,0.4);">
                            <div class="d-flex align-items-center gap-2 fw-semibold mb-2" style="color:#6faf8b;">
                                <i class="bi bi-check2-circle"></i> Quy trình Thanh toán Tiền mặt tại LUXE DRIVE:
                            </div>
                            <ul class="small text-secondary mb-0 ps-3">
                                <li>Sau khi bấm xác nhận, hệ thống sẽ tạo phiếu đặt xe ở trạng thái <strong class="text-white">Chờ duyệt (Thanh toán tiền mặt)</strong>.</li>
                                <li>Nhân viên Concierge sẽ gọi điện xác nhận lịch trình trong vòng 15 phút.</li>
                                <li>Quý khách mang theo CCCD + GPLX bản gốc và thanh toán tiền mặt trực tiếp khi ký biên bản nhận xe.</li>
                            </ul>
                        </div>

                        <label class="lx-check mt-4">
                            <input type="checkbox" required id="bkAgree" checked>
                            <span class="box"></span>
                            Tôi xác nhận các thông tin trên là chính xác và đồng ý với <a href="#" class="ms-1 text-gold">Điều khoản thuê xe LUXE DRIVE</a>.
                        </label>
                    </section>
                </div>

                <!-- ========== CỘT PHẢI: TÍNH TỔNG TIỀN TỰ ĐỘNG (Chức năng #8) ========== -->
                <aside class="col-lg-4">
                    <div class="lx-panel lx-booking-card">
                        <div class="lx-mini-car">
                            <img src="<%= carObj != null ? carObj.getImageUrl() : "assets/images/cars/phantom.jpg" %>" alt="<%= carObj != null ? carObj.getName() : "Xe sang" %>" id="bkMiniCarImg" onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                            <div>
                                <div class="lx-car-brand mb-0"><%= carObj != null && carObj.getBrandName() != null ? carObj.getBrandName() : "Luxury" %> · <%= carObj != null ? carObj.getCategory() : "Sedan" %></div>
                                <h5><%= carObj != null ? carObj.getName() : "Rolls-Royce Phantom VIII" %></h5>
                                <span class="text-gold small"><lx:price amount="${car != null ? car.pricePerDay : 25000000}"/> / ngày</span>
                            </div>
                        </div>

                        <div class="formula-badge mb-3 text-center">
                            <i class="bi bi-calculator me-1"></i> Công thức: <strong>Số ngày × Giá/ngày + Phụ phí dịch vụ</strong>
                        </div>

                        <div class="lx-summary-row">
                            <span>Màu ngoại thất</span>
                            <strong id="summaryCarColorText" class="text-gold"><%= prefillCarColor %></strong>
                        </div>
                        <div class="lx-summary-row"><span>Số ngày thuê</span><strong data-out="days">1 ngày</strong></div>
                        <div class="lx-summary-row"><span>Tiền thuê xe cơ bản</span><strong data-out="rent">—</strong></div>
                        <div class="lx-summary-row"><span>Phụ phí dịch vụ đi kèm</span><strong data-out="extra">—</strong></div>
                        <div class="lx-summary-row">
                            <span>Tài xế phục vụ</span>
                            <strong id="summaryChauffeurText" class="text-gold"><%= checkDriver ? "Nguyễn Minh Quân (0903 881 268)" : "Tự lái (Không kèm tài xế)" %></strong>
                        </div>
                        <div class="lx-summary-row"><span>Thuế & Bảo hiểm cơ bản</span><strong data-out="vat" class="text-success">Đã bao gồm</strong></div>

                        <div class="lx-summary-total mt-3"><span>Tổng tiền thuê</span><strong data-out="total">—</strong></div>
                        <div class="lx-summary-row mt-2"><span class="text-gold">Đặt cọc tiêu chuẩn (30%)</span><strong class="text-gold" data-out="deposit">—</strong></div>

                        <button type="submit" class="btn-lx btn-lx-gold btn-lx-block mt-4" id="bkSubmit">
                            <i class="bi bi-qr-code-scan me-1" id="bkSubmitIcon"></i>
                            <span id="bkSubmitText">Tiếp tục lấy Mã QR & Thanh toán Online</span>
                        </button>

                        <div class="d-flex justify-content-center gap-4 mt-4 text-muted-lx fs-5">
                            <span title="Tiền mặt"><i class="bi bi-cash-stack"></i></span>
                            <span title="Mã QR VietQR"><i class="bi bi-qr-code-scan"></i></span>
                            <span title="Chuyển khoản Ngân hàng"><i class="bi bi-bank"></i></span>
                            <span title="Bảo mật hợp đồng"><i class="bi bi-shield-check"></i></span>
                        </div>
                    </div>
                </aside>
            </div>
        </form>
    </div>
</main>

<footer class="lx-footer-bottom text-center" style="margin-top:0;">
    © 2026 LUXE DRIVE · Hệ thống Cho Thuê Xe Sang Trọng
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="assets/js/main.js"></script>
<script>
    // Khởi tạo ngày mặc định (hôm nay -> ngày mai) nếu người dùng chưa chọn từ trang trước
    (function initDates() {
        const startEl = document.getElementById('bkStart');
        const endEl = document.getElementById('bkEnd');
        if (startEl && !startEl.value) {
            const today = new Date();
            const tomorrow = new Date(today.getTime() + 86400000);
            startEl.value = today.toISOString().split('T')[0];
            if (endEl && !endEl.value) {
                endEl.value = tomorrow.toISOString().split('T')[0];
            }
            startEl.dispatchEvent(new Event('change'));
        }
    })();

    function handlePickupChange(val) {
        const wrap = document.getElementById('customAddressWrap');
        const input = document.getElementById('customAddress');
        const chkDelivery = document.getElementById('chkDelivery');
        if (val && val.indexOf('Giao tận nơi') !== -1) {
            wrap.style.display = 'block';
            input.required = true;
            if (chkDelivery && !chkDelivery.checked) {
                chkDelivery.checked = true;
                chkDelivery.dispatchEvent(new Event('change'));
            }
        } else {
            wrap.style.display = 'none';
            input.required = false;
        }
    }

    function selectPaymentMethod(method) {
        const cardOnline = document.getElementById('cardOnline');
        const cardCash = document.getElementById('cardCash');
        const radOnline = document.getElementById('radOnline');
        const radCash = document.getElementById('radCash');
        const previewOnline = document.getElementById('previewOnline');
        const previewCash = document.getElementById('previewCash');
        const submitText = document.getElementById('bkSubmitText');
        const submitIcon = document.getElementById('bkSubmitIcon');

        if (method === 'ONLINE') {
            radOnline.checked = true;
            cardOnline.classList.add('is-selected');
            cardCash.classList.remove('is-selected');
            previewOnline.style.display = 'block';
            previewCash.style.display = 'none';
            submitText.textContent = 'Tiếp tục lấy Mã QR & Thanh toán Online';
            submitIcon.className = 'bi bi-qr-code-scan me-1';
        } else {
            radCash.checked = true;
            cardCash.classList.add('is-selected');
            cardOnline.classList.remove('is-selected');
            previewOnline.style.display = 'none';
            previewCash.style.display = 'block';
            submitText.textContent = 'Xác nhận Đặt xe (Thanh toán Tiền mặt)';
            submitIcon.className = 'bi bi-check2-circle me-1';
        }
    }

    let currentChauffeurLabel = 'Nguyễn Minh Quân (SĐT: 0903 881 268)';
    (function initChauffeurSummary() {
        const map = {
            'DRV1': 'Nguyễn Minh Quân (0903 881 268)',
            'DRV2': 'Trần Hoàng Bảo (0918 662 945)',
            'DRV3': 'Lê Quốc Khánh (0989 415 302)',
            'DRV4': 'Phạm Đức Anh (0972 508 719)'
        };
        const pre = '<%= prefillChauffeur %>';
        if (map[pre]) currentChauffeurLabel = map[pre];
        const chk = document.getElementById('chkDriver');
        const out = document.getElementById('summaryChauffeurText');
        if (out) {
            out.textContent = (chk && chk.checked) ? currentChauffeurLabel : 'Tự lái (Không kèm tài xế)';
        }
    })();

    function selectChauffeur(code, shortLabel) {
        currentChauffeurLabel = shortLabel;
        ['DRV1', 'DRV2', 'DRV3', 'DRV4'].forEach(function(id) {
            const card = document.getElementById('chCard_' + id);
            const rad = document.getElementById('rad_' + id);
            if (card) {
                if (id === code) card.classList.add('is-selected');
                else card.classList.remove('is-selected');
            }
            if (rad && id === code) rad.checked = true;
        });
        const out = document.getElementById('summaryChauffeurText');
        if (out) out.textContent = shortLabel;
    }

    function toggleChauffeurBox(checked) {
        const box = document.getElementById('driverSelectionBox');
        const out = document.getElementById('summaryChauffeurText');
        if (box) box.style.display = checked ? 'block' : 'none';
        if (out) out.textContent = checked ? currentChauffeurLabel : 'Tự lái (Không kèm tài xế)';
    }

    function selectBookingCarColor(btn) {
        if (!btn) return;
        document.querySelectorAll('#bkColorSwatches .lx-color-swatch').forEach(function(s) {
            s.classList.remove('is-active');
        });
        btn.classList.add('is-active');
        const colorVal = btn.dataset.color || 'Màu Nguyên Bản (Tiêu chuẩn hãng)';
        const filterVal = btn.dataset.filter || 'none';
        const inp = document.getElementById('bkCarColorInput');
        if (inp) inp.value = colorVal;
        const sumTxt = document.getElementById('summaryCarColorText');
        if (sumTxt) sumTxt.textContent = colorVal;
        const miniImg = document.getElementById('bkMiniCarImg');
        if (miniImg) miniImg.style.filter = filterVal;
    }

    (function initBookingCarColor() {
        const activeBtn = document.querySelector('#bkColorSwatches .lx-color-swatch.is-active');
        if (activeBtn) {
            const miniImg = document.getElementById('bkMiniCarImg');
            if (miniImg && activeBtn.dataset.filter) {
                miniImg.style.filter = activeBtn.dataset.filter;
            }
        }
    })();
</script>
</body>
</html>
