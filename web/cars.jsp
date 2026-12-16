<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.Account" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Car" %>
<%@ page import="model.Brand" %>
<%@ page import="dal.CarDAO" %>
<%@ page import="dal.BrandDAO" %>
<%
    @SuppressWarnings("unchecked")
    List<Car> listCars = (List<Car>) request.getAttribute("listCars");
    @SuppressWarnings("unchecked")
    List<Brand> listBrands = (List<Brand>) request.getAttribute("listBrands");
    if (listCars == null) {
        listCars = new CarDAO().getAllCars();
    }
    if (listBrands == null) {
        listBrands = new BrandDAO().getAllBrands();
    }

    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";

    @SuppressWarnings("unchecked")
    List<Integer> selectedBrands = (List<Integer>) request.getAttribute("selectedBrands");
    if (selectedBrands == null) selectedBrands = new ArrayList<>();

    String selectedCategory = (String) request.getAttribute("selectedCategory");
    if (selectedCategory == null) selectedCategory = "";

    Long selectedMaxPrice = (Long) request.getAttribute("selectedMaxPrice");
    if (selectedMaxPrice == null) selectedMaxPrice = 50000000L;

    Boolean onlyAvailable = (Boolean) request.getAttribute("onlyAvailable");
    if (onlyAvailable == null) onlyAvailable = false;

    String selectedSort = (String) request.getAttribute("selectedSort");
    if (selectedSort == null) selectedSort = "";

    Integer totalAllCars = (Integer) request.getAttribute("totalAllCars");
    if (totalAllCars == null) totalAllCars = listCars.size();

    NumberFormat currencyFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bộ sưu tập xe – LUXE DRIVE</title>
    <meta name="description" content="Khám phá bộ sưu tập xe hạng sang cho thuê tại LUXE DRIVE: Rolls-Royce, Bentley, Maybach, Porsche, Lamborghini, Range Rover.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
</head>
<body>

<!-- ===================== includes/navbar.jsp ===================== -->
<nav class="lx-nav" id="mainNav">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <ul class="navbar-nav flex-row d-none d-lg-flex">
            <li class="nav-item"><a class="nav-link" href="home">Trang chủ</a></li>
            <li class="nav-item"><a class="nav-link active" href="cars">Bộ sưu tập</a></li>
            <li class="nav-item"><a class="nav-link" href="compare">So sánh xe</a></li>
            <li class="nav-item"><a class="nav-link" href="home#services">Dịch vụ</a></li>
            <li class="nav-item"><a class="nav-link" href="home#about">Về chúng tôi</a></li>
            <li class="nav-item"><a class="nav-link" href="home#contact">Liên hệ</a></li>
        </ul>
        <%
    Account currentUser = (Account) session.getAttribute("account");
