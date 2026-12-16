<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Account" %>
<%@ page import="model.Car" %>
<%@ page import="dal.CarDAO" %>
<%
    @SuppressWarnings("unchecked")
    List<Car> listCars = (List<Car>) request.getAttribute("listCars");
    if (listCars == null) {
        listCars = new CarDAO().getAllCars();
    }
    NumberFormat currencyFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LUXE DRIVE – Cho thuê xe sang đẳng cấp</title>
    <meta name="description" content="LUXE DRIVE – Dịch vụ cho thuê xe hạng sang Rolls-Royce, Bentley, Maybach, Porsche với tài xế riêng, giao xe tận nơi và thủ tục nhanh chóng.">

    <!-- ===== includes/head.jsp ===== -->
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
</head>
<body>

<!-- ===================== includes/navbar.jsp ===================== -->
<%
    Account currentUser = (Account) session.getAttribute("account");
%>
<nav class="lx-nav" id="mainNav">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand" id="navBrand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>

        <ul class="navbar-nav flex-row d-none d-lg-flex">
            <li class="nav-item"><a class="nav-link active" href="home" id="navHome">Trang chủ</a></li>
            <li class="nav-item"><a class="nav-link" href="cars" id="navCars">Bộ sưu tập</a></li>
            <li class="nav-item"><a class="nav-link" href="compare" id="navCompare">So sánh xe</a></li>
            <li class="nav-item"><a class="nav-link" href="home#services" id="navServices">Dịch vụ</a></li>
            <li class="nav-item"><a class="nav-link" href="home#about" id="navAbout">Về chúng tôi</a></li>
            <li class="nav-item"><a class="nav-link" href="home#contact" id="navContact">Liên hệ</a></li>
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
            <button class="lx-toggler d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#mobileMenu" aria-label="Mở menu" id="navToggler"><i class="bi bi-list"></i></button>
        </div>
    </div>
</nav>

<div class="offcanvas offcanvas-end lx-offcanvas" tabindex="-1" id="mobileMenu">
    <div class="offcanvas-header">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="offcanvas" aria-label="Đóng"></button>
    </div>
    <div class="offcanvas-body d-flex flex-column">
        <ul class="navbar-nav">
            <li><a class="nav-link" href="home">Trang chủ</a></li>
            <li><a class="nav-link" href="cars">Bộ sưu tập</a></li>
            <li><a class="nav-link" href="home#services">Dịch vụ</a></li>
            <li><a class="nav-link" href="home#about">Về chúng tôi</a></li>
            <li><a class="nav-link" href="home#contact">Liên hệ</a></li>
        </ul>
        <div class="mt-auto d-grid gap-3">
            <% if (currentUser == null) { %>
                <a href="login" class="btn-lx btn-lx-outline">Đăng nhập</a>
                <a href="register" class="btn-lx btn-lx-gold">Đăng ký thành viên</a>
            <% } else { %>
                <% if (currentUser.getRole() == 1) { %>
                    <a href="admin-cars" class="btn-lx btn-lx-gold"><i class="bi bi-shield-lock me-1"></i>Quản trị xe (Admin)</a>
                <% } %>
                <a href="logout" class="btn-lx btn-lx-danger text-center" style="background:#e74c3c;color:#fff;">Đăng xuất (<%= currentUser.getFullname() %>)</a>
            <% } %>
        </div>
    </div>
</div>
<!-- =================== /includes/navbar.jsp =================== -->

<% if ("BookingSuccess".equals(msg)) { %>
<div class="container" style="margin-top: 100px; margin-bottom: -70px; position: relative; z-index: 20;">
    <div class="alert alert-success d-flex align-items-center justify-content-between flex-wrap gap-2 shadow-lg" 
         style="background: rgba(24, 24, 27, 0.95); border: 1px solid #2ecc71; color: #2ecc71; border-radius: 12px; padding: 16px 24px;">
        <div class="d-flex align-items-center gap-3">
            <i class="bi bi-check-circle-fill fs-3"></i>
            <div>
                <strong class="d-block text-white">Đặt xe thành công!</strong>
                <span class="small">Yêu cầu đặt xe của bạn đã được hệ thống LUXE DRIVE ghi nhận. Đội ngũ Concierge sẽ liên hệ xác nhận sớm nhất.</span>
            </div>
        </div>
        <div class="d-flex align-items-center gap-2">
            <a href="profile?tab=bookings" class="btn-lx btn-lx-gold btn-lx-sm">Xem lịch sử đặt xe</a>
            <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert" aria-label="Đóng"></button>
        </div>
    </div>
</div>
<% } %>

