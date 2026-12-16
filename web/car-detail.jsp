<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="lx" uri="/WEB-INF/tlds/luxedrive.tld" %>
<%@ page import="model.Account" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Car" %>
<%@ page import="model.Review" %>
<%@ page import="dal.CarDAO" %>
<%@ page import="dal.ReviewDAO" %>
<%
    Car car = (Car) request.getAttribute("car");
    if (car == null) {
        CarDAO cDao = new CarDAO();
        car = cDao.getCarById(1);
        if (car == null) {
            List<Car> all = cDao.getAllCars();
            if (all != null && !all.isEmpty()) car = all.get(0);
        }
    }
    int cId = (car != null) ? car.getId() : 1;
    @SuppressWarnings("unchecked")
    List<Car> relatedCars = (List<Car>) request.getAttribute("relatedCars");
    if (relatedCars == null && car != null) {
        relatedCars = new CarDAO().getRelatedCars(cId, 3);
    }
    @SuppressWarnings("unchecked")
    List<Review> reviews = (List<Review>) request.getAttribute("reviews");
    if (reviews == null) {
        ReviewDAO rDao = new ReviewDAO();
        reviews = rDao.getReviewsByCarId(cId);
        request.setAttribute("reviews", reviews);
        request.setAttribute("avgRating", rDao.getAverageRating(cId));
        request.setAttribute("reviewCount", rDao.countReviewsByCarId(cId));
    }
    NumberFormat currencyFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
    Account currentUser = (Account) session.getAttribute("account");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= car != null ? car.getName() : "Chi tiết xe" %> – LUXE DRIVE</title>
    <meta name="description" content="Xem chi tiết hình ảnh, mô tả, bảng giá thuê theo ngày và đánh giá khách hàng tại LUXE DRIVE.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
</head>
<body>

<nav class="lx-nav is-solid" id="mainNav">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <ul class="navbar-nav flex-row d-none d-lg-flex">
            <li class="nav-item"><a class="nav-link" href="home">Trang chủ</a></li>
            <li class="nav-item"><a class="nav-link active" href="cars">Bộ sưu tập</a></li>
            <li class="nav-item"><a class="nav-link" href="compare?car1=<%= cId %>">So sánh xe</a></li>
            <li class="nav-item"><a class="nav-link" href="home#services">Dịch vụ</a></li>
            <li class="nav-item"><a class="nav-link" href="home#contact">Liên hệ</a></li>
        </ul>
        <div class="lx-nav-actions">
            <% if (currentUser == null) { %>
                <a href="login" class="lx-icon-link d-none d-md-inline-flex" id="navLogin"><i class="bi bi-person"></i><span>Đăng nhập</span></a>
                <a href="register" class="btn-lx btn-lx-outline btn-lx-sm d-none d-sm-inline-flex">Đăng ký</a>
            <% } else { %>
                <% if (currentUser.getRole() == 1) { %>
                    <a href="admin-dashboard" class="btn-lx btn-lx-gold btn-lx-sm d-none d-sm-inline-flex"><i class="bi bi-shield-lock me-1"></i>Trang Quản Trị</a>
                <% } else if (currentUser.getRole() == 2) { %>
                    <a href="staff-dashboard" class="btn-lx btn-lx-gold btn-lx-sm d-none d-sm-inline-flex"><i class="bi bi-briefcase me-1"></i>Staff Portal</a>
                <% } %>
                <a href="profile" class="lx-icon-link text-gold d-none d-md-inline-flex align-items-center gap-1" title="Hồ sơ cá nhân & GPLX"><i class="bi bi-person-circle"></i><span><%= currentUser.getFullname() %></span></a>
                <a href="logout" class="lx-icon-link text-danger d-none d-md-inline-flex" title="Đăng xuất"><i class="bi bi-box-arrow-right"></i><span>Thoát</span></a>
            <% } %>
            <a href="cars" class="btn-lx btn-lx-gold btn-lx-sm d-none d-sm-inline-flex" id="navBookNow">Đặt xe ngay</a>
            <button class="lx-toggler d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#mobileMenu" aria-label="Mở menu"><i class="bi bi-list"></i></button>
        </div>
    </div>
</nav>

