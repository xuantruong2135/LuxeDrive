<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="lx" uri="/WEB-INF/tlds/luxedrive.tld" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi Tiết Đơn Đặt Xe #BK-${booking.id} – LUXE DRIVE</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .timeline-track {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 12px;
            margin: 24px 0;
        }
        .timeline-step {
            background: rgba(18,18,22,0.85);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 12px;
            padding: 16px;
            text-align: center;
            position: relative;
        }
        .timeline-step.done {
            border-color: rgba(111,175,139,0.5);
            background: rgba(111,175,139,0.1);
        }
        .timeline-step.current {
            border-color: var(--lx-gold);
            background: rgba(201,169,110,0.15);
            box-shadow: 0 6px 20px rgba(201,169,110,0.15);
        }
        .timeline-step .step-icon {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 18px;
            margin-bottom: 8px;
            background: rgba(255,255,255,0.08);
            color: var(--lx-muted);
        }
        .timeline-step.done .step-icon {
            background: #6faf8b;
            color: #0b0b0c;
        }
        .timeline-step.current .step-icon {
            background: var(--lx-gold);
            color: #0b0b0c;
        }
        .info-kv {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            padding: 11px 0;
            border-bottom: 1px solid rgba(255,255,255,0.07);
            gap: 16px;
        }
        .info-kv > span:first-child {
            flex-shrink: 0;
        }
        .info-kv > strong,
        .info-kv > span:last-child {
            text-align: right;
            word-break: break-word;
            max-width: 65%;
        }
        .info-kv:last-child {
            border-bottom: none;
        }
        @media (max-width: 768px) {
            .timeline-track {
                grid-template-columns: 1fr 1fr;
            }
        }
    </style>
</head>
<body>

<nav class="lx-nav is-solid">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <div class="d-flex align-items-center gap-3">
            <a href="profile?tab=bookings" class="lx-icon-link"><i class="bi bi-clock-history"></i><span>Lịch sử đặt xe</span></a>
            <a href="cars" class="btn-lx btn-lx-outline btn-lx-sm">Bộ sưu tập xe</a>
        </div>
    </div>
</nav>