<main>
    <!-- ============ HERO ============ -->
    <header class="lx-hero">
        <div class="lx-hero-bg"></div>
        <div class="container">
            <div class="row">
                <div class="col-lg-7 col-xl-6">
                    <span class="lx-eyebrow lx-fade-up">Since 2015 · Hà Nội · TP.HCM</span>
                    <h1 class="lx-fade-up d1">Đẳng cấp trên <em>từng</em> hành trình</h1>
                    <p class="lx-lead lx-fade-up d2">Bộ sưu tập xe siêu sang được tuyển chọn kỹ lưỡng, cùng đội ngũ tài xế riêng chuyên nghiệp và dịch vụ chuẩn khách sạn năm sao. Mọi chuyến đi đều xứng tầm với bạn.</p>
                    <div class="d-flex flex-wrap gap-3 lx-fade-up d3">
                        <a href="cars" class="btn-lx btn-lx-gold" id="heroExplore">Khám phá bộ sưu tập <i class="bi bi-arrow-right"></i></a>
                        <a href="#services" class="btn-lx btn-lx-ghost" id="heroServices">Dịch vụ của chúng tôi <i class="bi bi-arrow-right"></i></a>
                    </div>
                    <div class="lx-hero-meta lx-fade-up d4">
                        <div><strong>120+</strong><span>Xe hạng sang</span></div>
                        <div><strong>24/7</strong><span>Hỗ trợ riêng</span></div>
                        <div><strong>4.9★</strong><span>Đánh giá</span></div>
                    </div>
                </div>
            </div>
        </div>
        <div class="lx-scroll-hint d-none d-md-flex">Cuộn xuống</div>
    </header>

    <!-- ============ SEARCH BAR ============ -->
    <section class="container">
        <!-- action -> CarListServlet (/cars) -->
        <form class="lx-search reveal" action="cars" method="get" id="heroSearchForm">
            <div class="row g-4 align-items-end">
                <div class="col-md-6 col-xl">
                    <div class="lx-field">
                        <label for="searchLocation"><i class="bi bi-geo-alt"></i>Địa điểm nhận xe</label>
                        <select class="lx-input-plain" name="branch" id="searchLocation">
                            <option value="">Chọn chi nhánh</option>
                            <option value="1">Hà Nội – Hoàn Kiếm</option>
                            <option value="2">TP.HCM – Quận 1</option>
                            <option value="3">Đà Nẵng – Sơn Trà</option>
                            <option value="0">Giao xe tận nơi</option>
                        </select>
                    </div>
                </div>
                <div class="col-md-6 col-xl">
                    <div class="lx-field">
                        <label for="searchStart"><i class="bi bi-calendar-event"></i>Ngày nhận</label>
                        <input type="date" class="lx-input-plain" name="startDate" id="searchStart" data-date-start="searchEnd">
                    </div>
                </div>
                <div class="col-md-6 col-xl">
                    <div class="lx-field">
                        <label for="searchEnd"><i class="bi bi-calendar-check"></i>Ngày trả</label>
                        <input type="date" class="lx-input-plain" name="endDate" id="searchEnd">
                    </div>
                </div>
                <div class="col-md-6 col-xl">
                    <div class="lx-field no-divider">
                        <label for="searchType"><i class="bi bi-car-front"></i>Dòng xe</label>
                        <select class="lx-input-plain" name="category" id="searchType">
                            <option value="">Tất cả dòng xe</option>
                            <option value="Sedan">Sedan hạng sang</option>
                            <option value="SUV">SUV thượng lưu</option>
                            <option value="Supercar">Siêu xe thể thao</option>
                            <option value="Coupe">Coupe 2 cửa</option>
                            <option value="Convertible">Mui trần (Convertible)</option>
                        </select>
                    </div>
                </div>
                <div class="col-12 col-xl-auto">
                    <button type="submit" class="btn-lx btn-lx-gold btn-lx-block" id="heroSearchBtn"><i class="bi bi-search"></i> Tìm xe</button>
                </div>
            </div>
        </form>
    </section>

    <!-- ============ BRANDS ============ -->
    <section class="container">
        <div class="lx-brands reveal">
            <span>Rolls-Royce</span>
            <span>Maybach</span>
            <span>Ferrari</span>
            <span>Lamborghini</span>
            <span>Porsche</span>
            <span>Bentley</span>
            <span>Aston Martin</span>
            <span>Range Rover</span>
        </div>
        <hr class="lx-divider">
    </section>

    <!-- ============ FEATURED COLLECTION ============ -->
    <section class="lx-section" id="collection">
        <div class="container">
            <div class="row align-items-end lx-section-head">
                <div class="col-lg-7 reveal">
                    <span class="lx-eyebrow">Bộ sưu tập nổi bật</span>
                    <h2 class="lx-title">Những tuyệt tác <em>trên bốn bánh</em></h2>
                    <p class="lx-lead mb-0">Mỗi chiếc xe đều được bảo dưỡng theo tiêu chuẩn hãng, vệ sinh khử khuẩn và kiểm định trước mỗi chuyến đi.</p>
                </div>
                <div class="col-lg-5 text-lg-end mt-4 mt-lg-0 reveal">
                    <a href="cars" class="btn-lx btn-lx-ghost" id="viewAllCars">Xem toàn bộ <%= listCars != null ? listCars.size() : 18 %> mẫu xe <i class="bi bi-arrow-right"></i></a>
                </div>
            </div>

            <div class="row g-4">
                <% if (listCars != null && !listCars.isEmpty()) {
                    int count = 0;
                    for (Car car : listCars) {
                        if (count >= 9) break;
                        count++;
                        String delayClass = (count % 3 == 2) ? "reveal-delay-1" : ((count % 3 == 0) ? "reveal-delay-2" : "");
                %>
                <div class="col-md-6 col-lg-4 reveal <%= delayClass %>">
                    <article class="lx-car-card">
                        <div class="lx-car-media">
                            <a href="car-detail?id=<%= car.getId() %>">
                                <img src="<%= car.getImageUrl() %>?v=6" alt="<%= car.getName() %>" loading="lazy" onerror="this.onerror=null;this.src='assets/images/cars/phantom.jpg';">
                            </a>
                            <% if (car.getStatus() == 1) { %>
                                <span class="lx-car-tag">Sẵn sàng</span>
                            <% } else if (car.getStatus() == 2) { %>
                                <span class="lx-car-tag" style="background: rgba(180,142,219,0.9); color: #fff;">Đang thuê</span>
                            <% } else { %>
                                <span class="lx-car-tag" style="background: rgba(241,196,15,0.9); color: #000;">Bảo dưỡng</span>
                            <% } %>
                            <button class="lx-car-fav" aria-label="Yêu thích"><i class="bi bi-heart"></i></button>
                        </div>
                        <div class="lx-car-body">
                            <div class="lx-car-brand"><%= car.getBrandName() != null ? car.getBrandName() : "Luxury" %></div>
                            <h3 class="lx-car-name"><a href="car-detail?id=<%= car.getId() %>"><%= car.getName() %></a></h3>
                            <div class="lx-car-specs">
                                <span><i class="bi bi-car-front"></i><%= car.getCategory() %></span>
                                <span><i class="bi bi-people"></i><%= car.getSeats() > 0 ? car.getSeats() : 4 %> chỗ</span>
                                <span><i class="bi bi-lightning-charge"></i><%= car.getEngine() != null ? car.getEngine().split("\\(")[0].trim() : "V8 Twin-Turbo" %></span>
                            </div>
                            <div class="lx-car-foot">
                                <div class="lx-price"><small>Từ</small><strong><%= currencyFmt.format(car.getPricePerDay()) %> ₫</strong><span>/ngày</span></div>
                                <div class="d-flex gap-2">
                                    <a href="compare?car1=<%= car.getId() %>" class="btn-lx btn-lx-outline btn-lx-sm" title="So sánh thông số"><i class="bi bi-arrow-left-right"></i></a>
                                    <a href="car-detail?id=<%= car.getId() %>" class="btn-lx btn-lx-gold btn-lx-sm">Chi tiết</a>
                                </div>
                            </div>
                        </div>
                    </article>
                </div>
                <%  }
                   } else { %>
                <div class="col-12 text-center py-5 text-muted-lx">
                    Hiện chưa có mẫu xe nào trong cơ sở dữ liệu.
                </div>
                <% } %>
            </div>
        </div>
    </section>

    <!-- ============ SERVICES ============ -->
    <section class="lx-section lx-bg-pattern" id="services">
        <div class="container">
            <div class="lx-section-head center reveal">
                <span class="lx-eyebrow center">Dịch vụ thượng hạng</span>
                <h2 class="lx-title">Trải nghiệm <em>vượt mong đợi</em></h2>
                <p class="lx-lead">Từ khoảnh khắc đặt xe cho đến khi hoàn tất hành trình, mọi chi tiết đều được chăm chút tỉ mỉ.</p>
            </div>
            <div class="row g-4">
                <div class="col-md-6 col-lg-3 reveal">
                    <div class="lx-feature">
                        <div class="lx-feature-icon"><i class="bi bi-person-badge"></i></div>
                        <h3>Tài xế riêng</h3>
                        <p>Chauffeur mặc vest, thông thạo ngoại ngữ, được đào tạo theo chuẩn phục vụ hoàng gia.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3 reveal reveal-delay-1">
                    <div class="lx-feature">
                        <div class="lx-feature-icon"><i class="bi bi-truck"></i></div>
                        <h3>Giao xe tận nơi</h3>
                        <p>Nhận và trả xe tại sân bay, khách sạn hoặc bất kỳ địa chỉ nào bạn mong muốn.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3 reveal reveal-delay-2">
                    <div class="lx-feature">
                        <div class="lx-feature-icon"><i class="bi bi-shield-check"></i></div>
                        <h3>Bảo hiểm toàn diện</h3>
                        <p>Gói bảo hiểm cao cấp hai chiều, an tâm tuyệt đối trên mọi cung đường.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3 reveal reveal-delay-3">
                    <div class="lx-feature">
                        <div class="lx-feature-icon"><i class="bi bi-gem"></i></div>
                        <h3>Sự kiện & lễ cưới</h3>
                        <p>Trang trí hoa, thảm đỏ, đoàn xe đồng bộ cho những dịp trọng đại nhất.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- ============ ABOUT / SPLIT ============ -->
    <section class="lx-section" id="about">
        <div class="container">
            <div class="row g-5 align-items-center">
                <div class="col-lg-6 reveal">
                    <div class="lx-split-media">
                        <img src="assets/images/cars/urus.jpg" alt="Lamborghini Urus" loading="lazy">
                        <div class="lx-split-badge"><strong>10</strong><span>Năm kinh nghiệm</span></div>
                    </div>
                </div>
                <div class="col-lg-6 ps-lg-5 reveal reveal-delay-1">
                    <span class="lx-eyebrow">Về LUXE DRIVE</span>
                    <h2 class="lx-title">Nơi sự sang trọng <em>gặp gỡ</em> sự tận tâm</h2>
                    <p class="lx-lead">Chúng tôi không chỉ cho thuê xe – chúng tôi kiến tạo những trải nghiệm. Mỗi khách hàng là một vị khách quý, mỗi hành trình là một câu chuyện đáng nhớ.</p>
                    <ul class="lx-check-list">
                        <li><i class="bi bi-check2-circle"></i>Xe đời mới nhất, không quá 3 năm tuổi</li>
                        <li><i class="bi bi-check2-circle"></i>Thủ tục thuê xe chỉ trong 15 phút</li>
                        <li><i class="bi bi-check2-circle"></i>Minh bạch chi phí, không phụ phí ẩn</li>
                        <li><i class="bi bi-check2-circle"></i>Thanh toán trực tuyến an toàn qua VNPay</li>
                    </ul>
                    <a href="cars" class="btn-lx btn-lx-gold">Bắt đầu hành trình</a>
                </div>
            </div>
        </div>
    </section>

    <!-- ============ HOW IT WORKS ============ -->
    <section class="lx-section pt-0">
        <div class="container">
            <div class="lx-section-head center reveal">
                <span class="lx-eyebrow center">Quy trình</span>
                <h2 class="lx-title">Bốn bước <em>đơn giản</em></h2>
            </div>
            <div class="row g-5">
                <div class="col-md-6 col-lg-3 reveal">
                    <div class="lx-step"><div class="lx-step-num">01</div><h4>Chọn xe</h4><p>Duyệt bộ sưu tập và lựa chọn chiếc xe phù hợp với dịp của bạn.</p></div>
                </div>
                <div class="col-md-6 col-lg-3 reveal reveal-delay-1">
                    <div class="lx-step"><div class="lx-step-num">02</div><h4>Đặt lịch</h4><p>Chọn ngày nhận, ngày trả, địa điểm và các dịch vụ đi kèm.</p></div>
                </div>
                <div class="col-md-6 col-lg-3 reveal reveal-delay-2">
                    <div class="lx-step"><div class="lx-step-num">03</div><h4>Thanh toán</h4><p>Đặt cọc trực tuyến an toàn, nhận xác nhận tức thì qua email.</p></div>
                </div>
                <div class="col-md-6 col-lg-3 reveal reveal-delay-3">
                    <div class="lx-step"><div class="lx-step-num">04</div><h4>Tận hưởng</h4><p>Xe được giao tận nơi, sạch sẽ, đầy nhiên liệu và sẵn sàng lăn bánh.</p></div>
                </div>
            </div>
        </div>
    </section>

    <!-- ============ STATS ============ -->
    <section class="lx-section-sm lx-bg-pattern">
        <div class="container">
            <div class="row">
                <div class="col-6 col-lg-3"><div class="lx-stat"><strong data-count="120" data-suffix="+">0</strong><span>Xe hạng sang</span></div></div>
                <div class="col-6 col-lg-3"><div class="lx-stat"><strong data-count="15000" data-suffix="+">0</strong><span>Khách hàng</span></div></div>
                <div class="col-6 col-lg-3"><div class="lx-stat"><strong data-count="3">0</strong><span>Chi nhánh</span></div></div>
                <div class="col-6 col-lg-3"><div class="lx-stat"><strong data-count="98" data-suffix="%">0</strong><span>Hài lòng</span></div></div>
            </div>
        </div>
    </section>

    <!-- ============ TESTIMONIALS ============ -->
    <section class="lx-section">
        <div class="container">
            <div class="lx-section-head center reveal">
                <span class="lx-eyebrow center">Khách hàng nói gì</span>
                <h2 class="lx-title">Niềm tin từ <em>những vị khách quý</em></h2>
            </div>
            <div class="row g-4">
                <div class="col-lg-4 reveal">
                    <div class="lx-testimonial">
                        <div class="lx-stars">★★★★★</div>
                        <blockquote>Chiếc Phantom xuất hiện đúng giờ trước cửa khách sạn, tài xế lịch thiệp và chu đáo. Một trải nghiệm hoàn hảo cho ngày cưới của chúng tôi.</blockquote>
                        <div class="lx-person"><div class="lx-avatar">M</div><div><strong>Nguyễn Minh Anh</strong><span>Thuê xe cưới · Hà Nội</span></div></div>
                    </div>
                </div>
                <div class="col-lg-4 reveal reveal-delay-1">
                    <div class="lx-testimonial">
                        <div class="lx-stars">★★★★★</div>
                        <blockquote>Tôi thường xuyên đón đối tác nước ngoài. LUXE DRIVE luôn mang đến sự chuyên nghiệp mà tôi cần – nhanh gọn, kín đáo và đẳng cấp.</blockquote>
                        <div class="lx-person"><div class="lx-avatar">T</div><div><strong>Trần Quốc Thắng</strong><span>CEO · TP.HCM</span></div></div>
                    </div>
                </div>
                <div class="col-lg-4 reveal reveal-delay-2">
                    <div class="lx-testimonial">
                        <div class="lx-stars">★★★★★</div>
                        <blockquote>Đặt xe trên web cực kỳ dễ, thanh toán VNPay xong nhận email xác nhận ngay. Chiếc Urus thật sự khiến chuyến đi Đà Nẵng trở nên khó quên.</blockquote>
                        <div class="lx-person"><div class="lx-avatar">L</div><div><strong>Lê Hoàng Long</strong><span>Du lịch · Đà Nẵng</span></div></div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- ============ CTA ============ -->
    <section class="pb-5 mb-5">
        <div class="container">
            <div class="lx-cta reveal">
                <div class="row">
                    <div class="col-lg-7">
                        <span class="lx-eyebrow">Ưu đãi thành viên</span>
                        <h2 class="lx-title">Giảm <em>15%</em> cho chuyến đi đầu tiên</h2>
                        <p class="lx-lead mb-4">Đăng ký tài khoản ngay hôm nay để nhận mã ưu đãi độc quyền và tích luỹ điểm thành viên cho mỗi lần thuê.</p>
                        <div class="d-flex flex-wrap gap-3">
                            <a href="register" class="btn-lx btn-lx-gold" id="ctaRegister">Đăng ký thành viên</a>
                            <a href="tel:0339683459" class="btn-lx btn-lx-outline" id="ctaHotline"><i class="bi bi-telephone"></i> 0339683459</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>
