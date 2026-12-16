<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Booking" %>
<%@ page import="model.Account" %>
<%@ page import="model.Car" %>
<%
    Account currentAdmin = (Account) session.getAttribute("account");
    if (currentAdmin == null || currentAdmin.getRole() != 1) {
        response.sendRedirect("login");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Booking> listBookings = (List<Booking>) request.getAttribute("listBookings");
    @SuppressWarnings("unchecked")
    List<Car> carPerformanceList = (List<Car>) request.getAttribute("carPerformanceList");

    Double totalRevenue = (Double) request.getAttribute("totalRevenue");
    Double revenueToday = (Double) request.getAttribute("revenueToday");
    Double revenueThisMonth = (Double) request.getAttribute("revenueThisMonth");
    Double revenueThisYear = (Double) request.getAttribute("revenueThisYear");
    Double filteredRevenue = (Double) request.getAttribute("filteredRevenue");

    String filterDate = (String) request.getAttribute("filterDate");
    String filterMonth = (String) request.getAttribute("filterMonth");
    Integer filterYear = (Integer) request.getAttribute("filterYear");

    Integer totalBookings = (Integer) request.getAttribute("totalBookings");
    Integer pendingBookings = (Integer) request.getAttribute("pendingBookings");
    Integer totalCars = (Integer) request.getAttribute("totalCars");
    Integer availableCars = (Integer) request.getAttribute("availableCars");
    Integer rentingCars = (Integer) request.getAttribute("rentingCars");
    Integer maintenanceCars = (Integer) request.getAttribute("maintenanceCars");

    if (totalRevenue == null) totalRevenue = 0.0;
    if (revenueToday == null) revenueToday = 0.0;
    if (revenueThisMonth == null) revenueThisMonth = 0.0;
    if (revenueThisYear == null) revenueThisYear = 0.0;
    if (filteredRevenue == null) filteredRevenue = totalRevenue;
    if (filterDate == null) filterDate = "";
    if (filterMonth == null) filterMonth = "2026-10";
    if (filterYear == null) filterYear = 2026;

    if (totalBookings == null) totalBookings = (listBookings != null ? listBookings.size() : 0);
    if (pendingBookings == null) pendingBookings = 0;
    if (totalCars == null) totalCars = 0;
    if (availableCars == null) availableCars = 0;
    if (rentingCars == null) rentingCars = 0;
    if (maintenanceCars == null) maintenanceCars = 0;

    NumberFormat curFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat dFmt = new SimpleDateFormat("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard & Thống Kê Kinh Doanh – LUXE DRIVE</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <link href="css/admin.css?v=5" rel="stylesheet">
</head>
<body class="lx-admin">

<!-- Unified Admin Sidebar -->
<aside class="lx-sidebar" id="adminSidebar">
    <div class="lx-sidebar-head">
        <a href="admin-dashboard" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <small>Quản trị hệ thống</small>
    </div>
    <nav class="lx-side-nav">
        <div class="lx-side-label">Tổng quan & Thống kê</div>
        <a href="admin-dashboard" class="lx-side-link active"><i class="bi bi-grid-1x2"></i> Dashboard & Doanh thu</a>
        <a href="admin-dashboard#carPerformanceSection" class="lx-side-link"><i class="bi bi-bar-chart-line"></i> Hiệu suất từng dòng xe</a>

        <div class="lx-side-label mt-2">Quản lý Đội xe & Dịch vụ</div>
        <a href="admin-cars" class="lx-side-link"><i class="bi bi-car-front"></i> Quản lý đội xe & Bảo dưỡng <span class="badge-count"><%= totalCars %></span></a>
        <a href="admin-brands" class="lx-side-link"><i class="bi bi-tags"></i> Hãng xe, Phân khúc & Dịch vụ</a>

        <div class="lx-side-label mt-2">Vận hành & Khách hàng</div>
        <a href="admin-dashboard#bookingManageSection" class="lx-side-link"><i class="bi bi-calendar-check"></i> Duyệt & Xử lý đơn thuê <span class="badge-count" style="background:var(--lx-danger);color:#fff"><%= pendingBookings %></span></a>
        <a href="admin-reviews" class="lx-side-link"><i class="bi bi-chat-heart"></i> Duyệt & Phản hồi đánh giá</a>
        <a href="admin-users" class="lx-side-link"><i class="bi bi-people"></i> Tài khoản & Phân quyền</a>

        <div class="lx-side-label mt-2">Hệ thống</div>
        <a href="staff-dashboard" class="lx-side-link"><i class="bi bi-briefcase"></i> Cổng điều phối Staff</a>
        <a href="logout" class="lx-side-link text-danger"><i class="bi bi-box-arrow-right text-danger"></i> Đăng xuất</a>
    </nav>
    <div class="lx-sidebar-foot">
        <a href="home" class="lx-side-link mb-0" target="_blank"><i class="bi bi-box-arrow-up-right"></i> Xem trang khách hàng</a>
    </div>
</aside>
<div class="lx-sidebar-backdrop" id="sidebarBackdrop"></div>

<main class="lx-main">
    <!-- Topbar -->
    <header class="lx-topbar">
        <button class="lx-icon-btn d-lg-none" id="sidebarToggle"><i class="bi bi-list fs-5"></i></button>
        <div class="lx-topbar-search d-none d-md-block">
            <span class="text-soft small"><i class="bi bi-shield-check text-gold me-2"></i>Trung tâm Quản trị & Điều hành Hệ thống Cho Thuê Xe Sang LUXE DRIVE</span>
        </div>
        <div class="lx-topbar-actions">
            <span class="badge bg-dark border border-secondary text-soft px-3 py-2 d-none d-sm-inline-block">
                <i class="bi bi-person-badge-fill text-gold me-1"></i> <%= currentAdmin.getFullname() %> (Admin)
            </span>
            <a href="logout" class="btn-lx btn-lx-outline btn-lx-sm"><i class="bi bi-box-arrow-right me-1"></i> Thoát</a>
        </div>
    </header>

    <div class="lx-content">
        <div class="lx-content-head">
            <div>
                <h1>Bảng điều khiển & Thống kê tổng quan</h1>
                <p>Theo dõi doanh thu theo Ngày/Tháng/Năm, hiệu suất khai thác từng dòng xe và xử lý đơn đặt xe</p>
            </div>
            <div class="d-flex gap-2 flex-wrap">
                <a href="admin-cars" class="btn-lx btn-lx-outline btn-lx-sm"><i class="bi bi-car-front me-1"></i> Quản lý đội xe</a>
                <a href="admin-brands" class="btn-lx btn-lx-gold btn-lx-sm"><i class="bi bi-tags me-1"></i> Hãng xe & Dịch vụ</a>
            </div>
        </div>

        <% if ("StatusUpdated".equals(request.getParameter("msg"))) { %>
        <div class="alert alert-success bg-transparent border-success text-success d-flex align-items-center mb-4">
            <i class="bi bi-check-circle-fill me-2 fs-5"></i>
            <div>Đã cập nhật trạng thái đơn thuê xe và đồng bộ tình trạng xe thành công!</div>
        </div>
        <% } %>

        <!-- ================= 1. THỐNG KÊ DOANH THU THEO NGÀY / THÁNG / NĂM (Chức năng Admin #2 & #11) ================= -->
        <div class="row g-4 mb-4">
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top">
                        <span class="lx-kpi-label">Doanh thu Hôm nay (Ngày)</span>
                        <div class="lx-kpi-icon"><i class="bi bi-calendar-day"></i></div>
                    </div>
                    <div class="lx-kpi-value text-gold" style="font-size: 22px;"><%= curFmt.format(revenueToday) %> ₫</div>
                    <div class="lx-kpi-trend"><span class="up"><i class="bi bi-clock-history"></i> Trong ngày</span> hôm nay</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top">
                        <span class="lx-kpi-label">Doanh thu Tháng này</span>
                        <div class="lx-kpi-icon"><i class="bi bi-calendar-month"></i></div>
                    </div>
                    <div class="lx-kpi-value text-success" style="font-size: 22px;"><%= curFmt.format(revenueThisMonth) %> ₫</div>
                    <div class="lx-kpi-trend"><span class="up"><i class="bi bi-graph-up-arrow"></i> Tháng hiện tại</span></div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top">
                        <span class="lx-kpi-label">Doanh thu Năm <%= filterYear %></span>
                        <div class="lx-kpi-icon"><i class="bi bi-calendar-check"></i></div>
                    </div>
                    <div class="lx-kpi-value text-white" style="font-size: 22px;"><%= curFmt.format(revenueThisYear) %> ₫</div>
                    <div class="lx-kpi-trend">Tổng <%= totalBookings %> đơn đặt xe · Cần duyệt: <strong class="text-danger"><%= pendingBookings %></strong></div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top">
                        <span class="lx-kpi-label">Tình trạng đội xe</span>
                        <div class="lx-kpi-icon"><i class="bi bi-car-front-fill"></i></div>
                    </div>
                    <div class="lx-kpi-value"><%= availableCars %> <span class="fs-6 text-muted-lx fw-normal">sẵn sàng / <%= totalCars %> xe</span></div>
                    <div class="lx-kpi-trend text-soft">Đang thuê: <strong><%= rentingCars %></strong> · Bảo dưỡng: <strong class="text-warning"><%= maintenanceCars %></strong></div>
                </div>
            </div>
        </div>

        <!-- Bộ lọc tra cứu Doanh thu theo Ngày / Tháng / Năm -->
        <div class="lx-panel mb-4">
            <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                <h2 class="h5 mb-0"><i class="bi bi-cash-coin text-gold me-2"></i>Tra cứu & Thống kê Doanh thu theo Ngày / Tháng / Năm</h2>
                <div class="badge bg-dark border border-warning text-gold px-3 py-2 fs-6">
                    Kết quả doanh thu theo bộ lọc: <strong><%= curFmt.format(filteredRevenue) %> VNĐ</strong>
                </div>
            </div>
            <form action="admin-dashboard" method="get" class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label class="lx-label">Lọc theo Ngày cụ thể</label>
                    <input type="date" name="filterDate" class="lx-input" value="<%= filterDate %>">
                </div>
                <div class="col-md-3">
                    <label class="lx-label">Hoặc lọc theo Tháng</label>
                    <input type="month" name="filterMonth" class="lx-input" value="<%= filterMonth %>">
                </div>
                <div class="col-md-3">
                    <label class="lx-label">Hoặc lọc theo Năm</label>
                    <select name="filterYear" class="lx-input">
                        <option value="2026" <%= filterYear == 2026 ? "selected" : "" %>>Năm 2026</option>
                        <option value="2025" <%= filterYear == 2025 ? "selected" : "" %>>Năm 2025</option>
                    </select>
                </div>
                <div class="col-md-3 d-flex gap-2">
                    <button type="submit" class="btn-lx btn-lx-gold flex-fill"><i class="bi bi-funnel me-1"></i> Thống kê</button>
                    <a href="admin-dashboard" class="btn-lx btn-lx-outline"><i class="bi bi-arrow-counterclockwise"></i></a>
                </div>
            </form>
        </div>

        <!-- ================= 2. THỐNG KÊ XE & HIỆU SUẤT CHO THUÊ TỪNG DÒNG XE (Chức năng Admin #10) ================= -->
        <div class="lx-panel mb-4 p-0 overflow-hidden" id="carPerformanceSection">
            <div class="p-4 d-flex justify-content-between align-items-center border-bottom border-secondary border-opacity-25">
                <div>
                    <h2 class="h5 mb-1"><i class="bi bi-bar-chart-steps text-gold me-2"></i>Thống kê Đội xe & Hiệu suất cho thuê của từng dòng xe</h2>
                    <p class="small text-secondary mb-0">Đánh giá số lượt được đặt thuê, doanh thu đóng góp và tỷ lệ khai thác của từng mẫu xe sang</p>
                </div>
                <a href="admin-cars" class="btn-lx btn-lx-outline btn-lx-sm">Cập nhật thông số & bảo dưỡng</a>
            </div>
            <div class="lx-table-wrap">
                <table class="lx-table mb-0">
                    <thead>
                        <tr>
                            <th>Dòng xe & Hãng</th>
                            <th>Phân khúc & Thông số</th>
                            <th>Giá thuê / ngày</th>
                            <th>Trạng thái & Bảo dưỡng</th>
                            <th class="text-center">Số chuyến thuê</th>
                            <th>Tổng doanh thu mang lại</th>
                            <th>Hiệu suất khai thác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (carPerformanceList != null && !carPerformanceList.isEmpty()) {
                            for (Car c : carPerformanceList) {
                                double sharePct = (totalRevenue > 0) ? Math.min(100.0, Math.round((c.getTotalRevenueGenerated() * 100.0) / totalRevenue)) : (c.getRentalCount() * 25.0);
                        %>
                        <tr>
                            <td>
                                <div class="car-cell">
                                    <img src="<%= c.getImageUrl() %>" alt="<%= c.getName() %>" onerror="this.src='assets/images/cars/phantom.jpg';">
                                    <div>
                                        <strong><%= c.getName() %></strong>
                                        <div class="small text-gold"><%= c.getBrandName() %></div>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <span class="badge bg-dark border border-secondary"><%= c.getCategory() %> · <%= c.getSeats() %> chỗ</span>
                                <div class="small text-muted-lx mt-1"><%= c.getEngine() %></div>
                            </td>
                            <td class="text-gold fw-semibold"><%= curFmt.format(c.getPricePerDay()) %> ₫</td>
                            <td>
                                <% if (c.getStatus() == 1) { %>
                                    <span class="lx-badge lx-badge-completed">Sẵn sàng</span>
                                <% } else if (c.getStatus() == 2) { %>
                                    <span class="lx-badge lx-badge-renting">Đang cho thuê</span>
                                <% } else { %>
                                    <span class="lx-badge lx-badge-pending">Đang bảo dưỡng</span>
                                <% } %>
                                <div class="small text-muted-lx mt-1" style="max-width:200px;"><%= c.getMaintenanceSchedule() %></div>
                            </td>
                            <td class="text-center">
                                <span class="badge bg-dark border border-warning text-gold px-3 py-2 fs-6"><%= c.getRentalCount() %> chuyến</span>
                            </td>
                            <td>
                                <strong class="text-success"><%= curFmt.format(c.getTotalRevenueGenerated()) %> ₫</strong>
                            </td>
                            <td style="min-width: 150px;">
                                <div class="d-flex justify-content-between small mb-1">
                                    <span class="text-soft">Tỷ trọng DT</span>
                                    <strong class="text-gold"><%= (int)sharePct %>%</strong>
                                </div>
                                <div class="progress" style="height: 7px; background: rgba(255,255,255,0.08);">
                                    <div class="progress-bar" style="width: <%= Math.max(8, (int)sharePct) %>%; background: var(--lx-gold);"></div>
                                </div>
                            </td>
                        </tr>
                        <%  }
                           } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- ================= 3. XÁC NHẬN, DUYỆT ĐƠN ĐẶT XE & CẬP NHẬT TRẠNG THÁI (Chức năng Admin #8 & #9) ================= -->
        <div class="lx-panel p-0 overflow-hidden" id="bookingManageSection">
            <div class="p-4 d-flex justify-content-between align-items-center border-bottom border-secondary border-opacity-25 flex-wrap gap-2">
                <div>
                    <h2 class="h5 mb-1"><i class="bi bi-calendar2-check text-gold me-2"></i>Xác nhận Đơn đặt xe, Kiểm duyệt Hợp đồng &amp; Cập nhật Trạng thái</h2>
                    <p class="small text-secondary mb-0">Quy trình chuẩn: <strong>1. Chờ duyệt &rarr; 2. Đã cọc + Duyệt Hợp đồng &rarr; 3. Đang thuê (Giao xe) &rarr; 4. Hoàn thành</strong></p>
                </div>
                <a href="staff-dashboard" class="btn-lx btn-lx-outline btn-lx-sm">Mở bộ lọc đơn nâng cao</a>
            </div>

            <% if ("RequireContract".equals(request.getParameter("msg"))) { %>
            <div class="m-3 p-3 rounded-3" style="border: 1px solid #e74c3c; background: rgba(231,76,60,0.16);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-shield-exclamation fs-2 text-danger"></i>
                    <div>
                        <h6 class="mb-1 text-white fw-bold">CHỐT CHẶN AN TOÀN PHÁP LÝ: Chưa thể chuyển đơn #BK-<%= request.getParameter("id") %> sang "Đang thuê (Giao xe)"!</h6>
                        <p class="small text-secondary mb-0">
                            Đơn hàng này <strong class="text-danger">chưa có Hợp đồng điện tử hoặc Hợp đồng giấy</strong> được xác nhận. Vui lòng bấm nút <strong class="text-warning">"Duyệt HĐ"</strong> (sau khi kiểm tra E-Contract hoặc thu bản cứng Hợp đồng giấy + đối chiếu CCCD/GPLX gốc) trước khi bàn giao xe!
                        </p>
                    </div>
                </div>
            </div>
            <% } else if ("ContractVerified".equals(request.getParameter("msg"))) { %>
            <div class="m-3 p-3 rounded-3" style="border: 1px solid #6faf8b; background: rgba(111,175,139,0.15);">
                <div class="d-flex align-items-center gap-3">
                    <i class="bi bi-file-earmark-check-fill fs-2" style="color:#6faf8b;"></i>
                    <div>
                        <h6 class="mb-1 text-white fw-bold">Đã xác thực Hợp đồng pháp lý cho đơn #BK-<%= request.getParameter("id") %>!</h6>
                        <p class="small text-secondary mb-0">
                            Hồ sơ Hợp đồng đã được đánh dấu <strong class="text-success">Hợp lệ (VERIFIED)</strong>. Hiện tại Admin/Staff đã có thể bàn giao xe.
                        </p>
                    </div>
                </div>
            </div>
            <% } %>

            <div class="lx-table-wrap">
                <table class="lx-table mb-0">
                    <thead>
                        <tr>
                            <th>Mã đơn &amp; Mã HĐ</th>
                            <th>Khách hàng &amp; CCCD</th>
                            <th>Xe thuê &amp; Địa điểm nhận</th>
                            <th>Lịch trình thuê</th>
                            <th>Tổng tiền &amp; Thanh toán</th>
                            <th>Trạng thái &amp; Hợp đồng</th>
                            <th class="text-end">Duyệt HĐ &amp; Chuyển trạng thái</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (listBookings != null && !listBookings.isEmpty()) {
                               for (Booking bk : listBookings) {
                                   String badgeClass = "lx-badge-pending";
                                   String statusText = "1. Chờ duyệt";
                                   if (bk.getStatus() == 2) {
                                       badgeClass = "lx-badge-paid";
                                       statusText = "2. Đã cọc";
                                   } else if (bk.getStatus() == 3) {
                                       badgeClass = "lx-badge-renting";
                                       statusText = "3. Đang thuê";
                                   } else if (bk.getStatus() == 4) {
                                       badgeClass = "lx-badge-completed";
                                       statusText = "4. Hoàn thành";
                                   } else if (bk.getStatus() == 5) {
                                       badgeClass = "lx-badge-danger";
                                       statusText = "5. Đã hủy";
                                   }
                                   String cStatus = bk.getContractStatus();
                        %>
                        <tr>
                            <td class="code">
                                <a href="booking-detail?id=<%= bk.getId() %>" class="text-gold text-decoration-none fw-bold">#BK-<%= bk.getId() %></a><br>
                                <small class="text-muted-lx font-monospace" style="font-size:11px;"><%= bk.getContractCode() %></small>
                            </td>
                            <td>
                                <strong class="strong"><%= bk.getCustomerName() != null ? bk.getCustomerName() : "Khách hàng" %></strong><br>
                                <small class="text-muted-lx"><i class="bi bi-telephone me-1"></i><%= bk.getCustomerPhone() != null ? bk.getCustomerPhone() : "" %></small>
                                <% if (bk.getIdCard() != null && !bk.getIdCard().isEmpty()) { %>
                                    <br><small class="text-gold font-monospace" style="font-size:11px;">CCCD: <%= bk.getIdCard() %></small>
                                <% } %>
                            </td>
                            <td>
                                <strong class="strong"><%= bk.getCarName() != null ? bk.getCarName() : "Xe sang" %></strong><br>
                                <small class="text-muted-lx"><i class="bi bi-geo-alt text-gold me-1"></i><%= bk.getPickupLocation() != null ? bk.getPickupLocation() : "Showroom" %></small>
                            </td>
                            <td>
                                <%= bk.getStartDate() != null ? dFmt.format(bk.getStartDate()) : "" %> &rarr; <%= bk.getEndDate() != null ? dFmt.format(bk.getEndDate()) : "" %><br>
                                <small class="text-gold"><%= bk.getRentalDays() %> ngày</small>
                            </td>
                            <td>
                                <strong class="text-gold"><%= curFmt.format(bk.getTotalAmount()) %> ₫</strong><br>
                                <span class="badge bg-dark border border-secondary" style="font-size:10px;">
                                    <%= "ONLINE".equalsIgnoreCase(bk.getPaymentMethod()) ? "Online QR" : "Tiền mặt" %>
                                </span>
                                <% if ("PAID".equalsIgnoreCase(bk.getPaymentStatus())) { %>
                                    <span class="badge bg-success" style="font-size:10px;">Đã TT 100%</span>
                                <% } else if ("DEPOSIT_PAID".equalsIgnoreCase(bk.getPaymentStatus())) { %>
                                    <span class="badge bg-info text-dark" style="font-size:10px;">Đã cọc 30%</span>
                                <% } else { %>
                                    <span class="badge bg-warning text-dark" style="font-size:10px;">Chưa TT</span>
                                <% } %>
                            </td>
                            <td>
                                <span class="lx-badge <%= badgeClass %>"><%= statusText %></span>
                                <div class="mt-1">
                                    <% if ("VERIFIED".equalsIgnoreCase(cStatus)) { %>
                                        <span class="badge bg-success" style="font-size:10px;"><i class="bi bi-file-earmark-check me-1"></i>Đã duyệt HĐ gốc</span>
                                    <% } else if ("E_SIGNED".equalsIgnoreCase(cStatus)) { %>
                                        <span class="badge bg-info text-dark" style="font-size:10px;"><i class="bi bi-pen me-1"></i>Đã ký HĐ Điện tử</span>
                                    <% } else if ("PAPER_SIGNED".equalsIgnoreCase(cStatus)) { %>
                                        <span class="badge bg-primary" style="font-size:10px;"><i class="bi bi-file-text me-1"></i>Đã nộp HĐ Giấy</span>
                                    <% } else { %>
                                        <span class="badge bg-danger" style="font-size:10px;"><i class="bi bi-exclamation-triangle me-1"></i>Chưa ký HĐ</span>
                                    <% } %>
                                </div>
                            </td>
                            <td class="text-end">
                                <div class="d-inline-flex align-items-center gap-1 flex-wrap justify-content-end">
                                    <a href="booking-detail?id=<%= bk.getId() %>#contractSection" class="btn btn-sm btn-outline-light" title="Xem Hợp đồng & Chi tiết đơn">
                                        <i class="bi bi-file-earmark-medical"></i> HĐ
                                    </a>
                                    <% if (!"VERIFIED".equalsIgnoreCase(cStatus) && bk.getStatus() != 5) { %>
                                    <form action="admin-dashboard" method="post" class="d-inline">
                                        <input type="hidden" name="action" value="verifyContract">
                                        <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                        <button type="submit" class="btn btn-sm btn-outline-info" title="Xác nhận Hợp đồng Điện tử / Hợp đồng giấy hợp lệ">
                                            <i class="bi bi-shield-check"></i> Duyệt HĐ
                                        </button>
                                    </form>
                                    <% } %>
                                    <form action="admin-dashboard" method="post" class="d-inline-flex gap-1">
                                        <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                        <select name="status" class="form-select form-select-sm bg-dark text-white border-secondary" style="width: 145px; font-size: 12px;" onchange="this.form.submit()">
                                            <option value="1" <%= bk.getStatus() == 1 ? "selected" : "" %>>1. Chờ duyệt</option>
                                            <option value="2" <%= bk.getStatus() == 2 ? "selected" : "" %>>2. Đã cọc (Duyệt)</option>
                                            <option value="3" <%= bk.getStatus() == 3 ? "selected" : "" %>>3. Đang thuê (Giao xe)</option>
                                            <option value="4" <%= bk.getStatus() == 4 ? "selected" : "" %>>4. Hoàn thành</option>
                                            <option value="5" <%= bk.getStatus() == 5 ? "selected" : "" %>>5. Đã hủy</option>
                                        </select>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <%     }
                           } else { %>
                        <tr>
                            <td colspan="7" class="text-center py-4 text-muted">Chưa có đơn đặt xe nào trong hệ thống.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

    </div>
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const toggle = document.getElementById('sidebarToggle');
    const sidebar = document.getElementById('adminSidebar');
    const backdrop = document.getElementById('sidebarBackdrop');
    if (toggle && sidebar && backdrop) {
        toggle.addEventListener('click', () => {
            sidebar.classList.toggle('is-open');
            backdrop.classList.toggle('is-open');
        });
        backdrop.addEventListener('click', () => {
            sidebar.classList.remove('is-open');
            backdrop.classList.remove('is-open');
        });
    }
</script>
</body>
</html>