<main style="padding-top: 110px;">
    <div class="container">
        <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
            <ol class="lx-breadcrumb mb-0">
                <li><a href="home">Trang chủ</a></li>
                <li><a href="cars">Bộ sưu tập</a></li>
                <li><%= car != null ? car.getName() : "Chi tiết xe" %></li>
            </ol>
            <a href="compare?car1=<%= cId %>" class="btn-lx btn-lx-outline btn-lx-sm">
                <i class="bi bi-arrow-left-right me-1"></i> So sánh mẫu xe này với xe khác
            </a>
        </div>

        <div class="row g-5">
            <!-- ========== LEFT: Gallery + info ========== -->
            <div class="col-lg-8">
                <%
                    String mainCarImg = (car != null && car.getImageUrl() != null) ? car.getImageUrl().trim() : "assets/images/cars/phantom.jpg";
                    String baseCarImg = mainCarImg.endsWith(".jpg") ? mainCarImg.substring(0, mainCarImg.length() - 4) : mainCarImg;
                    String img1 = baseCarImg + ".jpg?v=6";
                    String img2 = baseCarImg + "_2.jpg?v=6";
                    String img3 = baseCarImg + "_3.jpg?v=6";
                    String img4 = baseCarImg + "_4.jpg?v=6";
                %>
                <div class="lx-gallery-main lx-fade-up">
                    <img src="<%= img1 %>" alt="<%= car != null ? car.getName() : "" %>" id="galleryMain" onerror="this.onerror=null;this.src='<%= mainCarImg %>';">
                    <span class="lx-car-tag">Signature Collection</span>
                    <div class="lx-gallery-badge-right" id="galleryColorBadge">
                        <span class="color-dot" id="galleryColorDot" style="background: linear-gradient(135deg, #E6CF9F, #9E804A);"></span>
                        <span id="galleryColorLabel">Màu xe: Nguyên Bản Hãng · Ngoại thất góc trước</span>
                    </div>
                </div>
                <!-- 4 hình ảnh thực tế khác nhau của CÙNG MỘT MẪU XE đang xem -->
                <div class="lx-thumbs lx-fade-up d1" id="sameCarThumbs">
                    <button type="button" class="lx-thumb is-active" data-src="<%= img1 %>" data-view="Ngoại thất góc trước" onclick="switchCarView(this)">
                        <img src="<%= img1 %>" alt="Ngoại thất góc trước" class="same-car-thumb-img" onerror="this.onerror=null;this.src='<%= mainCarImg %>';">
                        <span class="thumb-label">1. Ngoại thất trước</span>
                    </button>
                    <button type="button" class="lx-thumb" data-src="<%= img2 %>" data-view="Góc ngang & Thân xe" onclick="switchCarView(this)">
                        <img src="<%= img2 %>" alt="Góc ngang & Thân xe" class="same-car-thumb-img" onerror="this.onerror=null;this.src='<%= mainCarImg %>';">
                        <span class="thumb-label">2. Góc ngang & Thân</span>
                    </button>
                    <button type="button" class="lx-thumb" data-src="<%= img3 %>" data-view="Góc đuôi & Mâm thể thao" onclick="switchCarView(this)">
                        <img src="<%= img3 %>" alt="Góc đuôi & Mâm thể thao" class="same-car-thumb-img" onerror="this.onerror=null;this.src='<%= mainCarImg %>';">
                        <span class="thumb-label">3. Góc đuôi & Mâm</span>
                    </button>
                    <button type="button" class="lx-thumb" data-src="<%= img4 %>" data-view="Chi tiết & Khoang xe" onclick="switchCarView(this)">
                        <img src="<%= img4 %>" alt="Chi tiết & Khoang xe" class="same-car-thumb-img" onerror="this.onerror=null;this.src='<%= mainCarImg %>';">
                        <span class="thumb-label">4. Chi tiết & Cabin</span>
                    </button>
                </div>

                <!-- Bộ chọn Màu Ngoại Thất Xe (Bespoke Car Color Selector) -->
                <div class="lx-color-panel lx-fade-up d2">
                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                        <div class="small fw-semibold text-gold text-uppercase" style="letter-spacing: 0.08em;">
                            <i class="bi bi-palette-fill me-1"></i> Tùy Chọn Màu Sơn Ngoại Thất Xe (<%= car != null ? car.getName() : "Bespoke" %>):
                        </div>
                        <span class="badge bg-dark border border-secondary text-soft" id="activeColorTag">Màu Nguyên Bản (Tiêu chuẩn hãng)</span>
                    </div>
                    <div class="lx-color-swatches" id="colorSwatchList">
                        <button type="button" class="lx-color-swatch is-active"
                                data-color="Màu Nguyên Bản (Tiêu chuẩn hãng)"
                                data-dot="linear-gradient(135deg, #E6CF9F, #9E804A)"
                                data-filter="none"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: linear-gradient(135deg, #E6CF9F, #9E804A);"></span>
                            <span>Nguyên Bản Hãng</span>
                        </button>
                        <button type="button" class="lx-color-swatch"
                                data-color="Đen Huyền Bí (Obsidian Black)"
                                data-dot="#18181B"
                                data-filter="saturate(0.18) brightness(0.82) contrast(1.22)"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #4a4a52, #0d0d0f);"></span>
                            <span>Đen Obsidian</span>
                        </button>
                        <button type="button" class="lx-color-swatch"
                                data-color="Trắng Ngọc Trai (Alpine Pearl White)"
                                data-dot="#F4F1EA"
                                data-filter="saturate(0.15) brightness(1.16) contrast(1.06)"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #ffffff, #cfd2d6);"></span>
                            <span>Trắng Ngọc Trai</span>
                        </button>
                        <button type="button" class="lx-color-swatch"
                                data-color="Đỏ Thể Thao (Rosso Corsa)"
                                data-dot="#C81D25"
                                data-filter="sepia(0.38) saturate(2.6) hue-rotate(-32deg) brightness(0.96) contrast(1.12)"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #ff4d4d, #8b0000);"></span>
                            <span>Đỏ Thể Thao</span>
                        </button>
                        <button type="button" class="lx-color-swatch"
                                data-color="Xanh Hoàng Gia (Royal Sapphire)"
                                data-dot="#1E56A0"
                                data-filter="sepia(0.32) saturate(2.2) hue-rotate(175deg) brightness(0.96) contrast(1.12)"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #4facfe, #0f3460);"></span>
                            <span>Xanh Hoàng Gia</span>
                        </button>
                        <button type="button" class="lx-color-swatch"
                                data-color="Vàng Champagne (Champagne Gold)"
                                data-dot="#C9A96E"
                                data-filter="sepia(0.55) saturate(1.65) hue-rotate(5deg) brightness(1.02) contrast(1.08)"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #f6d365, #9e804a);"></span>
                            <span>Vàng Champagne</span>
                        </button>
                        <button type="button" class="lx-color-swatch"
                                data-color="Bạc Ánh Kim (Liquid Silver)"
                                data-dot="#A8B0B8"
                                data-filter="grayscale(0.88) brightness(1.08) contrast(1.14)"
                                onclick="applyCarColor(this)">
                            <span class="swatch-circle" style="background: radial-gradient(circle at 30% 30%, #f5f7fa, #7f8c8d);"></span>
                            <span>Bạc Ánh Kim</span>
                        </button>
                    </div>
                </div>

                <!-- Title -->
                <div class="mt-5 reveal">
                    <div class="lx-car-brand"><%= car != null && car.getBrandName() != null ? car.getBrandName() : "Luxury" %> · <%= car != null ? car.getCategory() : "Sedan" %> · 2026</div>
                    <h1 class="lx-title mb-3"><%= car != null ? car.getName() : "Rolls-Royce Phantom VIII" %></h1>
                    <div class="d-flex flex-wrap align-items-center gap-4 text-soft small">
                        <span class="lx-stars mb-0">★★★★★</span>
                        <span><strong>${avgRating != null ? avgRating : 5.0}</strong> (${reviewCount != null ? reviewCount : 0} đánh giá thực tế)</span>
                        <span><i class="bi bi-geo-alt text-gold me-1"></i>Showroom Hà Nội · TP.HCM · Giao Sân bay</span>
                        <% if (car == null || car.getStatus() == 1) { %>
                            <span class="lx-badge lx-badge-completed">Còn trống (Sẵn sàng)</span>
                        <% } else if (car.getStatus() == 2) { %>
                            <span class="lx-badge lx-badge-renting">Đang cho thuê</span>
                        <% } else { %>
                            <span class="lx-badge lx-badge-pending">Đang bảo dưỡng</span>
                        <% } %>
                    </div>
                </div>

                <!-- Specs -->
                <div class="lx-spec-grid mt-5 reveal">
                    <div class="lx-spec"><i class="bi bi-car-front"></i><small>Phân khúc & Chỗ ngồi</small><strong><%= car != null ? car.getCategory() + " · " + car.getSeats() + " chỗ" : "Sedan · 4 chỗ" %></strong></div>
                    <div class="lx-spec"><i class="bi bi-gear-wide-connected"></i><small>Hộp số</small><strong><%= car != null ? car.getTransmission() : "Tự động 8 cấp" %></strong></div>
                    <div class="lx-spec"><i class="bi bi-award"></i><small>Thương hiệu</small><strong><%= car != null && car.getBrandName() != null ? car.getBrandName() : "Bespoke" %></strong></div>
                    <div class="lx-spec"><i class="bi bi-lightning-charge"></i><small>Động cơ</small><strong><%= car != null ? car.getEngine() : "V12 Twin-Turbo" %></strong></div>
                    <div class="lx-spec"><i class="bi bi-fuel-pump"></i><small>Nhiên liệu</small><strong><%= car != null ? car.getFuelType() : "Xăng RON 95-V" %></strong></div>
                    <div class="lx-spec"><i class="bi bi-tools"></i><small>Bảo dưỡng</small><strong>Đạt chuẩn Hãng</strong></div>
                </div>

                <!-- Description -->
                <section class="mt-5 reveal">
                    <h2 class="h3 mb-3">Giới thiệu & Mô tả chi tiết</h2>
                    <p class="text-soft"><%= car != null && car.getDescription() != null ? car.getDescription() : "Biểu tượng tối thượng của sự xa hoa và đẳng cấp thượng lưu." %></p>
                    <p class="text-soft mb-0">Lựa chọn hoàn hảo cho lễ cưới thượng lưu, đón tiếp đối tác nguyên thủ VIP, sự kiện trọng đại hoặc hành trình nghỉ dưỡng riêng tư cùng đội ngũ LUXE DRIVE.</p>
                </section>

                <!-- Bảng giá thuê theo ngày & Tùy chọn dịch vụ (Chức năng #5 & #6) -->
                <section class="mt-5 lx-panel reveal">
                    <h2 class="lx-panel-title"><i class="bi bi-table text-gold me-2"></i>Bảng Giá Thuê Theo Ngày & Dịch Vụ Đi Kèm</h2>
                    <div class="table-responsive">
                        <table class="table table-dark table-bordered align-middle mb-0" style="border-color: rgba(201,169,110,0.25);">
                            <thead>
                                <tr style="background: rgba(201,169,110,0.12); color: var(--lx-gold);">
                                    <th>Gói thuê / Hạng mục</th>
                                    <th>Đơn giá niêm yết</th>
                                    <th>Ghi chú quyền lợi</th>
                                </tr>
                            </thead>
                            <tbody class="small">
                                <tr>
                                    <td><strong>Thuê theo ngày (Tiêu chuẩn 24h)</strong></td>
                                    <td class="text-gold fw-bold"><lx:price amount="<%= car != null ? car.getPricePerDay() : 25000000 %>"/> / ngày</td>
                                    <td>Giới hạn 300km/ngày, đã bao gồm bảo hiểm cơ bản</td>
                                </tr>
                                <tr>
                                    <td><strong>Gói thuê 3 ngày liên tiếp</strong></td>
                                    <td class="text-white fw-semibold"><lx:price amount="<%= car != null ? car.getPricePerDay() * 3 : 75000000 %>"/> / 3 ngày</td>
                                    <td>Miễn phí rửa xe & khử khuẩn nội thất tiêu chuẩn</td>
                                </tr>
                                <tr>
                                    <td><strong>Phụ phí Thuê có tài xế riêng (Chauffeur)</strong></td>
                                    <td class="text-gold">+2.000.000 VNĐ / ngày</td>
                                    <td>Tài xế vest lịch sự, thông thạo tiếng Anh, phục vụ 12h/ngày</td>
                                </tr>
                                <tr>
                                    <td><strong>Gói Bảo hiểm thân vỏ VIP</strong></td>
                                    <td class="text-gold">+1.500.000 VNĐ / ngày</td>
                                    <td>Miễn trừ 100% chi phí đền bù trầy xước thân vỏ</td>
                                </tr>
                                <tr>
                                    <td><strong>Giao & Nhận xe tận nơi / Sân bay</strong></td>
                                    <td class="text-gold">+1.000.000 VNĐ / lượt</td>
                                    <td>Giao xe đúng giờ tại Sân bay Nội Bài, Tân Sơn Nhất hoặc Khách sạn</td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </section>

                <!-- Amenities -->
                <section class="mt-5 lx-panel reveal">
                    <h2 class="lx-panel-title">Tiện nghi nổi bật trên xe</h2>
                    <ul class="lx-amenities">
                        <li><i class="bi bi-stars"></i>Trần sao Starlight Bespoke</li>
                        <li><i class="bi bi-cup-straw"></i>Tủ lạnh mini ướp Champagne</li>
                        <li><i class="bi bi-wifi"></i>Wi-Fi 5G tốc độ cao trên xe</li>
                        <li><i class="bi bi-display"></i>Màn hình giải trí khoang thương gia</li>
                        <li><i class="bi bi-thermometer-sun"></i>Điều hoà độc lập 4 vùng</li>
                        <li><i class="bi bi-music-note-beamed"></i>Âm thanh vòm Bespoke Studio</li>
                        <li><i class="bi bi-umbrella"></i>Ô che mưa tích hợp cánh cửa</li>
                        <li><i class="bi bi-person-badge"></i>Hỗ trợ tài xế riêng Chauffeur</li>
                    </ul>
                </section>

                <!-- Reviews & Comments after trip (Chức năng #14) -->
                <section class="mt-5 lx-panel reveal" id="reviewsSection">
                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                        <h2 class="lx-panel-title mb-0"><i class="bi bi-chat-heart text-gold me-2"></i>Đánh Giá & Bình Luận Sau Chuyến Đi</h2>
                        <span class="badge bg-dark border border-secondary text-gold">${reviewCount} lượt đánh giá</span>
                    </div>

                    <c:if test="${param.reviewMsg == 'Success'}">
                        <div class="alert alert-success py-2 small mb-3" style="background:rgba(111,175,139,0.2);border-color:#6faf8b;color:#9df0be;">
                            <i class="bi bi-check-circle-fill me-1"></i> Cảm ơn bạn đã gửi đánh giá & nhận xét trải nghiệm xe tại LUXE DRIVE!
                        </div>
                    </c:if>
                    <c:if test="${param.reviewMsg == 'EmptyComment'}">
                        <div class="alert alert-warning py-2 small mb-3">
                            <i class="bi bi-exclamation-triangle-fill me-1"></i> Vui lòng nhập nội dung nhận xét trước khi gửi!
                        </div>
                    </c:if>

                    <div class="row g-4 align-items-center pb-3">
                        <div class="col-md-4 text-center">
                            <div class="lx-rating-big">${avgRating != null ? avgRating : 5.0}</div>
                            <div class="lx-stars mt-2 mb-1">★★★★★</div>
                            <small class="text-muted-lx">Trên tổng số ${reviewCount} đánh giá</small>
                        </div>
                        <div class="col-md-8">
                            <!-- Form gửi đánh giá sau chuyến đi -->
                            <c:choose>
                                <c:when test="${not empty sessionScope.account}">
                                    <form action="${pageContext.request.contextPath}/review" method="post" class="p-3 rounded-3" style="background: rgba(11,11,13,0.75); border: 1px solid rgba(201,169,110,0.25);">
                                        <input type="hidden" name="carId" value="<%= cId %>">
                                        <div class="d-flex justify-content-between align-items-center mb-2 flex-wrap gap-2">
                                            <strong class="text-gold small"><i class="bi bi-pencil-square me-1"></i>Viết đánh giá của bạn (${sessionScope.account.fullname})</strong>
                                            <div class="d-flex align-items-center gap-2">
                                                <label class="small text-secondary">Mức chấm điểm:</label>
                                                <select name="rating" class="lx-select py-1 px-2" style="width:auto; font-size:13px;">
                                                    <option value="5" selected>★★★★★ (5 Sao - Tuyệt vời)</option>
                                                    <option value="4">★★★★☆ (4 Sao - Rất tốt)</option>
                                                    <option value="3">★★★☆☆ (3 Sao - Hài lòng)</option>
                                                    <option value="2">★★☆☆☆ (2 Sao - Trung bình)</option>
                                                    <option value="1">★☆☆☆☆ (1 Sao - Cần cải thiện)</option>
                                                </select>
                                            </div>
                                        </div>
                                        <textarea name="comment" class="lx-input mb-2" rows="2" placeholder="Chia sẻ cảm nhận thực tế của bạn về chất lượng xe, độ êm ái và thái độ phục vụ của tài xế..." required></textarea>
                                        <div class="text-end">
                                            <button type="submit" class="btn-lx btn-lx-gold btn-lx-sm">
                                                <i class="bi bi-send me-1"></i> Gửi đánh giá
                                            </button>
                                        </div>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <div class="p-3 rounded-3 text-center" style="background: rgba(11,11,13,0.6); border: 1px dashed rgba(201,169,110,0.3);">
                                        <p class="small text-secondary mb-2">Vui lòng đăng nhập tài khoản để gửi đánh giá và bình luận sau chuyến đi của bạn.</p>
                                        <a href="login" class="btn-lx btn-lx-outline btn-lx-sm"><i class="bi bi-box-arrow-in-right me-1"></i>Đăng nhập để đánh giá</a>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <hr class="lx-divider">

                    <!-- Danh sách đánh giá thực tế từ Database (JSTL c:forEach) -->
                    <c:choose>
                        <c:when test="${not empty reviews}">
                            <c:forEach items="${reviews}" var="r">
                                <div class="lx-review">
                                    <div class="d-flex justify-content-between align-items-start">
                                        <div class="lx-person">
                                            <div class="lx-avatar">${not empty r.customerName ? r.customerName.substring(0, 1).toUpperCase() : 'K'}</div>
                                            <div>
                                                <strong>${r.customerName}</strong>
                                                <span><fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy"/> · Khách hàng đã xác thực</span>
                                            </div>
                                        </div>
                                        <span class="lx-stars mb-0">
                                            <c:forEach begin="1" end="${r.rating}">★</c:forEach><c:forEach begin="${r.rating + 1}" end="5">☆</c:forEach>
                                        </span>
                                    </div>
                                    <p class="mb-0 mt-2">${r.comment}</p>
                                    <c:if test="${not empty r.adminReply}">
                                        <div class="mt-2 p-3 rounded-3 small" style="background: rgba(201,169,110,0.1); border-left: 3px solid var(--lx-gold);">
                                            <strong class="text-gold d-block mb-1"><i class="bi bi-patch-check-fill me-1"></i>Phản hồi chính thức từ LUXE DRIVE Concierge:</strong>
                                            <span class="text-soft">${r.adminReply}</span>
                                        </div>
                                    </c:if>
                                </div>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <p class="text-secondary small text-center py-3 mb-0">Chưa có bình luận nào cho mẫu xe này. Hãy là khách hàng đầu tiên đánh giá!</p>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>

            <!-- ========== RIGHT: Booking widget ========== -->
            <aside class="col-lg-4">
                <div class="lx-booking-card">
                    <form class="lx-panel" action="${pageContext.request.contextPath}/booking" method="get" data-price-calc="<%= car != null ? (long)car.getPricePerDay() : 25000000L %>" id="quickBookForm">
                        <input type="hidden" name="id" value="<%= cId %>">
                        <div class="lx-price mb-3">
                            <small>Giá thuê tiêu chuẩn</small>
                            <strong><%= car != null ? currencyFmt.format(car.getPricePerDay()) : "25.000.000" %> ₫</strong><span> /ngày</span>
                        </div>

                        <div class="mb-3">
                            <label class="lx-label" for="qbCarColor"><i class="bi bi-palette text-gold me-1"></i>Chọn màu ngoại thất xe</label>
                            <select class="lx-select" name="carColor" id="qbCarColor" onchange="selectCarColorByValue(this.value)">
                                <option value="Màu Nguyên Bản (Tiêu chuẩn hãng)">Màu Nguyên Bản (Tiêu chuẩn hãng)</option>
                                <option value="Đen Huyền Bí (Obsidian Black)">Đen Huyền Bí (Obsidian Black)</option>
                                <option value="Trắng Ngọc Trai (Alpine Pearl White)">Trắng Ngọc Trai (Alpine Pearl White)</option>
                                <option value="Đỏ Thể Thao (Rosso Corsa)">Đỏ Thể Thao (Rosso Corsa)</option>
                                <option value="Xanh Hoàng Gia (Royal Sapphire)">Xanh Hoàng Gia (Royal Sapphire)</option>
                                <option value="Vàng Champagne (Champagne Gold)">Vàng Champagne (Champagne Gold)</option>
                                <option value="Bạc Ánh Kim (Liquid Silver)">Bạc Ánh Kim (Liquid Silver)</option>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label class="lx-label" for="qbStart">Ngày bắt đầu nhận xe</label>
                            <input type="date" class="lx-input" name="startDate" id="qbStart" data-date-start="qbEnd">
                        </div>
                        <div class="mb-3">
                            <label class="lx-label" for="qbEnd">Ngày kết thúc trả xe</label>
                            <input type="date" class="lx-input" name="endDate" id="qbEnd">
                        </div>
                        <div class="mb-3">
                            <label class="lx-label" for="qbBranch">Địa điểm nhận xe</label>
                            <select class="lx-select" name="branchId" id="qbBranch">
                                <option value="1">Showroom Hà Nội – 36 Tràng Tiền</option>
                                <option value="2">Showroom TP.HCM – 15 Lê Duẩn, Q.1</option>
                                <option value="3">Giao tại Sân bay / Tận nơi</option>
                            </select>
                        </div>

                        <label class="lx-check mb-2">
                            <input type="checkbox" data-extra="2000000" data-per-day name="driver" value="1" id="qbDriverCheck" checked onchange="document.getElementById('qbChauffeurWrap').style.display = this.checked ? 'block' : 'none';">
                            <span class="box"></span>Kèm tài xế riêng <span class="count text-gold">+2.000.000 ₫/ngày</span>
                        </label>

                        <div id="qbChauffeurWrap" class="mb-3 p-2 rounded-2" style="background: rgba(201,169,110,0.08); border: 1px solid rgba(201,169,110,0.25);">
                            <label class="small text-gold fw-semibold d-block mb-1"><i class="bi bi-person-badge me-1"></i>Chọn tài xế phục vụ (Chauffeur):</label>
                            <select class="lx-select py-2 px-2 small" name="chauffeurId" style="font-size: 13px;">
                                <option value="DRV1">Nguyễn Minh Quân (10 năm KN · Tiếng Anh · 5.0★)</option>
                                <option value="DRV2">Trần Hoàng Bảo (12 năm KN · Sự kiện VIP · 4.9★)</option>
                                <option value="DRV3">Lê Quốc Khánh (8 năm KN · Đón Sân bay · 4.9★)</option>
                                <option value="DRV4">Phạm Đức Anh (9 năm KN · Chuyên Siêu xe · 5.0★)</option>
                            </select>
                        </div>

                        <div class="lx-summary-row"><span>Màu ngoại thất</span><strong id="qbSummaryColor" class="text-gold">Nguyên Bản Hãng</strong></div>
                        <div class="lx-summary-row"><span>Số ngày thuê</span><strong data-out="days">1 ngày</strong></div>
                        <div class="lx-summary-row"><span>Tiền thuê xe</span><strong data-out="rent">—</strong></div>
                        <div class="lx-summary-row"><span>Phụ phí dịch vụ</span><strong data-out="extra">—</strong></div>
                        <div class="lx-summary-total"><span>Tổng cộng tạm tính</span><strong data-out="total">—</strong></div>

                        <% if (car == null || car.getStatus() == 1) { %>
                            <button type="submit" class="btn-lx btn-lx-gold btn-lx-block mt-4" id="quickBookSubmit">
                                <i class="bi bi-calendar2-check me-1"></i> Tiếp tục Đặt xe & Chọn Thanh toán
                            </button>
                        <% } else { %>
                            <button type="button" class="btn-lx btn-lx-outline btn-lx-block mt-4" disabled style="opacity: 0.6; cursor: not-allowed;">
                                <%= car.getStatus() == 2 ? "Xe đang được thuê" : "Xe đang bảo dưỡng" %>
                            </button>
                        <% } %>

                        <a href="compare?car1=<%= cId %>" class="btn-lx btn-lx-outline btn-lx-block mt-2">
                            <i class="bi bi-arrow-left-right me-1"></i> So sánh thông số với xe khác
                        </a>

                        <p class="text-center small text-muted-lx mt-3 mb-0">
                            <i class="bi bi-shield-lock text-gold me-1"></i>Hỗ trợ Thanh toán Tiền mặt & Chuyển khoản Mã QR
                        </p>
                    </form>

                    <div class="lx-panel mt-3 py-3 px-4 d-flex align-items-center justify-content-between gap-3">
                        <div class="d-flex align-items-center gap-3">
                            <div class="lx-feature-icon mb-0" style="width:46px;height:46px;font-size:18px;"><i class="bi bi-headset"></i></div>
                            <div>
                                <div class="small text-muted-lx">Hotline tư vấn riêng 24/7</div>
                                <a href="tel:0339683459" class="fw-bold fs-5 text-gold">0339 683 459</a>
                            </div>
                        </div>
                        <a href="mailto:xutru.nm21305@gmail.com" class="btn-lx btn-lx-outline btn-lx-sm" title="Gửi email"><i class="bi bi-envelope"></i></a>
                    </div>
                </div>
            </aside>
        </div>
    </div>

    <!-- Similar cars -->
    <section class="lx-section">
        <div class="container">
            <div class="lx-section-head reveal">
                <span class="lx-eyebrow">Có thể bạn quan tâm</span>
                <h2 class="lx-title mb-0">Xe <em>tương tự</em></h2>
            </div>
            <div class="row g-4">
                <% if (relatedCars != null && !relatedCars.isEmpty()) {
                    for (Car rCar : relatedCars) { %>
                <div class="col-md-6 col-lg-4 reveal">
                    <article class="lx-car-card">
                        <div class="lx-car-media">
                            <a href="car-detail?id=<%= rCar.getId() %>">
                                <img src="<%= rCar.getImageUrl() %>?v=6" alt="<%= rCar.getName() %>" loading="lazy" onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                            </a>
                        </div>
                        <div class="lx-car-body">
                            <div class="lx-car-brand"><%= rCar.getBrandName() != null ? rCar.getBrandName() : "Luxury" %></div>
                            <h3 class="lx-car-name"><a href="car-detail?id=<%= rCar.getId() %>"><%= rCar.getName() %></a></h3>
                            <div class="lx-car-foot">
                                <div class="lx-price"><strong><%= currencyFmt.format(rCar.getPricePerDay()) %> ₫</strong><span>/ngày</span></div>
                                <div class="d-flex gap-2">
                                    <a href="compare?car1=<%= cId %>&car2=<%= rCar.getId() %>" class="btn-lx btn-lx-outline btn-lx-sm" title="So sánh với xe này"><i class="bi bi-arrow-left-right"></i></a>
                                    <a href="car-detail?id=<%= rCar.getId() %>" class="btn-lx btn-lx-gold btn-lx-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </article>
                </div>
                <%  }
                   } %>
            </div>
        </div>
    </section>
</main>

<footer class="lx-footer">
    <div class="container">
        <div class="row g-5">
            <div class="col-lg-4">
                <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
                <p class="mt-4 pe-lg-5">Dịch vụ cho thuê xe hạng sang hàng đầu Việt Nam. Đẳng cấp, tận tâm và riêng tư trên từng hành trình.</p>
            </div>
            <div class="col-6 col-lg-2"><h6>Khám phá</h6><ul><li><a href="cars">Bộ sưu tập</a></li><li><a href="compare">So sánh xe</a></li><li><a href="home#services">Dịch vụ</a></li></ul></div>
            <div class="col-6 col-lg-2"><h6>Hỗ trợ</h6><ul><li><a href="#">Câu hỏi thường gặp</a></li><li><a href="#">Điều khoản</a></li><li><a href="#">Chính sách huỷ</a></li></ul></div>
            <div class="col-lg-4">
                <h6>Liên hệ</h6>
                <div class="lx-contact-item"><i class="bi bi-geo-alt"></i>36 Tràng Tiền, Hoàn Kiếm, Hà Nội</div>
                <div class="lx-contact-item"><i class="bi bi-telephone"></i>0339683459 (24/7)</div>
                <div class="lx-contact-item"><i class="bi bi-envelope"></i>xutru.nm21305@gmail.com</div>
            </div>
        </div>
        <div class="lx-footer-bottom d-flex flex-wrap justify-content-between gap-3"><span>© 2026 LUXE DRIVE. All rights reserved.</span><span>Đồ án PRJ301</span></div>
    </div>
</footer>
<a href="#" class="lx-to-top" aria-label="Lên đầu trang"><i class="bi bi-arrow-up"></i></a>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="assets/js/main.js"></script>
<script>
    let currentCarViewName = 'Ngoại thất góc trước';
    let currentCarColorName = 'Màu Nguyên Bản (Tiêu chuẩn hãng)';

    function updateGalleryLabel() {
        const lbl = document.getElementById('galleryColorLabel');
        if (lbl) {
            const shortColor = currentCarColorName.split('(')[0].trim();
            lbl.textContent = 'Màu xe: ' + shortColor + ' · ' + currentCarViewName;
        }
    }

    function switchCarView(btn) {
        const mainImg = document.getElementById('galleryMain');
        if (!mainImg || !btn) return;
        document.querySelectorAll('#sameCarThumbs .lx-thumb').forEach(function(t) {
            t.classList.remove('is-active');
        });
        btn.classList.add('is-active');
        const nextSrc = btn.dataset.src;
        currentCarViewName = btn.dataset.view || 'Ngoại thất góc trước';
        if (nextSrc && mainImg.getAttribute('src') !== nextSrc) {
            mainImg.style.opacity = '0.35';
            setTimeout(function() {
                mainImg.src = nextSrc;
                mainImg.style.transform = 'scale(1)';
                mainImg.style.objectPosition = 'center center';
                mainImg.style.opacity = '1';
            }, 120);
        }
        updateGalleryLabel();
    }

    function applyCarColor(btn) {
        if (!btn) return;
        document.querySelectorAll('#colorSwatchList .lx-color-swatch').forEach(function(s) {
            s.classList.remove('is-active');
        });
        btn.classList.add('is-active');

        const colorName = btn.dataset.color || 'Màu Nguyên Bản (Tiêu chuẩn hãng)';
        const dotStyle = btn.dataset.dot || '#C9A96E';
        const filterVal = btn.dataset.filter || 'none';
        currentCarColorName = colorName;

        const mainImg = document.getElementById('galleryMain');
        if (mainImg) {
            mainImg.style.filter = filterVal;
        }
        document.querySelectorAll('.same-car-thumb-img').forEach(function(img) {
            img.style.filter = filterVal;
        });

        const dot = document.getElementById('galleryColorDot');
        if (dot) dot.style.background = dotStyle;

        const activeTag = document.getElementById('activeColorTag');
        if (activeTag) activeTag.textContent = colorName;

        const selectEl = document.getElementById('qbCarColor');
        if (selectEl) selectEl.value = colorName;

        const sumColor = document.getElementById('qbSummaryColor');
        if (sumColor) sumColor.textContent = colorName.split('(')[0].trim();

        updateGalleryLabel();
    }

    function selectCarColorByValue(val) {
        const swatches = document.querySelectorAll('#colorSwatchList .lx-color-swatch');
        swatches.forEach(function(btn) {
            if (btn.dataset.color === val) {
                applyCarColor(btn);
            }
        });
    }
</script>
</body>
</html>