%>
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
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE</a>
        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="offcanvas" aria-label="Đóng"></button>
    </div>
    <div class="offcanvas-body d-flex flex-column">
        <ul class="navbar-nav">
            <li><a class="nav-link" href="home">Trang chủ</a></li>
            <li><a class="nav-link" href="cars">Bộ sưu tập</a></li>
            <li><a class="nav-link" href="home#services">Dịch vụ</a></li>
            <li><a class="nav-link" href="home#contact">Liên hệ</a></li>
        </ul>
                <div class="mt-auto d-grid gap-3">
            <% if (currentUser == null) { %>
                <a href="login" class="btn-lx btn-lx-outline">Đăng nhập</a>
                <a href="register" class="btn-lx btn-lx-gold">Đăng ký</a>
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

<main>
    <!-- Page header -->
    <header class="lx-page-header">
        <div class="container">
            <ol class="lx-breadcrumb mb-3">
                <li><a href="home">Trang chủ</a></li>
                <li>Bộ sưu tập</li>
            </ol>
            <h1>Bộ sưu tập <em class="text-gold">xe</em></h1>
            <p class="lx-lead mb-0">Hơn 120 mẫu xe hạng sang sẵn sàng phục vụ – lọc theo nhu cầu để tìm chiếc xe hoàn hảo.</p>
        </div>
    </header>

    <section class="lx-section pt-5">
        <div class="container">
            <div class="row g-5">
                <!-- ========== FILTER SIDEBAR ========== -->
                <!-- form GET -> CarListServlet (/cars) -->
                <aside class="col-lg-3">
                    <button class="btn-lx btn-lx-outline btn-lx-block d-lg-none mb-2" type="button" data-bs-toggle="collapse" data-bs-target="#filterPanel" id="filterToggle">
                        <i class="bi bi-sliders"></i> Bộ lọc
                    </button>
                    <form class="lx-filter lx-panel collapse d-lg-block" id="filterPanel" action="cars" method="get">
                        <input type="hidden" name="sort" id="hiddenSort" value="<%= selectedSort %>">
                        <div class="lx-filter-group">
                            <h6>Tìm kiếm</h6>
                            <div class="lx-input-icon">
                                <i class="bi bi-search"></i>
                                <input type="text" class="lx-input" name="keyword" value="<%= keyword %>" placeholder="Tên xe, hãng xe..." id="filterKeyword">
                            </div>
                        </div>

                        <div class="lx-filter-group">
                            <h6>Hãng xe</h6>
                            <% if (listBrands != null) {
                                for (Brand b : listBrands) {
                                    boolean checked = selectedBrands.contains(b.getId());
                            %>
                            <label class="lx-check">
                                <input type="checkbox" name="brand" value="<%= b.getId() %>" <%= checked ? "checked" : "" %>>
                                <span class="box"></span><%= b.getName() %>
                            </label>
                            <%  }
                            } %>
                        </div>

                        <div class="lx-filter-group">
                            <h6>Dòng xe</h6>
                            <input type="hidden" name="category" id="filterCategoryInput" value="<%= selectedCategory %>">
                            <div class="lx-chip-group" data-single id="categoryChips">
                                <button type="button" class="lx-chip <%= selectedCategory.isEmpty() ? "is-active" : "" %>" data-cat="">Tất cả</button>
                                <button type="button" class="lx-chip <%= "Sedan".equalsIgnoreCase(selectedCategory) ? "is-active" : "" %>" data-cat="Sedan">Sedan</button>
                                <button type="button" class="lx-chip <%= "SUV".equalsIgnoreCase(selectedCategory) ? "is-active" : "" %>" data-cat="SUV">SUV</button>
                                <button type="button" class="lx-chip <%= "Supercar".equalsIgnoreCase(selectedCategory) ? "is-active" : "" %>" data-cat="Supercar">Siêu xe</button>
                                <button type="button" class="lx-chip <%= "Coupe".equalsIgnoreCase(selectedCategory) ? "is-active" : "" %>" data-cat="Coupe">Coupe</button>
                                <button type="button" class="lx-chip <%= "Convertible".equalsIgnoreCase(selectedCategory) ? "is-active" : "" %>" data-cat="Convertible">Mui trần</button>
                            </div>
                        </div>

                        <div class="lx-filter-group">
                            <h6>Giá tối đa / ngày</h6>
                            <input type="range" class="lx-range" name="maxPrice" min="5000000" max="50000000" step="1000000" value="<%= selectedMaxPrice %>" data-range-output="priceOut" id="filterPrice">
                            <div class="d-flex justify-content-between mt-3 small">
                                <span class="text-muted-lx">5.000.000 ₫</span>
                                <span class="text-gold fw-medium" id="priceOut"><%= currencyFmt.format(selectedMaxPrice) %> ₫</span>
                            </div>
                        </div>

                        <div class="lx-filter-group">
                            <h6>Tuỳ chọn</h6>
                            <label class="lx-check"><input type="checkbox" name="available" value="1" <%= onlyAvailable ? "checked" : "" %>><span class="box"></span>Chỉ xe còn trống (Sẵn sàng)</label>
                        </div>

                        <div class="d-grid gap-2 pt-2">
                            <button type="submit" class="btn-lx btn-lx-gold" id="filterApply">Áp dụng</button>
                            <a href="cars" class="btn-lx btn-lx-ghost justify-content-center" id="filterReset">Xoá bộ lọc</a>
                        </div>
                    </form>
                </aside>

                <!-- ========== CAR GRID ========== -->
                <div class="col-lg-9">
                    <div class="lx-toolbar">
                        <div class="result">Hiển thị <strong><%= listCars.size() %></strong> trên <strong><%= totalAllCars %></strong> mẫu xe</div>
                        <div class="d-flex align-items-center gap-3">
                            <label for="sortSelect" class="small text-muted-lx text-nowrap">Sắp xếp</label>
                            <select class="lx-select" id="sortSelect" style="min-width: 200px; padding: 10px 14px !important;" onchange="document.getElementById('hiddenSort').value = this.value; document.getElementById('filterPanel').submit();">
                                <option value="" <%= "".equals(selectedSort) ? "selected" : "" %>>Nổi bật nhất</option>
                                <option value="price_asc" <%= "price_asc".equals(selectedSort) ? "selected" : "" %>>Giá: thấp → cao</option>
                                <option value="price_desc" <%= "price_desc".equals(selectedSort) ? "selected" : "" %>>Giá: cao → thấp</option>
                                <option value="newest" <%= "newest".equals(selectedSort) ? "selected" : "" %>>Mới nhất</option>
                            </select>
                        </div>
                    </div>

                    <div class="row g-4">
                        <% if (listCars != null && !listCars.isEmpty()) {
                            int idx = 0;
                            for (Car car : listCars) {
                                idx++;
                                String delayClass = (idx % 3 == 2) ? "reveal-delay-1" : ((idx % 3 == 0) ? "reveal-delay-2" : "");
                        %>
                        <div class="col-md-6 col-xl-4 reveal <%= delayClass %>">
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
                                        <div class="lx-price"><strong><%= currencyFmt.format(car.getPricePerDay()) %> ₫</strong><span>/ngày</span></div>
                                        <div class="d-flex gap-2">
                                            <a href="compare?car1=<%= car.getId() %>" class="btn-lx btn-lx-outline btn-lx-sm" title="So sánh thông số & giá thuê"><i class="bi bi-arrow-left-right"></i></a>
                                            <a href="car-detail?id=<%= car.getId() %>" class="btn-lx btn-lx-gold btn-lx-sm" aria-label="Xem chi tiết"><i class="bi bi-arrow-up-right"></i></a>
                                        </div>
                                    </div>
                                </div>
                            </article>
                        </div>
                        <%  }
                           } else { %>
                        <div class="col-12 text-center py-5">
                            <i class="bi bi-car-front fs-1 text-secondary d-block mb-3"></i>
                            <h5 class="text-white mb-2">Không tìm thấy mẫu xe phù hợp</h5>
                            <p class="text-muted-lx small mb-4">Vui lòng thử điều chỉnh lại bộ lọc tìm kiếm hoặc khoảng giá.</p>
                            <a href="cars" class="btn-lx btn-lx-gold btn-lx-sm">Xem toàn bộ xe</a>
                        </div>
                        <% } %>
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
                <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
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
                <ul><li><a href="cars">Bộ sưu tập</a></li><li><a href="home#services">Dịch vụ</a></li><li><a href="home#about">Về chúng tôi</a></li><li><a href="#">Tin tức</a></li></ul>
            </div>
            <div class="col-6 col-lg-2">
                <h6>Hỗ trợ</h6>
                <ul><li><a href="#">Câu hỏi thường gặp</a></li><li><a href="#">Điều khoản thuê xe</a></li><li><a href="#">Chính sách huỷ</a></li><li><a href="#">Bảo mật</a></li></ul>
            </div>
            <div class="col-lg-4">
                <h6>Liên hệ</h6>
                <div class="lx-contact-item"><i class="bi bi-geo-alt"></i>36 Tràng Tiền, Hoàn Kiếm, Hà Nội</div>
                <div class="lx-contact-item"><i class="bi bi-telephone"></i>0339683459 (24/7)</div>
                <div class="lx-contact-item"><i class="bi bi-envelope"></i>xutru.nm21305@gmail.com</div>
            </div>
        </div>
        <div class="lx-footer-bottom d-flex flex-wrap justify-content-between gap-3">
            <span>© 2026 LUXE DRIVE. All rights reserved.</span>
            <span>Đồ án PRJ301</span>
        </div>
    </div>
</footer>
<a href="#" class="lx-to-top" aria-label="Lên đầu trang"><i class="bi bi-arrow-up"></i></a>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="assets/js/main.js"></script>
<script>
    const catChips = document.getElementById('categoryChips');
    const catInput = document.getElementById('filterCategoryInput');
    if (catChips && catInput) {
        catChips.addEventListener('click', function(e) {
            const btn = e.target.closest('.lx-chip');
            if (btn && btn.dataset.cat !== undefined) {
                catInput.value = btn.dataset.cat;
            }
        });
    }
</script>
</body>
</html>