<main style="padding-top: 115px;" class="pb-5">
    <div class="container">

        <!-- Thông báo trạng thái sau khi đặt xe / thanh toán -->
        <c:if test="${param.msg == 'PaymentSuccess'}">
            <div class="lx-panel mb-4" style="border-color: #6faf8b; background: rgba(111,175,139,0.14);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-patch-check-fill fs-2" style="color:#6faf8b;"></i>
                    <div>
                        <h5 class="mb-1 text-white">Thanh toán trực tuyến thành công!</h5>
                        <p class="small text-secondary mb-0">
                            Hệ thống đã ghi nhận giao dịch chuyển khoản mã <strong class="text-gold font-monospace">${booking.transactionCode}</strong>. Đơn đặt xe <strong class="text-white">#BK-${booking.id}</strong> đã được chuyển sang trạng thái <strong class="text-success">Đã xác nhận đặt cọc</strong>.
                        </p>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'BookingCashSuccess'}">
            <div class="lx-panel mb-4" style="border-color: var(--lx-gold); background: rgba(201,169,110,0.12);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-cash-coin fs-2 text-gold"></i>
                    <div>
                        <h5 class="mb-1 text-white">Khởi tạo phiếu đặt xe thành công (Thanh toán Tiền mặt)!</h5>
                        <p class="small text-secondary mb-0">
                            Đơn đặt xe <strong class="text-gold">#BK-${booking.id}</strong> đã được ghi nhận với phương thức <strong class="text-white">Thanh toán bằng Tiền mặt khi nhận xe</strong>. Nhân viên Concierge sẽ liên hệ xác nhận lịch trình trong 15 phút. Nếu muốn đổi sang quét mã QR để duyệt tự động, bạn có thể bấm nút <em>"Chuyển sang Thanh toán Online (Mã QR)"</em> bên dưới.
                        </p>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'Cancelled'}">
            <div class="lx-panel mb-4" style="border-color: #e74c3c; background: rgba(231,76,60,0.12);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-x-octagon-fill fs-3 text-danger"></i>
                    <div>
                        <h6 class="mb-0 text-white">Đơn đặt xe #BK-${booking.id} đã được hủy theo yêu cầu.</h6>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'ContractSigned'}">
            <div class="lx-panel mb-4" style="border-color: #6faf8b; background: rgba(111,175,139,0.14);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-file-earmark-check-fill fs-2" style="color:#6faf8b;"></i>
                    <div>
                        <h5 class="mb-1 text-white">Ký & Cập nhật Hợp đồng thuê xe thành công!</h5>
                        <p class="small text-secondary mb-0">
                            Hệ thống đã ghi nhận hợp đồng mã <strong class="text-gold font-monospace">${booking.contractCode}</strong> (Người ký: <strong class="text-white">${booking.contractSignedBy}</strong>). Nhân viên Showroom sẽ đối chiếu CCCD/GPLX gốc để kích hoạt bàn giao xe.
                        </p>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'ContractVerified'}">
            <div class="lx-panel mb-4" style="border-color: var(--lx-gold); background: rgba(201,169,110,0.16);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-shield-fill-check fs-2 text-gold"></i>
                    <div>
                        <h5 class="mb-1 text-white">Hợp đồng Pháp lý #${booking.contractCode} đã được Admin/Staff xác thực!</h5>
                        <p class="small text-secondary mb-0">
                            Hồ sơ pháp lý (Hợp đồng điện tử / Bản giấy có chữ ký tươi + CCCD &amp; GPLX gốc) đã hợp lệ 100%. Đơn hàng đã đủ điều kiện pháp lý để bàn giao xe.
                        </p>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${param.msg == 'ContractInvalid'}">
            <div class="lx-panel mb-4" style="border-color: #e74c3c; background: rgba(231,76,60,0.14);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-exclamation-triangle-fill fs-3 text-danger"></i>
                    <div>
                        <h6 class="mb-0 text-white">Vui lòng nhập đầy đủ Họ tên người ký, Số CCCD/GPLX hợp lệ (tối thiểu 9 số) và tích chọn đồng ý điều khoản hợp đồng!</h6>
                    </div>
                </div>
            </div>
        </c:if>

        <!-- Header Phiếu đặt xe -->
        <div class="d-flex justify-content-between align-items-start flex-wrap gap-3 mb-4">
            <div>
                <span class="lx-eyebrow">Phiếu Xác Nhận Hợp Đồng Thuê Xe Điện Tử</span>
                <h1 class="lx-title mb-1">Chi tiết đơn đặt xe <em>#BK-${booking.id}</em></h1>
                <div class="small text-secondary">
                    Ngày khởi tạo: <strong class="text-white"><fmt:formatDate value="${booking.createdAt}" pattern="dd/MM/yyyy HH:mm"/></strong>
                    · Mã khách hàng: <strong class="text-gold">LUXE-${booking.accountId}</strong>
                </div>
            </div>
            <div class="d-flex align-items-center gap-2">
                <lx:bookingStatus status="${booking.status}"/>
                <button type="button" class="btn-lx btn-lx-outline btn-lx-sm" onclick="window.print()">
                    <i class="bi bi-printer me-1"></i> In phiếu
                </button>
            </div>
        </div>

        <!-- Tiến trình Trạng thái duyệt đơn -->
        <div class="timeline-track">
            <div class="timeline-step ${booking.status >= 1 && booking.status != 3 && booking.status != 5 ? 'done' : ''}">
                <div class="step-icon"><i class="bi bi-file-earmark-check"></i></div>
                <div class="fw-semibold text-white small">1. Tạo phiếu Booking</div>
                <div class="small text-secondary">Đã tiếp nhận thông tin</div>
            </div>
            <div class="timeline-step ${booking.status == 1 ? 'current' : ((booking.status == 2 || booking.status == 4) ? 'done' : '')}">
                <div class="step-icon"><i class="bi bi-shield-check"></i></div>
                <div class="fw-semibold text-white small">2. Trạng thái duyệt & Cọc</div>
                <div class="small text-secondary">
                    <c:choose>
                        <c:when test="${booking.status == 1}">Đang chờ xác nhận</c:when>
                        <c:when test="${booking.status == 3 || booking.status == 5}">Đơn đã hủy</c:when>
                        <c:otherwise>Đã duyệt & xác nhận cọc</c:otherwise>
                    </c:choose>
                </div>
            </div>
            <div class="timeline-step ${booking.status == 2 ? 'current' : (booking.status == 4 ? 'done' : '')}">
                <div class="step-icon"><i class="bi bi-car-front-fill"></i></div>
                <div class="fw-semibold text-white small">3. Bàn giao & Nhận xe</div>
                <div class="small text-secondary"><fmt:formatDate value="${booking.startDate}" pattern="dd/MM/yyyy"/></div>
            </div>
            <div class="timeline-step ${booking.status == 4 ? 'done current' : ''}">
                <div class="step-icon"><i class="bi bi-star-fill"></i></div>
                <div class="fw-semibold text-white small">4. Hoàn tất & Đánh giá</div>
                <div class="small text-secondary"><fmt:formatDate value="${booking.endDate}" pattern="dd/MM/yyyy"/></div>
            </div>
        </div>

        <div class="row g-4">
            <!-- ========== CỘT TRÁI: THÔNG TIN XE & LỊCH TRÌNH ========== -->
            <div class="col-lg-7">
                <!-- Thông tin xe đã đặt -->
                <section class="lx-panel mb-4">
                    <h3 class="lx-panel-title mb-3"><i class="bi bi-car-front text-gold me-2"></i>Thông tin xe hạng sang</h3>
                    <div class="row g-3 align-items-center">
                        <div class="col-sm-5">
                            <img src="${not empty booking.carImageUrl ? booking.carImageUrl : 'assets/images/cars/phantom.jpg'}"
                                 alt="${booking.carName}"
                                 class="img-fluid rounded-3"
                                 style="width:100%; height:170px; object-fit:cover; border:1px solid rgba(201,169,110,0.3);"
                                 onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                        </div>
                        <div class="col-sm-7">
                            <div class="lx-car-brand">${not empty booking.carBrandName ? booking.carBrandName : 'Luxury Brand'} · Phân khúc ${booking.carCategory}</div>
                            <h4 class="text-white mb-2">${booking.carName}</h4>
                            <div class="small text-secondary mb-3">
                                Đơn giá thuê tiêu chuẩn: <strong class="text-gold"><lx:price amount="${booking.carPricePerDay}"/> / ngày</strong>
                            </div>
                            <div class="d-flex flex-wrap gap-2">
                                <a href="car-detail?id=${booking.carId}" class="btn-lx btn-lx-outline btn-lx-sm">
                                    <i class="bi bi-eye me-1"></i>Xem trang xe
                                </a>
                                <a href="car-detail?id=${booking.carId}#reviewsSection" class="btn-lx btn-lx-gold btn-lx-sm">
                                    <i class="bi bi-chat-square-heart me-1"></i>Đánh giá & Bình luận xe
                                </a>
                            </div>
                        </div>
                    </div>
                </section>

                <!-- Chi tiết lịch trình & Địa điểm giao nhận -->
                <section class="lx-panel mb-4">
                    <h3 class="lx-panel-title mb-3"><i class="bi bi-geo-alt text-gold me-2"></i>Lịch trình & Địa điểm nhận / trả xe</h3>
                    <div class="info-kv">
                        <span class="text-secondary">Ngày bắt đầu nhận xe</span>
                        <strong class="text-white"><fmt:formatDate value="${booking.startDate}" pattern="dd/MM/yyyy"/> (08:00 SA)</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Ngày kết thúc trả xe</span>
                        <strong class="text-white"><fmt:formatDate value="${booking.endDate}" pattern="dd/MM/yyyy"/> (20:00 CH)</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Tổng thời gian thuê</span>
                        <strong class="text-gold">${rentalDays} ngày</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Địa điểm nhận xe</span>
                        <strong class="text-white text-end">${not empty booking.pickupLocation ? booking.pickupLocation : 'Showroom LuxeDrive Hà Nội'}</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Địa điểm trả xe</span>
                        <strong class="text-white text-end">${not empty booking.returnLocation ? booking.returnLocation : booking.pickupLocation}</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Tùy chọn dịch vụ đi kèm</span>
                        <strong class="text-gold text-end">${not empty booking.extras ? booking.extras : 'Gói tiêu chuẩn'}</strong>
                    </div>
                    <c:if test="${not empty booking.note}">
                        <div class="info-kv">
                            <span class="text-secondary">Ghi chú của khách hàng</span>
                            <span class="text-white text-end fst-italic">"${booking.note}"</span>
                        </div>
                    </c:if>
                </section>

                <!-- Thông tin khách hàng -->
                <section class="lx-panel">
                    <h3 class="lx-panel-title mb-3"><i class="bi bi-person-vcard text-gold me-2"></i>Thông tin người thuê xe</h3>
                    <div class="info-kv">
                        <span class="text-secondary">Họ và tên khách hàng</span>
                        <strong class="text-white">${booking.customerName}</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Số điện thoại liên hệ</span>
                        <strong class="text-white">${booking.customerPhone}</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Email nhận thông báo</span>
                        <strong class="text-white">${booking.customerEmail}</strong>
                    </div>
                    <c:if test="${not empty booking.idCard}">
                        <div class="info-kv">
                            <span class="text-secondary">Số CCCD / GPLX đối chiếu</span>
                            <strong class="text-gold font-monospace">${booking.idCard}</strong>
                        </div>
                    </c:if>
                </section>

                <!-- ========== HỢP ĐỒNG PHÁP LÝ CHO THUÊ XE (ĐIỆN TỬ & BẢN GIẤY) ========== -->
                <section class="lx-panel mt-4" id="contractSection" style="border: 1px solid rgba(201,169,110,0.45);">
                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                        <h3 class="lx-panel-title mb-0">
                            <i class="bi bi-file-earmark-medical text-gold me-2"></i>Hợp Đồng Pháp Lý Cho Thuê Xe
                        </h3>
                        <c:choose>
                            <c:when test="${booking.contractStatus == 'VERIFIED'}">
                                <span class="badge bg-success px-3 py-2"><i class="bi bi-patch-check-fill me-1"></i>Đã Duyệt Hợp Đồng Gốc (Đủ ĐK Giao Xe)</span>
                            </c:when>
                            <c:when test="${booking.contractStatus == 'E_SIGNED'}">
                                <span class="badge bg-info text-dark px-3 py-2"><i class="bi bi-pen-fill me-1"></i>Đã Ký HĐ Điện Tử (Chờ Admin/Staff Duyệt)</span>
                            </c:when>
                            <c:when test="${booking.contractStatus == 'PAPER_SIGNED'}">
                                <span class="badge bg-primary px-3 py-2"><i class="bi bi-file-earmark-text me-1"></i>Đã Nộp HĐ Giấy (Chờ Admin/Staff Duyệt)</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge bg-danger px-3 py-2"><i class="bi bi-exclamation-octagon me-1"></i>Chưa Ký Hợp Đồng (Chưa Đủ ĐK Giao Xe)</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="info-kv">
                        <span class="text-secondary">Mã số Hợp đồng pháp lý</span>
                        <strong class="text-gold font-monospace">${booking.contractCode}</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Biển số &amp; Mã khung VIN định danh xe</span>
                        <strong class="text-white font-monospace">30K-888.0${booking.carId} · VIN: LUXE2026CAR00${booking.carId}</strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Chữ ký / Xác nhận pháp lý</span>
                        <strong class="text-white">
                            <c:choose>
                                <c:when test="${not empty booking.contractSignedBy}">${booking.contractSignedBy}</c:when>
                                <c:otherwise><span class="text-warning">Chưa có chữ ký xác nhận</span></c:otherwise>
                            </c:choose>
                        </strong>
                    </div>
                    <c:if test="${not empty booking.contractSignedAt}">
                        <div class="info-kv">
                            <span class="text-secondary">Thời điểm ký / duyệt Hợp đồng</span>
                            <strong class="text-white"><fmt:formatDate value="${booking.contractSignedAt}" pattern="dd/MM/yyyy HH:mm"/></strong>
                        </div>
                    </c:if>

                    <div class="mt-3 mb-3">
                        <button type="button" class="btn-lx btn-lx-gold w-100 justify-content-center" data-bs-toggle="modal" data-bs-target="#legalContractModal">
                            <i class="bi bi-file-earmark-pdf-fill me-2"></i>Xem &amp; In Toàn Văn Hợp Đồng Thuê Xe (Bản Pháp Lý A4)
                        </button>
                    </div>

                    <!-- Form Ký Hợp Đồng Điện Tử / Nộp Hợp Đồng Giấy (Nếu chưa được Admin/Staff chốt VERIFIED và đơn chưa hủy) -->
                    <c:if test="${booking.contractStatus != 'VERIFIED' && booking.status != 5}">
                        <div class="p-3 rounded-3 mt-3" style="background: rgba(255,255,255,0.03); border: 1px dashed rgba(201,169,110,0.4);">
                            <h6 class="text-gold mb-2"><i class="bi bi-vector-pen me-1"></i>Ký Xác Nhận Hợp Đồng Điện Tử Hoặc Cập Nhật Hợp Đồng Giấy</h6>
                            <p class="small text-secondary mb-3">
                                Để đảm bảo an toàn tài sản xe hạng sang, Quý khách vui lòng ký Hợp đồng điện tử trực tuyến (hoặc xác nhận đã ký Hợp đồng giấy tại Showroom) trước khi nhận bàn giao xe.
                            </p>
                            <form action="${pageContext.request.contextPath}/booking-detail" method="post">
                                <input type="hidden" name="action" value="signContract">
                                <input type="hidden" name="bookingId" value="${booking.id}">
                                <div class="row g-2 mb-2">
                                    <div class="col-md-6">
                                        <label class="small text-secondary mb-1">Hình thức Hợp đồng</label>
                                        <select name="contractType" class="lx-input form-select-sm">
                                            <option value="E_SIGNED">1. Ký Hợp đồng Điện tử (E-Contract trực tuyến)</option>
                                            <option value="PAPER_SIGNED">2. Đã ký Hợp đồng giấy trực tiếp tại Showroom</option>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="small text-secondary mb-1">Số CCCD / GPLX (Bắt buộc đối chiếu)</label>
                                        <input type="text" name="idCard" class="lx-input" required minlength="9" maxlength="20"
                                               value="${not empty booking.idCard ? booking.idCard : ''}"
                                               placeholder="Nhập số CCCD 12 số / GPLX...">
                                    </div>
                                </div>
                                <div class="mb-2">
                                    <label class="small text-secondary mb-1">Họ và tên chữ ký số (Hoặc số biên bản giấy)</label>
                                    <input type="text" name="signatureName" class="lx-input" required minlength="2"
                                           value="${booking.customerName}"
                                           placeholder="Nhập đầy đủ Họ và tên người ký hợp đồng...">
                                </div>
                                <div class="form-check my-2">
                                    <input class="form-check-input" type="checkbox" name="agreeContract" value="true" id="agreeContractCheck" required checked>
                                    <label class="form-check-label small text-secondary" for="agreeContractCheck">
                                        Tôi xác nhận đã đọc toàn văn <strong>Hợp đồng thuê xe #${booking.contractCode}</strong>, cam kết chịu hoàn toàn trách nhiệm pháp lý và bồi thường theo hợp đồng nếu làm hư hỏng hoặc mất tài sản xe.
                                    </label>
                                </div>
                                <button type="submit" class="btn btn-sm btn-warning fw-bold w-100 py-2 mt-1">
                                    <i class="bi bi-pen-fill me-1"></i>Ký Xác Nhận Hợp Đồng &amp; Gửi Lên Hệ Thống
                                </button>
                            </form>
                        </div>
                    </c:if>

                    <!-- Khối dành riêng cho Admin (Role=1) hoặc Staff (Role=2) để Duyệt Hợp Đồng Gốc & Lưu Hồ Sơ -->
                    <c:if test="${(sessionScope.account.role == 1 || sessionScope.account.role == 2) && booking.contractStatus != 'VERIFIED'}">
                        <div class="p-3 rounded-3 mt-3" style="background: rgba(111,175,139,0.1); border: 1px solid rgba(111,175,139,0.5);">
                            <h6 class="text-white mb-2"><i class="bi bi-shield-lock-fill text-success me-1"></i>[Dành cho Admin / Staff] Duyệt Hồ Sơ Hợp Đồng &amp; Mở Khóa Giao Xe</h6>
                            <form action="${pageContext.request.contextPath}/booking-detail" method="post">
                                <input type="hidden" name="action" value="verifyContract">
                                <input type="hidden" name="bookingId" value="${booking.id}">
                                <div class="mb-2">
                                    <input type="text" name="contractNote" class="lx-input"
                                           placeholder="Ghi chú kiểm tra (VD: Đã thu bản cứng HĐ giấy + Đối chiếu CCCD & GPLX gốc)...">
                                </div>
                                <button type="submit" class="btn btn-sm btn-success fw-bold w-100 py-2">
                                    <i class="bi bi-check2-all me-1"></i>Xác Nhận Hợp Đồng Hợp Lệ (Cho Phép Bàn Giao Xe)
                                </button>
                            </form>
                        </div>
                    </c:if>
                </section>
            </div>

            <!-- ========== CỘT PHẢI: THÔNG TIN THANH TOÁN & THAO TÁC ========== -->
            <div class="col-lg-5">
                <section class="lx-panel mb-4">
                    <h3 class="lx-panel-title mb-3"><i class="bi bi-credit-card-2-front text-gold me-2"></i>Chi tiết Thanh toán & Đặt cọc</h3>

                    <div class="info-kv">
                        <span class="text-secondary">Phương thức thanh toán</span>
                        <c:choose>
                            <c:when test="${booking.paymentMethod == 'ONLINE'}">
                                <span class="badge bg-warning text-dark"><i class="bi bi-qr-code-scan me-1"></i>Thanh toán Online (QR / Chuyển khoản)</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge bg-secondary text-white"><i class="bi bi-cash-coin me-1"></i>Thanh toán Tiền mặt (Khi nhận xe)</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="info-kv">
                        <span class="text-secondary">Trạng thái thanh toán</span>
                        <c:choose>
                            <c:when test="${booking.paymentStatus == 'PAID'}">
                                <span class="badge bg-success"><i class="bi bi-check-circle-fill me-1"></i>Đã thanh toán đủ 100%</span>
                            </c:when>
                            <c:when test="${booking.paymentStatus == 'DEPOSIT_PAID'}">
                                <span class="badge bg-info text-dark"><i class="bi bi-shield-check me-1"></i>Đã đặt cọc 30% Online</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge bg-warning text-dark"><i class="bi bi-hourglass-split me-1"></i>Chưa thanh toán (Thanh toán khi nhận xe)</span>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <c:if test="${not empty booking.transactionCode}">
                        <div class="info-kv">
                            <span class="text-secondary">Mã giao dịch chuyển khoản</span>
                            <strong class="text-gold font-monospace">${booking.transactionCode}</strong>
                        </div>
                    </c:if>

                    <hr class="lx-divider my-3">

                    <div class="info-kv">
                        <span class="text-secondary">Tiền thuê xe (${rentalDays} ngày × <lx:price amount="${booking.carPricePerDay}"/>)</span>
                        <strong class="text-white"><lx:price amount="${baseRent}"/></strong>
                    </div>
                    <div class="info-kv">
                        <span class="text-secondary">Phụ phí dịch vụ đi kèm</span>
                        <strong class="text-white"><lx:price amount="${extraFee}"/></strong>
                    </div>
                    <div class="lx-summary-total mt-3">
                        <span>Tổng cộng hợp đồng</span>
                        <strong><lx:price amount="${booking.totalAmount}"/></strong>
                    </div>
                    <div class="info-kv mt-2">
                        <span class="text-gold">Mức đặt cọc tiêu chuẩn (30%)</span>
                        <strong class="text-gold"><lx:price amount="${booking.depositAmount}"/></strong>
                    </div>

                    <!-- Nút hành động tùy theo trạng thái thanh toán & đơn hàng -->
                    <div class="d-grid gap-2 mt-4">
                        <c:if test="${booking.paymentStatus == 'UNPAID' && booking.status == 1}">
                            <a href="payment?bookingId=${booking.id}" class="btn-lx btn-lx-gold text-center">
                                <i class="bi bi-qr-code-scan me-2"></i>
                                <c:choose>
                                    <c:when test="${booking.paymentMethod == 'ONLINE'}">Mở Mã QR Chuyển Khoản & Thanh Toán Ngay</c:when>
                                    <c:otherwise>Chuyển sang Thanh Toán Online (Mã QR)</c:otherwise>
                                </c:choose>
                            </a>
                        </c:if>

                        <c:if test="${booking.status == 1}">
                            <form action="${pageContext.request.contextPath}/booking-detail" method="post" onsubmit="return confirm('Bạn có chắc chắn muốn hủy đơn đặt xe #BK-${booking.id} không?');">
                                <input type="hidden" name="action" value="cancel">
                                <input type="hidden" name="bookingId" value="${booking.id}">
                                <button type="submit" class="btn btn-outline-danger w-100 py-2 rounded-3">
                                    <i class="bi bi-x-circle me-1"></i> Hủy đơn đặt xe này
                                </button>
                            </form>
                        </c:if>

                        <a href="profile?tab=bookings" class="btn-lx btn-lx-outline text-center">
                            <i class="bi bi-arrow-left me-1"></i> Quay lại Lịch sử đặt xe của tôi
                        </a>
                    </div>
                </section>

                <!-- Hỗ trợ Concierge -->
                <div class="lx-panel d-flex align-items-center gap-3">
                    <div class="lx-feature-icon mb-0" style="width:50px;height:50px;font-size:20px;"><i class="bi bi-headset"></i></div>
                    <div>
                        <div class="small text-secondary">Tổng đài hỗ trợ Hợp đồng & Thanh toán 24/7</div>
                        <strong class="text-gold fs-5">0339683459</strong>
                    </div>
                </div>
            </div>
        </div>

    </div>
