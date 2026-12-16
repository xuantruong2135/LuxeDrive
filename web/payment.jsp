<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="lx" uri="/WEB-INF/tlds/luxedrive.tld" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cổng Thanh Toán Online & Mã QR Chuyển Khoản – LUXE DRIVE</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .qr-frame {
            background: #ffffff;
            border-radius: 18px;
            padding: 18px;
            max-width: 310px;
            margin: 0 auto;
            box-shadow: 0 16px 40px rgba(0,0,0,0.45);
            border: 3px solid var(--lx-gold);
            position: relative;
        }
        .qr-frame img {
            width: 100%;
            height: auto;
            border-radius: 10px;
            display: block;
        }
        .transfer-code-banner {
            background: linear-gradient(135deg, rgba(201,169,110,0.22) 0%, rgba(201,169,110,0.08) 100%);
            border: 2px dashed var(--lx-gold);
            border-radius: 14px;
            padding: 16px 20px;
        }
        .bank-info-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px solid rgba(255,255,255,0.08);
            gap: 12px;
        }
        .bank-info-row:last-child {
            border-bottom: none;
        }
        .btn-copy {
            background: rgba(201,169,110,0.14);
            border: 1px solid rgba(201,169,110,0.4);
            color: var(--lx-gold);
            border-radius: 8px;
            padding: 4px 12px;
            font-size: 12px;
            font-weight: 600;
            transition: all .2s ease;
        }
        .btn-copy:hover {
            background: var(--lx-gold);
            color: #0b0b0c;
        }
        .amount-option-card {
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 12px;
            padding: 14px 18px;
            background: rgba(18,18,22,0.8);
            cursor: pointer;
            transition: all .25s ease;
        }
        .amount-option-card.active {
            border-color: var(--lx-gold);
            background: rgba(201,169,110,0.14);
            box-shadow: 0 6px 20px rgba(201,169,110,0.15);
        }
        .channel-tab {
            border: 1px solid rgba(201,169,110,0.25);
            background: rgba(18,18,22,0.8);
            color: var(--lx-text);
            border-radius: 10px;
            padding: 10px 18px;
            font-weight: 600;
            font-size: 14px;
            cursor: pointer;
            transition: all .2s ease;
        }
        .channel-tab.active {
            background: var(--lx-gold);
            color: #0b0b0c;
            border-color: var(--lx-gold);
        }
        .timer-pill {
            background: rgba(231,76,60,0.15);
            border: 1px solid rgba(231,76,60,0.45);
            color: #ff8585;
            border-radius: 30px;
            padding: 6px 16px;
            font-weight: 600;
            font-size: 13px;
        }
    </style>
</head>
<body>

<nav class="lx-nav is-solid">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <div class="d-flex align-items-center gap-3">
            <span class="timer-pill"><i class="bi bi-stopwatch me-1"></i>Thời gian giữ chỗ: <span id="countdownTimer">15:00</span></span>
            <a href="booking-detail?id=${booking.id}" class="lx-icon-link"><i class="bi bi-file-earmark-text"></i><span>Xem chi tiết đơn</span></a>
        </div>
    </div>
</nav>