</main>

<!-- ===================== includes/footer.jsp ===================== -->
<footer class="lx-footer" id="contact">
    <div class="container">
        <div class="row g-5">
            <div class="col-lg-4">
                <a href="home" class="lx-brand mb-4"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
                <p class="mt-4 pe-lg-5">Dịch vụ cho thuê xe hạng sang hàng đầu Việt Nam. Đẳng cấp, tận tâm và riêng tư trên từng hành trình.</p>
                <div class="lx-socials mt-4">
                    <a href="#" aria-label="Facebook"><i class="bi bi-facebook"></i></a>
                    <a href="#" aria-label="Instagram"><i class="bi bi-instagram"></i></a>
                    <a href="#" aria-label="YouTube"><i class="bi bi-youtube"></i></a>
                    <a href="#" aria-label="TikTok"><i class="bi bi-tiktok"></i></a>
                </div>
            </div>
            <div class="col-6 col-lg-2">
                <h6>Khám phá</h6>
                <ul>
                    <li><a href="cars">Bộ sưu tập</a></li>
                    <li><a href="home#services">Dịch vụ</a></li>
                    <li><a href="home#about">Về chúng tôi</a></li>
                    <li><a href="#">Tin tức</a></li>
                </ul>
            </div>
            <div class="col-6 col-lg-2">
                <h6>Hỗ trợ</h6>
                <ul>
                    <li><a href="#">Câu hỏi thường gặp</a></li>
                    <li><a href="#">Điều khoản thuê xe</a></li>
                    <li><a href="#">Chính sách huỷ</a></li>
                    <li><a href="#">Bảo mật</a></li>
                </ul>
            </div>
            <div class="col-lg-4">
                <h6>Liên hệ</h6>
                <div class="lx-contact-item"><i class="bi bi-geo-alt"></i>36 Tràng Tiền, Hoàn Kiếm, Hà Nội</div>
                <div class="lx-contact-item"><i class="bi bi-telephone"></i>0339683459 (24/7)</div>
                <div class="lx-contact-item"><i class="bi bi-envelope"></i>xutru.nm21305@gmail.com</div>
                <form class="lx-newsletter mt-4" onsubmit="return false;">
                    <input type="email" placeholder="Email nhận ưu đãi" aria-label="Email" id="newsletterEmail">
                    <button type="submit" aria-label="Đăng ký"><i class="bi bi-arrow-right"></i></button>
                </form>
            </div>
        </div>
        <div class="lx-footer-bottom d-flex flex-wrap justify-content-between gap-3">
            <span>© 2026 LUXE DRIVE. All rights reserved.</span>
            <span>Đồ án PRJ301 · Made with <i class="bi bi-heart-fill text-gold"></i></span>
        </div>
    </div>
</footer>
<a href="#" class="lx-to-top" aria-label="Lên đầu trang"><i class="bi bi-arrow-up"></i></a>
<!-- =================== /includes/footer.jsp =================== -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="assets/js/main.js"></script>
</body>
</html>