</main>

<!-- ========== MODAL VĂN BẢN HỢP ĐỒNG PHÁP LÝ CHO THUÊ XE HẠNG SANG (CHUẨN IN A4) ========== -->
<div class="modal fade" id="legalContractModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-scrollable">
        <div class="modal-content" style="background:#ffffff; color:#0f172a; border-radius:12px;">
            <div class="modal-header border-bottom" style="background:#0f172a; color:#ffffff;">
                <h5 class="modal-title fw-bold">
                    <i class="bi bi-file-earmark-medical text-warning me-2"></i>VĂN BẢN HỢP ĐỒNG CHO THUÊ XE Ô TÔ HẠNG SANG – SỐ: ${booking.contractCode}
                </h5>
                <div class="d-flex align-items-center gap-2">
                    <button type="button" class="btn btn-sm btn-warning fw-bold" onclick="window.print()">
                        <i class="bi bi-printer-fill me-1"></i>In Hợp Đồng Giấy (A4)
                    </button>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
            </div>
            <div class="modal-body p-4 p-md-5" style="font-family:'Times New Roman', Times, serif; font-size:16px; line-height:1.65; color:#111827;">
                <div class="text-center mb-4">
                    <div class="fw-bold fs-5 text-uppercase">CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM</div>
                    <div class="fw-bold text-decoration-underline mb-3">Độc lập – Tự do – Hạnh phúc</div>
                    <h3 class="fw-bold text-uppercase mt-3 mb-1" style="color:#0f172a;">HỢP ĐỒNG CHO THUÊ XE Ô TÔ HẠNG SANG</h3>
                    <div class="fst-italic">Số Hợp đồng: <strong>${booking.contractCode}</strong> (Mã đơn: <strong>#BK-${booking.id}</strong>)</div>
                </div>

                <p class="fst-italic mb-3">
                    - Căn cứ Bộ luật Dân sự số 91/2015/QH13 và Luật Thương mại số 36/2005/QH11 của Quốc hội nước CHXHCN Việt Nam;<br>
                    - Căn cứ Luật Giao dịch điện tử và nhu cầu thuê phương tiện di chuyển hạng sang của hai bên.<br>
                    Hôm nay, ngày <strong><fmt:formatDate value="${booking.createdAt}" pattern="dd/MM/yyyy"/></strong>, tại Showroom LUXE DRIVE, chúng tôi gồm có:
                </p>

                <div class="p-3 mb-3 rounded" style="background:#f8fafc; border:1px solid #cbd5e1;">
                    <div class="fw-bold text-uppercase mb-1">BÊN A (BÊN CHO THUÊ XE): CÔNG TY CỔ PHẦN DỊCH VỤ SIÊU XE LUXE DRIVE</div>
                    <div>- Đại diện pháp luật: <strong>Ông Phạm Xuân Trường</strong> &nbsp;|&nbsp; Chức vụ: Giám đốc Điều hành</div>
                    <div>- Trụ sở Showroom: Số 36 Tràng Tiền, Quận Hoàn Kiếm, TP. Hà Nội</div>
                    <div>- Hotline Pháp chế &amp; Điều hành 24/7: <strong>0339683459</strong> &nbsp;|&nbsp; Email: <strong>xutru.nm21305@gmail.com</strong></div>
                </div>

                <div class="p-3 mb-3 rounded" style="background:#f8fafc; border:1px solid #cbd5e1;">
                    <div class="fw-bold text-uppercase mb-1">BÊN B (BÊN THUÊ XE – KHÁCH HÀNG):</div>
                    <div>- Họ và tên người thuê: <strong>${booking.customerName}</strong> &nbsp;|&nbsp; Mã định danh KH: <strong>LUXE-${booking.accountId}</strong></div>
                    <div>- Số CCCD / Hộ chiếu / GPLX đối chiếu: <strong>${not empty booking.idCard ? booking.idCard : 'Đối chiếu bản gốc tại Showroom'}</strong></div>
                    <div>- Số điện thoại liên hệ: <strong>${booking.customerPhone}</strong> &nbsp;|&nbsp; Email: <strong>${booking.customerEmail}</strong></div>
                </div>

                <h6 class="fw-bold text-uppercase mt-3">ĐIỀU 1: ĐỐI TƯỢNG HỢP ĐỒNG &amp; ĐỊNH DANH TÀI SẢN XE</h6>
                <p class="mb-2">Bên A đồng ý cho Bên B thuê phương tiện cơ giới hạng sang thuộc quyền sở hữu hợp pháp của Bên A với mã định danh độc nhất như sau:</p>
                <ul>
                    <li>Mẫu xe &amp; Hãng sản xuất: <strong>${booking.carName} (${booking.carBrandName} – Phân khúc ${booking.carCategory})</strong></li>
                    <li>Mã định danh phương tiện (Car ID): <strong>#CAR-0${booking.carId}</strong> &nbsp;|&nbsp; Biển kiểm soát: <strong>30K-888.0${booking.carId}</strong> &nbsp;|&nbsp; Số khung (VIN): <strong>LUXE2026CAR00${booking.carId}</strong></li>
                    <li>Tùy chọn màu sơn &amp; Dịch vụ đi kèm: <strong>${not empty booking.extras ? booking.extras : 'Gói tiêu chuẩn hãng'}</strong></li>
                    <li>Trang bị an ninh trên xe: Hệ thống định vị vệ tinh <strong>GPS Thời gian thực 24/7</strong>, Camera hành trình kép và Bảo hiểm thân vỏ tiêu chuẩn hãng.</li>
                </ul>

                <h6 class="fw-bold text-uppercase mt-3">ĐIỀU 2: THỜI HẠN THUÊ, ĐỊA ĐIỂM GIAO NHẬN &amp; GIÁ TRỊ THANH TOÁN</h6>
                <ul>
                    <li>Thời gian nhận xe: <strong>08:00 ngày <fmt:formatDate value="${booking.startDate}" pattern="dd/MM/yyyy"/></strong> tại <strong>${booking.pickupLocation}</strong></li>
                    <li>Thời gian trả xe: <strong>20:00 ngày <fmt:formatDate value="${booking.endDate}" pattern="dd/MM/yyyy"/></strong> tại <strong>${booking.returnLocation}</strong> (Tổng cộng: <strong>${rentalDays} ngày</strong>)</li>
                    <li>Tổng giá trị hợp đồng: <strong><lx:price amount="${booking.totalAmount}"/></strong> (Khoản đặt cọc 30%: <strong><lx:price amount="${booking.depositAmount}"/></strong>)</li>
                    <li>Phương thức thanh toán: <strong>${booking.paymentMethod}</strong> – Trạng thái: <strong>${booking.paymentStatus}</strong></li>
                </ul>

                <h6 class="fw-bold text-uppercase mt-3">ĐIỀU 3: CAM KẾT AN NINH, XỬ LÝ VI PHẠM &amp; TRÁCH NHIỆM KHI HƯ HỎNG / MẤT XE</h6>
                <ol>
                    <li>Bên B cam kết sử dụng xe đúng mục đích, không cầm cố, thế chấp, cho thuê lại hoặc can thiệp vào thiết bị định vị GPS gắn trên xe <strong>#CAR-0${booking.carId} (30K-888.0${booking.carId})</strong>.</li>
                    <li><strong>Quy trình xử lý khi mất xe hoặc quá hạn không liên lạc:</strong> Trường hợp xe mất tín hiệu GPS bất thường hoặc quá hạn trả xe quá 06 giờ mà không gia hạn, Bên A có quyền kích hoạt khóa động cơ từ xa qua GPS, trích xuất hồ sơ định danh điện tử (CCCD/GPLX: <strong>${not empty booking.idCard ? booking.idCard : 'Đã lưu'}</strong>) và chuyển hồ sơ cho Cơ quan Cảnh sát Điều tra theo Điều 174/175 Bộ luật Hình sự.</li>
                    <li>Bên B chịu trách nhiệm bồi thường 100% giá trị thiệt hại thực tế đối với các hư hỏng, mất mát phụ tùng hoặc tổn thất nằm ngoài phạm vi bảo hiểm.</li>
                </ol>

                <div class="row text-center mt-5 pt-3 border-top">
                    <div class="col-6">
                        <div class="fw-bold text-uppercase">ĐẠI DIỆN BÊN A (LUXE DRIVE)</div>
                        <div class="small text-secondary mb-2">(Ký, ghi rõ họ tên &amp; đóng dấu xác thực)</div>
                        <div class="py-2 px-3 d-inline-block rounded" style="border:2px solid #b45309; color:#b45309; font-weight:bold;">
                            ĐÃ KÝ SỐ &amp; ĐÓNG DẤU<br>CÔNG TY CP LUXE DRIVE<br>Giám đốc: Phạm Xuân Trường
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="fw-bold text-uppercase">ĐẠI DIỆN BÊN B (KHÁCH THUÊ XE)</div>
                        <div class="small text-secondary mb-2">(Chữ ký điện tử hoặc chữ ký tươi trên bản giấy)</div>
                        <c:choose>
                            <c:when test="${booking.contractStatus != 'UNSIGNED'}">
                                <div class="py-2 px-3 d-inline-block rounded" style="border:2px solid #15803d; color:#15803d; font-weight:bold;">
                                    ĐÃ KÝ XÁC NHẬN HỢP ĐỒNG<br>
                                    ${not empty booking.contractSignedBy ? booking.contractSignedBy : booking.customerName}<br>
                                     Mã HĐ: ${booking.contractCode}
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="py-3 px-4 d-inline-block rounded text-danger" style="border:2px dashed #dc2626;">
                                    (Chưa ký – Vui lòng ký xác nhận ở khung Hợp đồng)
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