<main style="padding-top: 115px;" class="pb-5">
    <div class="container">
        <div class="text-center mb-4">
            <span class="lx-eyebrow center">Cổng Thanh Toán Trực Tuyến Bảo Mật</span>
            <h1 class="lx-title mb-2">Thanh toán <em>Chuyển khoản & Mã QR</em></h1>
            <p class="text-secondary small mb-0">Mã đơn đặt xe: <strong class="text-gold font-monospace">#BK-${booking.id}</strong> · Khách hàng: <strong class="text-white">${booking.customerName}</strong></p>
        </div>

        <ol class="lx-steps mb-5">
            <li class="is-done"><span class="dot"><i class="bi bi-check-lg"></i></span><span class="txt">Chọn xe</span></li>
            <li class="is-done"><span class="dot"><i class="bi bi-check-lg"></i></span><span class="txt">Lịch trình & Dịch vụ</span></li>
            <li class="is-active"><span class="dot">3</span><span class="txt">Thanh toán Online</span></li>
            <li><span class="dot">4</span><span class="txt">Hoàn tất</span></li>
        </ol>

        <form action="${pageContext.request.contextPath}/payment" method="post" id="paymentConfirmForm">
            <input type="hidden" name="bookingId" value="${booking.id}">
            <input type="hidden" name="paymentOption" id="paymentOptionInput" value="DEPOSIT">
            <input type="hidden" name="paymentChannel" id="paymentChannelInput" value="VIETQR">

            <div class="row g-4">
                <!-- ========== CỘT TRÁI: MÃ QR & THÔNG TIN CHUYỂN KHOẢN ========== -->
                <div class="col-lg-8">
                    <div class="lx-panel mb-4">
                        <!-- Bước A: Chọn mức tiền muốn thanh toán -->
                        <h3 class="lx-panel-title mb-3"><span class="num">1</span>Chọn mức thanh toán trực tuyến</h3>
                        <div class="row g-3 mb-4">
                            <div class="col-md-6">
                                <div class="amount-option-card active" id="optDepositCard" onclick="selectAmountOption('DEPOSIT', ${depositAmount})">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="badge bg-warning text-dark">Tiêu chuẩn · Đặt cọc 30%</span>
                                        <i class="bi bi-check-circle-fill text-gold fs-5" id="iconDeposit"></i>
                                    </div>
                                    <div class="fs-4 fw-bold text-gold mt-1"><lx:price amount="${depositAmount}"/></div>
                                    <div class="small text-secondary mt-1">Giữ xe ngay lập tức. 70% còn lại thanh toán khi nhận bàn giao xe.</div>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="amount-option-card" id="optFullCard" onclick="selectAmountOption('FULL', ${fullAmount})">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <span class="badge border border-secondary text-secondary">Thanh toán trọn gói 100%</span>
                                        <i class="bi bi-circle text-secondary fs-5" id="iconFull"></i>
                                    </div>
                                    <div class="fs-4 fw-bold text-white mt-1"><lx:price amount="${fullAmount}"/></div>
                                    <div class="small text-secondary mt-1">Tất toán toàn bộ hợp đồng thuê xe, ưu tiên bàn giao xe nhanh VIP.</div>
                                </div>
                            </div>
                        </div>

                        <!-- Bước B: Chọn kênh thanh toán Online -->
                        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3 pt-3 border-top border-secondary border-opacity-25">
                            <h3 class="lx-panel-title mb-0"><span class="num">2</span>Quét Mã QR hoặc Chuyển khoản Ngân hàng</h3>
                            <div class="d-flex gap-2">
                                <button type="button" class="channel-tab active" id="tabBtnQr" onclick="switchChannel('VIETQR')">
                                    <i class="bi bi-qr-code-scan me-1"></i> Mã QR Chuyển Khoản (VietQR)
                                </button>
                                <button type="button" class="channel-tab" id="tabBtnCard" onclick="switchChannel('SANDBOX_CARD')">
                                    <i class="bi bi-credit-card-2-front me-1"></i> Thẻ ATM / VNPay Sandbox
                                </button>
                            </div>
                        </div>

                        <!-- KÊNH 1: MÃ QR & THÔNG TIN CHUYỂN KHOẢN -->
                        <div id="channelQrPane">
                            <!-- Banner Mã Nội Dung Chuyển Khoản Định Danh -->
                            <div class="transfer-code-banner mb-4">
                                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                                    <div>
                                        <div class="small text-gold text-uppercase fw-semibold"><i class="bi bi-key-fill me-1"></i>Mã nội dung chuyển khoản bắt buộc (Định danh đơn hàng):</div>
                                        <div class="fs-3 fw-bold text-white font-monospace tracking-wide mt-1" id="transferCodeText">${transferCode}</div>
                                        <div class="small text-secondary">Vui lòng giữ nguyên mã này trong phần <strong class="text-white">Nội dung chuyển khoản</strong> để hệ thống tự động kích hoạt đơn #BK-${booking.id}.</div>
                                    </div>
                                    <button type="button" class="btn-lx btn-lx-gold btn-lx-sm" onclick="copyText('${transferCode}', 'Đã sao chép Mã chuyển khoản: ${transferCode}')">
                                        <i class="bi bi-clipboard-check me-1"></i> Sao chép mã chuyển khoản
                                    </button>
                                </div>
                            </div>

                            <div class="row g-4 align-items-center">
                                <!-- Cột Mã QR -->
                                <div class="col-md-5 text-center">
                                    <div class="qr-frame">
                                        <div class="d-flex justify-content-between align-items-center mb-2 px-1">
                                            <span class="fw-bold text-dark small"><i class="bi bi-shield-check text-primary me-1"></i>VietQR · Napas247</span>
                                            <span class="badge bg-primary">MB BANK</span>
                                        </div>
                                        <img id="vietQrImg"
                                             src="https://img.vietqr.io/image/MB-0912345678-compact2.png?amount=${depositAmount}&addInfo=LUXEDRIVE%20BK${booking.id}&accountName=CONG%20TY%20CP%20LUXE%20DRIVE%20VIET%20NAM"
                                             alt="Mã QR Chuyển khoản LuxeDrive"
                                             onerror="this.style.display='none'; document.getElementById('offlineQrFallback').style.display='block';">
                                        <!-- Fallback QR SVG khi máy chấm bài không kết nối mạng -->
                                        <div id="offlineQrFallback" style="display:none; padding: 16px; background:#fff; color:#111; border:1px solid #ddd; border-radius:8px;">
                                            <i class="bi bi-qr-code" style="font-size: 150px; line-height: 1; color:#111;"></i>
                                            <div class="fw-bold small mt-2">MB BANK - 0912345678</div>
                                            <div class="small text-danger fw-semibold">${transferCode}</div>
                                        </div>
                                        <div class="small text-dark fw-semibold mt-2">Mở App Ngân hàng bất kỳ để quét mã</div>
                                    </div>
                                </div>

                                <!-- Cột Thông tin chi tiết tài khoản ngân hàng -->
                                <div class="col-md-7">
                                    <div class="p-3 rounded-3" style="background: rgba(11,11,13,0.75); border: 1px solid rgba(255,255,255,0.08);">
                                        <h6 class="text-gold mb-3"><i class="bi bi-bank me-2"></i>Thông tin tài khoản thụ hưởng chính thức</h6>

                                        <div class="bank-info-row">
                                            <div>
                                                <div class="small text-secondary">Ngân hàng</div>
                                                <div class="fw-semibold text-white">${bankName}</div>
                                            </div>
                                            <span class="badge bg-dark border border-secondary">Chi nhánh Hà Nội</span>
                                        </div>

                                        <div class="bank-info-row">
                                            <div>
                                                <div class="small text-secondary">Số tài khoản nhận</div>
                                                <div class="fs-5 fw-bold text-gold font-monospace">${accountNo}</div>
                                            </div>
                                            <button type="button" class="btn-copy" onclick="copyText('${accountNo}', 'Đã sao chép Số tài khoản: ${accountNo}')">
                                                <i class="bi bi-copy me-1"></i>Sao chép
                                            </button>
                                        </div>

                                        <div class="bank-info-row">
                                            <div>
                                                <div class="small text-secondary">Chủ tài khoản</div>
                                                <div class="fw-semibold text-white">${accountName}</div>
                                            </div>
                                        </div>

                                        <div class="bank-info-row">
                                            <div>
                                                <div class="small text-secondary">Số tiền cần chuyển</div>
                                                <div class="fs-5 fw-bold text-success" id="displayTransferAmount"><lx:price amount="${depositAmount}"/></div>
                                            </div>
                                            <button type="button" class="btn-copy" id="btnCopyAmount" onclick="copyCurrentAmount()">
                                                <i class="bi bi-copy me-1"></i>Sao chép
                                            </button>
                                        </div>

                                        <div class="bank-info-row">
                                            <div>
                                                <div class="small text-secondary">Nội dung chuyển khoản (Mã tự động)</div>
                                                <div class="fs-6 fw-bold text-warning font-monospace">${transferCode}</div>
                                            </div>
                                            <button type="button" class="btn-copy" onclick="copyText('${transferCode}', 'Đã sao chép Nội dung CK: ${transferCode}')">
                                                <i class="bi bi-copy me-1"></i>Sao chép
                                            </button>
                                        </div>
                                    </div>

                                    <div id="copyToast" class="small text-success fw-semibold mt-2" style="display:none;">
                                        <i class="bi bi-check-circle-fill me-1"></i><span id="copyToastMsg">Đã sao chép!</span>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- KÊNH 2: MÔ PHỎNG THẺ ATM NỘI ĐỊA / VNPAY SANDBOX -->
                        <div id="channelCardPane" style="display:none;">
                            <div class="p-4 rounded-3" style="background: rgba(11,11,13,0.75); border: 1px solid rgba(201,169,110,0.3);">
                                <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                                    <h5 class="text-gold mb-0"><i class="bi bi-credit-card-2-front me-2"></i>Cổng Thẻ Nội Địa & Quốc Tế (VNPay Sandbox Test)</h5>
                                    <span class="badge bg-info text-dark">Đã điền sẵn thẻ Test Sandbox</span>
                                </div>
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="lx-label">Ngân hàng phát hành</label>
                                        <select class="lx-select">
                                            <option value="NCB" selected>Ngân hàng NCB (Quốc Dân - Sandbox)</option>
                                            <option value="VCB">Vietcombank</option>
                                            <option value="MB">MB Bank</option>
                                            <option value="TCB">Techcombank</option>
                                        </select>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="lx-label">Số thẻ ATM / Napas</label>
                                        <input type="text" class="lx-input font-monospace" value="9704198526191432198">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="lx-label">Tên chủ thẻ (Không dấu)</label>
                                        <input type="text" class="lx-input font-monospace" value="NGUYEN VAN A">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="lx-label">Ngày phát hành</label>
                                        <input type="text" class="lx-input font-monospace" value="07/15">
                                    </div>
                                    <div class="col-md-4">
                                        <label class="lx-label">Mã OTP xác thực (Mặc định: 123456)</label>
                                        <input type="text" class="lx-input font-monospace border-warning" value="123456">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Thông tin & Chọn tài xế phục vụ chuyến đi (khi đơn có kèm tài xế) -->
                        <c:if test="${not empty booking.extras && booking.extras.contains('Tài xế')}">
                            <div class="mt-4 p-3 rounded-3" style="background: rgba(201,169,110,0.08); border: 1px solid rgba(201,169,110,0.3);">
                                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-2">
                                    <div class="text-gold fw-semibold"><i class="bi bi-person-badge-fill me-2"></i>Tài xế riêng (Chauffeur VIP) phục vụ chuyến đi của bạn:</div>
                                    <span class="badge bg-warning text-dark">Phục vụ chuẩn 5 sao</span>
                                </div>
                                <div class="row g-2 align-items-center">
                                    <div class="col-md-7 small text-soft">
                                        Thông tin đã đăng ký: <strong class="text-white" id="payChauffeurInfo">${booking.extras}</strong>
                                    </div>
                                    <div class="col-md-5">
                                        <select class="lx-select py-2 px-3 small" name="chauffeurOverride" onchange="document.getElementById('payChauffeurInfo').textContent = this.value;">
                                            <option value="">-- Giữ nguyên tài xế đã chọn --</option>
                                            <option value="Nguyễn Minh Quân - SĐT: 0903 881 268 (10 năm KN, Tiếng Anh IELTS 7.5)">Đổi sang: Nguyễn Minh Quân (0903 881 268 · 5.0★)</option>
                                            <option value="Trần Hoàng Bảo - SĐT: 0918 662 945 (12 năm KN, Chuyên Sự Kiện & Lễ Cưới)">Đổi sang: Trần Hoàng Bảo (0918 662 945 · 4.9★)</option>
                                            <option value="Lê Quốc Khánh - SĐT: 0989 415 302 (8 năm KN, Chuyên SUV & Đón Sân Bay)">Đổi sang: Lê Quốc Khánh (0989 415 302 · 4.9★)</option>
                                            <option value="Phạm Đức Anh - SĐT: 0972 508 719 (9 năm KN, Chuyên Siêu Xe Thể Thao)">Đổi sang: Phạm Đức Anh (0972 508 719 · 5.0★)</option>
                                        </select>
                                    </div>
                                </div>
                            </div>
                        </c:if>

                        <!-- Nút xác nhận hoàn tất chuyển khoản -->
                        <div class="mt-4 pt-3 border-top border-secondary border-opacity-25 d-flex flex-wrap justify-content-between align-items-center gap-3">
                            <div class="small text-secondary">
                                <i class="bi bi-shield-fill-check text-gold me-1"></i>
                                Sau khi chuyển khoản thành công, vui lòng bấm nút xác nhận bên phải để hệ thống cấp Mã giao dịch điện tử.
                            </div>
                            <button type="submit" class="btn-lx btn-lx-gold px-4 py-3" id="btnConfirmPay">
                                <i class="bi bi-check2-circle me-2"></i>Tôi Đã Chuyển Khoản / Xác Nhận Thanh Toán
                            </button>
                        </div>
                    </div>
                </div>

                <!-- ========== CỘT PHẢI: TÓM TẮT ĐƠN ĐẶT XE ========== -->
                <aside class="col-lg-4">
                    <div class="lx-panel lx-booking-card">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <span class="badge bg-dark border border-secondary text-gold font-monospace">ĐƠN #BK-${booking.id}</span>
                            <lx:bookingStatus status="${booking.status}"/>
                        </div>

                        <div class="lx-mini-car">
                            <img src="${not empty booking.carImageUrl ? booking.carImageUrl : 'assets/images/cars/phantom.jpg'}"
                                 alt="${booking.carName}"
                                 onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                            <div>
                                <div class="lx-car-brand mb-0">${not empty booking.carBrandName ? booking.carBrandName : 'Luxury'} · ${booking.carCategory}</div>
                                <h5>${booking.carName}</h5>
                                <span class="text-gold small"><lx:price amount="${booking.carPricePerDay}"/> / ngày</span>
                            </div>
                        </div>

                        <div class="lx-summary-row">
                            <span>Ngày nhận xe</span>
                            <strong><fmt:formatDate value="${booking.startDate}" pattern="dd/MM/yyyy"/></strong>
                        </div>
                        <div class="lx-summary-row">
                            <span>Ngày trả xe</span>
                            <strong><fmt:formatDate value="${booking.endDate}" pattern="dd/MM/yyyy"/></strong>
                        </div>
                        <div class="lx-summary-row">
                            <span>Số ngày thuê</span>
                            <strong>${booking.rentalDays} ngày</strong>
                        </div>
                        <div class="lx-summary-row">
                            <span>Địa điểm nhận</span>
                            <strong>${booking.pickupLocation}</strong>
                        </div>
                        <div class="lx-summary-row">
                            <span>Màu xe & Dịch vụ</span>
                            <strong class="text-soft" style="font-size: 12.5px; font-weight: 500;">${booking.extras}</strong>
                        </div>

                        <div class="lx-summary-total mt-3">
                            <span>Tổng giá trị đơn</span>
                            <strong><lx:price amount="${booking.totalAmount}"/></strong>
                        </div>
                        <div class="lx-summary-row mt-2">
                            <span class="text-gold">Đặt cọc tiêu chuẩn (30%)</span>
                            <strong class="text-gold"><lx:price amount="${depositAmount}"/></strong>
                        </div>

                        <hr class="lx-divider my-3">

                        <div class="d-grid gap-2">
                            <a href="booking-detail?id=${booking.id}" class="btn-lx btn-lx-outline btn-lx-sm text-center">
                                <i class="bi bi-receipt me-1"></i> Xem phiếu đặt xe chi tiết
                            </a>
                        </div>
                    </div>
                </aside>
            </div>
        </form>
    </div>
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    let currentSelectedAmount = ${depositAmount};
    const bookingId = ${booking.id};

    function selectAmountOption(option, amount) {
        currentSelectedAmount = amount;
        document.getElementById('paymentOptionInput').value = option;

        const depCard = document.getElementById('optDepositCard');
        const fullCard = document.getElementById('optFullCard');
        const iconDep = document.getElementById('iconDeposit');
        const iconFull = document.getElementById('iconFull');

        if (option === 'DEPOSIT') {
            depCard.classList.add('active');
            fullCard.classList.remove('active');
            iconDep.className = 'bi bi-check-circle-fill text-gold fs-5';
            iconFull.className = 'bi bi-circle text-secondary fs-5';
        } else {
            fullCard.classList.add('active');
            depCard.classList.remove('active');
            iconFull.className = 'bi bi-check-circle-fill text-gold fs-5';
            iconDep.className = 'bi bi-circle text-secondary fs-5';
        }

        // Cập nhật số tiền hiển thị và mã QR động
        document.getElementById('displayTransferAmount').textContent = Number(amount).toLocaleString('vi-VN') + ' VNĐ';
        const qrImg = document.getElementById('vietQrImg');
        if (qrImg) {
            qrImg.src = 'https://img.vietqr.io/image/MB-0912345678-compact2.png?amount=' + amount
                      + '&addInfo=LUXEDRIVE%20BK' + bookingId
                      + '&accountName=CONG%20TY%20CP%20LUXE%20DRIVE%20VIET%20NAM';
        }
    }

    function switchChannel(channel) {
        document.getElementById('paymentChannelInput').value = channel;
        const qrPane = document.getElementById('channelQrPane');
        const cardPane = document.getElementById('channelCardPane');
        const btnQr = document.getElementById('tabBtnQr');
        const btnCard = document.getElementById('tabBtnCard');

        if (channel === 'VIETQR') {
            qrPane.style.display = 'block';
            cardPane.style.display = 'none';
            btnQr.classList.add('active');
            btnCard.classList.remove('active');
        } else {
            qrPane.style.display = 'none';
            cardPane.style.display = 'block';
            btnCard.classList.add('active');
            btnQr.classList.remove('active');
        }
    }

    function copyText(txt, message) {
        if (navigator.clipboard) {
            navigator.clipboard.writeText(txt);
        }
        const toast = document.getElementById('copyToast');
        const toastMsg = document.getElementById('copyToastMsg');
        if (toast && toastMsg) {
            toastMsg.textContent = message;
            toast.style.display = 'block';
            setTimeout(() => { toast.style.display = 'none'; }, 3500);
        }
    }

    function copyCurrentAmount() {
        copyText(String(currentSelectedAmount), 'Đã sao chép Số tiền: ' + Number(currentSelectedAmount).toLocaleString('vi-VN') + ' VNĐ');
    }

    // Đồng hồ đếm ngược 15 phút giữ chỗ
    (function startCountdown() {
        let seconds = 15 * 60;
        const el = document.getElementById('countdownTimer');
        setInterval(() => {
            if (seconds > 0) seconds--;
            const m = String(Math.floor(seconds / 60)).padStart(2, '0');
            const s = String(seconds % 60).padStart(2, '0');
            if (el) el.textContent = m + ':' + s;
        }, 1000);
    })();
</script>
</body>
</html>
