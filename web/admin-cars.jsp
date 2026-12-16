<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Car" %>
<%@ page import="model.Brand" %>
<%@ page import="model.Account" %>
<%
    Account currentAdmin = (Account) session.getAttribute("account");
    if (currentAdmin == null || currentAdmin.getRole() != 1) {
        response.sendRedirect("login?error=AccessDenied");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Car> listCars = (List<Car>) request.getAttribute("listCars");
    @SuppressWarnings("unchecked")
    List<Brand> listBrands = (List<Brand>) request.getAttribute("listBrands");

    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";

    Integer selectedBrandId = (Integer) request.getAttribute("selectedBrandId");
    Integer selectedStatus = (Integer) request.getAttribute("selectedStatus");

    int totalCars = request.getAttribute("totalCars") != null ? (Integer) request.getAttribute("totalCars") : 0;
    int availableCars = request.getAttribute("availableCars") != null ? (Integer) request.getAttribute("availableCars") : 0;
    int rentingCars = request.getAttribute("rentingCars") != null ? (Integer) request.getAttribute("rentingCars") : 0;
    int maintenanceCars = request.getAttribute("maintenanceCars") != null ? (Integer) request.getAttribute("maintenanceCars") : 0;

    String successMsg = (String) request.getAttribute("successMsg");
    String errorMsg = (String) request.getAttribute("errorMsg");

    String flashError = (String) session.getAttribute("flashError");
    if (flashError != null) {
        session.removeAttribute("flashError");
    }

    NumberFormat currencyFormat = NumberFormat.getInstance(new Locale("vi", "VN"));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Đội Xe, Thông Số Kỹ Thuật & Lịch Bảo Dưỡng – LUXE DRIVE Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <link href="css/admin.css?v=5" rel="stylesheet">
    <style>
        .badge-status-1 { background: rgba(46, 204, 113, 0.15); color: #2ecc71; border: 1px solid rgba(46, 204, 113, 0.35); }
        .badge-status-2 { background: rgba(180, 142, 219, 0.15); color: #b48edb; border: 1px solid rgba(180, 142, 219, 0.35); }
        .badge-status-3 { background: rgba(241, 196, 15, 0.15); color: #f1c40f; border: 1px solid rgba(241, 196, 15, 0.35); }
        .modal-content-lx { background: #141417; border: 1px solid var(--lx-border-strong); color: var(--lx-text); border-radius: var(--lx-radius-lg); box-shadow: 0 20px 40px rgba(0,0,0,0.8); }
        .modal-header-lx { border-bottom: 1px solid var(--lx-border); padding: 18px 24px; }
        .modal-body-lx { padding: 22px 24px; }
        .modal-footer-lx { border-top: 1px solid var(--lx-border); padding: 14px 24px; }
        .spec-chip { display: inline-block; background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.12); border-radius: 6px; padding: 2px 8px; font-size: 11px; color: #ddd; margin: 2px 2px 0 0; }
    </style>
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
        <a href="admin-dashboard" class="lx-side-link"><i class="bi bi-grid-1x2"></i> Dashboard & Doanh thu</a>
        <a href="admin-dashboard#carPerformanceSection" class="lx-side-link"><i class="bi bi-bar-chart-line"></i> Hiệu suất từng dòng xe</a>

        <div class="lx-side-label mt-2">Quản lý Đội xe & Dịch vụ</div>
        <a href="admin-cars" class="lx-side-link active"><i class="bi bi-car-front"></i> Quản lý đội xe & Bảo dưỡng <span class="badge-count"><%= totalCars %></span></a>
        <a href="admin-brands" class="lx-side-link"><i class="bi bi-tags"></i> Hãng xe, Phân khúc & Dịch vụ</a>

        <div class="lx-side-label mt-2">Vận hành & Khách hàng</div>
        <a href="admin-dashboard#bookingManageSection" class="lx-side-link"><i class="bi bi-calendar-check"></i> Duyệt & Xử lý đơn thuê</a>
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
    <header class="lx-topbar">
        <button class="lx-icon-btn d-lg-none" id="sidebarToggle"><i class="bi bi-list fs-5"></i></button>
        <div class="lx-topbar-search d-none d-md-block">
            <form action="admin-cars" method="get">
                <div class="lx-input-icon">
                    <i class="bi bi-search"></i>
                    <input type="text" class="lx-input" name="keyword" value="<%= keyword %>" placeholder="Tìm tên xe, động cơ, phân khúc...">
                </div>
            </form>
        </div>
        <div class="lx-topbar-actions">
            <span class="badge bg-dark border border-secondary text-soft px-3 py-2 d-none d-sm-inline-block">
                <i class="bi bi-shield-lock-fill text-gold me-1"></i> Admin: <strong><%= currentAdmin.getFullname() %></strong>
            </span>
            <a href="logout" class="btn-lx btn-lx-outline btn-lx-sm"><i class="bi bi-box-arrow-right me-1"></i> Thoát</a>
        </div>
    </header>

    <div class="lx-content">
        <div class="lx-content-head">
            <div>
                <h1>Quản lý Đội xe, Thông số kỹ thuật & Lịch bảo dưỡng</h1>
                <p>Thêm/sửa/xóa xe, cấu hình thông số (số chỗ, hộp số, nhiên liệu, động cơ) và quản lý trạng thái bảo dưỡng</p>
            </div>
            <div class="d-flex gap-2">
                <a href="admin-brands" class="btn-lx btn-lx-outline"><i class="bi bi-tags me-1"></i> Hãng xe & Dịch vụ</a>
                <button type="button" class="btn-lx btn-lx-gold" data-bs-toggle="modal" data-bs-target="#addCarModal">
                    <i class="bi bi-plus-lg me-1"></i> Thêm mẫu xe mới
                </button>
            </div>
        </div>

        <% if (successMsg != null) { %>
        <div class="alert alert-success bg-transparent border-success text-success d-flex align-items-center mb-4">
            <i class="bi bi-check-circle-fill me-2 fs-5"></i>
            <div><%= successMsg %></div>
        </div>
        <% } %>

        <% if (errorMsg != null) { %>
        <div class="alert alert-danger bg-transparent border-danger text-danger d-flex align-items-center mb-4">
            <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
            <div><%= errorMsg %></div>
        </div>
        <% } %>

        <% if (flashError != null) { %>
        <div class="alert alert-danger bg-transparent border-danger text-danger d-flex align-items-center mb-4">
            <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
            <div><%= flashError %></div>
        </div>
        <% } %>

        <!-- KPIs -->
        <div class="row g-4 mb-4">
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top"><span class="lx-kpi-label">Tổng số xe</span><div class="lx-kpi-icon"><i class="bi bi-car-front-fill"></i></div></div>
                    <div class="lx-kpi-value"><%= totalCars %></div>
                    <div class="lx-kpi-trend text-soft">Quy mô đội xe LuxeDrive</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top"><span class="lx-kpi-label">Available (Sẵn sàng)</span><div class="lx-kpi-icon text-success border-success"><i class="bi bi-check2-circle"></i></div></div>
                    <div class="lx-kpi-value text-success"><%= availableCars %></div>
                    <div class="lx-kpi-trend text-soft">Khách có thể đặt ngay</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top"><span class="lx-kpi-label">Renting (Đang thuê)</span><div class="lx-kpi-icon" style="color:#b48edb; border-color:#b48edb"><i class="bi bi-key"></i></div></div>
                    <div class="lx-kpi-value" style="color:#b48edb"><%= rentingCars %></div>
                    <div class="lx-kpi-trend text-soft">Xe đang phục vụ khách</div>
                </div>
            </div>
            <div class="col-sm-6 col-xl-3">
                <div class="lx-kpi">
                    <div class="lx-kpi-top"><span class="lx-kpi-label">Maintenance (Bảo dưỡng)</span><div class="lx-kpi-icon text-warning border-warning"><i class="bi bi-tools"></i></div></div>
                    <div class="lx-kpi-value text-warning"><%= maintenanceCars %></div>
                    <div class="lx-kpi-trend text-soft">Đang bảo trì / Spa định kỳ</div>
                </div>
            </div>
        </div>

        <!-- Bộ lọc -->
        <div class="lx-panel mb-4 p-3">
            <form action="admin-cars" method="get" class="row g-3 align-items-center">
                <div class="col-md-4">
                    <div class="lx-input-icon">
                        <i class="bi bi-search"></i>
                        <input type="text" class="lx-input" name="keyword" value="<%= keyword %>" placeholder="Tìm tên xe, động cơ, mô tả...">
                    </div>
                </div>
                <div class="col-md-3">
                    <select class="lx-input" name="brandId">
                        <option value="">-- Tất cả Hãng xe --</option>
                        <% if (listBrands != null) {
                            for (Brand b : listBrands) {
                                boolean isSelected = (selectedBrandId != null && selectedBrandId == b.getId());
                        %>
                        <option value="<%= b.getId() %>" <%= isSelected ? "selected" : "" %>><%= b.getName() %></option>
                        <%  }
                        } %>
                    </select>
                </div>
                <div class="col-md-3">
                    <select class="lx-input" name="status">
                        <option value="">-- Tất cả Trạng thái --</option>
                        <option value="1" <%= (selectedStatus != null && selectedStatus == 1) ? "selected" : "" %>>1. Available (Sẵn sàng)</option>
                        <option value="2" <%= (selectedStatus != null && selectedStatus == 2) ? "selected" : "" %>>2. Renting (Đang cho thuê)</option>
                        <option value="3" <%= (selectedStatus != null && selectedStatus == 3) ? "selected" : "" %>>3. Maintenance (Bảo dưỡng)</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn-lx btn-lx-gold btn-lx-sm flex-fill"><i class="bi bi-funnel me-1"></i> Lọc</button>
                    <a href="admin-cars" class="btn-lx btn-lx-outline btn-lx-sm"><i class="bi bi-arrow-counterclockwise"></i></a>
                </div>
            </form>
        </div>

        <!-- Bảng danh sách xe kèm Thông số kỹ thuật & Lịch bảo dưỡng -->
        <div class="lx-panel p-0 overflow-hidden">
            <div class="lx-table-wrap">
                <table class="lx-table mb-0">
                    <thead>
                        <tr>
                            <th>Mã</th>
                            <th>Thông tin xe & Hãng</th>
                            <th>Thông số kỹ thuật (Chức năng #6)</th>
                            <th>Giá thuê / ngày</th>
                            <th>Trạng thái & Lịch bảo dưỡng (Chức năng #7)</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (listCars != null && !listCars.isEmpty()) {
                            for (Car car : listCars) {
                                String statusBadge = "badge-status-1";
                                String statusText = "Available (Sẵn sàng)";
                                if (car.getStatus() == 2) {
                                    statusBadge = "badge-status-2";
                                    statusText = "Renting (Đang thuê)";
                                } else if (car.getStatus() == 3) {
                                    statusBadge = "badge-status-3";
                                    statusText = "Maintenance (Bảo dưỡng)";
                                }
                        %>
                        <tr>
                            <td class="code">#<%= car.getId() %></td>
                            <td>
                                <div class="car-cell">
                                    <img src="<%= car.getImageUrl() %>" alt="<%= car.getName() %>" onerror="this.src='assets/images/cars/phantom.jpg';">
                                    <div>
                                        <strong><%= car.getName() %></strong>
                                        <div class="small text-gold"><%= car.getBrandName() %> · <span class="text-soft"><%= car.getCategory() %></span></div>
                                    </div>
                                </div>
                            </td>
                            <td>
                                <div>
                                    <span class="spec-chip"><i class="bi bi-people text-gold me-1"></i><%= car.getSeats() %> chỗ</span>
                                    <span class="spec-chip"><i class="bi bi-gear text-gold me-1"></i><%= car.getTransmission() %></span>
                                </div>
                                <div class="mt-1">
                                    <span class="spec-chip"><i class="bi bi-fuel-pump text-gold me-1"></i><%= car.getFuelType() %></span>
                                    <span class="spec-chip"><i class="bi bi-lightning-charge text-gold me-1"></i><%= car.getEngine() %></span>
                                </div>
                            </td>
                            <td>
                                <span class="text-gold fw-bold"><%= currencyFormat.format(car.getPricePerDay()) %> ₫</span>
                            </td>
                            <td>
                                <span class="lx-badge <%= statusBadge %>"><%= statusText %></span>
                                <div class="small text-muted-lx mt-1" style="max-width: 230px;">
                                    <i class="bi bi-calendar-wrench text-warning me-1"></i><%= car.getMaintenanceSchedule() %>
                                </div>
                            </td>
                            <td class="text-end">
                                <button type="button" class="lx-icon-btn me-1 maint-car-btn"
                                        data-id="<%= car.getId() %>"
                                        data-name="<%= car.getName() %>"
                                        data-status="<%= car.getStatus() %>"
                                        data-maint="<%= car.getMaintenanceSchedule() %>"
                                        title="Cập nhật Trạng thái & Lịch bảo dưỡng">
                                    <i class="bi bi-tools text-warning"></i>
                                </button>
                                <button type="button" class="lx-icon-btn me-1 edit-car-btn"
                                        data-id="<%= car.getId() %>"
                                        data-name="<%= car.getName() %>"
                                        data-brandid="<%= car.getBrandId() %>"
                                        data-category="<%= car.getCategory() %>"
                                        data-price="<%= (long)car.getPricePerDay() %>"
                                        data-status="<%= car.getStatus() %>"
                                        data-image="<%= car.getImageUrl() %>"
                                        data-description="<%= car.getDescription() %>"
                                        data-seats="<%= car.getSeats() %>"
                                        data-transmission="<%= car.getTransmission() %>"
                                        data-fuel="<%= car.getFuelType() %>"
                                        data-engine="<%= car.getEngine() %>"
                                        data-maint="<%= car.getMaintenanceSchedule() %>"
                                        title="Sửa thông tin & thông số kỹ thuật">
                                    <i class="bi bi-pencil"></i>
                                </button>
                                <button type="button" class="lx-icon-btn danger delete-car-btn"
                                        data-id="<%= car.getId() %>"
                                        data-name="<%= car.getName() %>"
                                        title="Xóa xe">
                                    <i class="bi bi-trash"></i>
                                </button>
                            </td>
                        </tr>
                        <%  }
                        } else { %>
                        <tr>
                            <td colspan="6" class="text-center py-5 text-muted-lx">Không tìm thấy xe nào phù hợp.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</main>

<!-- ================= MODAL THÊM XE MỚI (ĐẦY ĐỦ THÔNG SỐ & BẢO DƯỠNG) ================= -->
<div class="modal fade" id="addCarModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-plus-circle text-gold me-2"></i>Thêm mẫu xe mới & Cấu hình thông số kỹ thuật</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-cars" method="post">
                <input type="hidden" name="action" value="add">
                <div class="modal-body modal-body-lx">
                    <div class="row g-3 mb-3">
                        <div class="col-md-7">
                            <label class="lx-label">Tên xe <span class="text-danger">*</span></label>
                            <input type="text" class="lx-input" name="name" placeholder="VD: Rolls-Royce Ghost Extended" required>
                        </div>
                        <div class="col-md-5">
                            <label class="lx-label">Hãng sản xuất <span class="text-danger">*</span></label>
                            <select class="lx-input" name="brandId" required>
                                <% if (listBrands != null) { for (Brand b : listBrands) { %>
                                <option value="<%= b.getId() %>"><%= b.getName() %></option>
                                <% } } %>
                            </select>
                        </div>
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-4">
                            <label class="lx-label">Phân khúc <span class="text-danger">*</span></label>
                            <select class="lx-input" name="category" required>
                                <option value="Sedan">Sedan hạng sang</option>
                                <option value="SUV">SUV siêu sang</option>
                                <option value="Supercar">Siêu xe (Supercar)</option>
                                <option value="Coupe">Coupe thể thao</option>
                                <option value="Convertible">Mui trần</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="lx-label">Giá thuê / ngày (VNĐ) <span class="text-danger">*</span></label>
                            <input type="number" class="lx-input" name="pricePerDay" value="20000000" min="500000" step="500000" required>
                        </div>
                        <div class="col-md-4">
                            <label class="lx-label">Trạng thái xe <span class="text-danger">*</span></label>
                            <select class="lx-input" name="status" required>
                                <option value="1" selected>1. Available (Sẵn sàng)</option>
                                <option value="2">2. Renting (Đang cho thuê)</option>
                                <option value="3">3. Maintenance (Bảo dưỡng)</option>
                            </select>
                        </div>
                    </div>

                    <!-- Thông số kỹ thuật xe (Chức năng Admin #6) -->
                    <div class="p-3 rounded-3 mb-3" style="background: rgba(201,169,110,0.06); border: 1px dashed rgba(201,169,110,0.3);">
                        <div class="small text-gold fw-semibold mb-2"><i class="bi bi-sliders me-1"></i>Thông số kỹ thuật xe (Số chỗ, Hộp số, Nhiên liệu, Động cơ)</div>
                        <div class="row g-3">
                            <div class="col-md-3">
                                <label class="lx-label">Số chỗ ngồi</label>
                                <select class="lx-input" name="seats">
                                    <option value="2">2 chỗ</option>
                                    <option value="4" selected>4 chỗ VIP</option>
                                    <option value="5">5 chỗ</option>
                                    <option value="7">7 chỗ</option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <label class="lx-label">Hộp số</label>
                                <input type="text" class="lx-input" name="transmission" value="Tự động 8 cấp ZF" required>
                            </div>
                            <div class="col-md-3">
                                <label class="lx-label">Nhiên liệu</label>
                                <input type="text" class="lx-input" name="fuelType" value="Xăng RON 95-V" required>
                            </div>
                            <div class="col-md-3">
                                <label class="lx-label">Động cơ</label>
                                <input type="text" class="lx-input" name="engine" value="V12 6.75L Twin-Turbo" required>
                            </div>
                        </div>
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="lx-label">Đường dẫn hình ảnh xe (Image URL) <span class="text-danger">*</span></label>
                            <input type="text" class="lx-input" name="imageUrl" value="assets/images/cars/phantom.jpg" required>
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Lịch bảo dưỡng định kỳ (Chức năng #7)</label>
                            <input type="text" class="lx-input" name="maintenanceSchedule" value="Định kỳ: 20/11/2026 - Bảo dưỡng tiêu chuẩn hãng">
                        </div>
                    </div>

                    <div class="mb-2">
                        <label class="lx-label">Mô tả chi tiết & tiện nghi <span class="text-danger">*</span></label>
                        <textarea class="lx-input" name="description" rows="2" required>Động cơ V12 mạnh mẽ, khoang thương gia bọc da cao cấp, trần sao Starlight bespoke.</textarea>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold"><i class="bi bi-check2-circle me-1"></i> Lưu xe mới</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ================= MODAL CHỈNH SỬA XE & THÔNG SỐ KỸ THUẬT ================= -->
<div class="modal fade" id="editCarModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-pencil-square text-gold me-2"></i>Chỉnh sửa thông tin xe, Thông số kỹ thuật & Bảo dưỡng</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-cars" method="post">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="id" id="editId">
                <div class="modal-body modal-body-lx">
                    <div class="row g-3 mb-3">
                        <div class="col-md-7">
                            <label class="lx-label">Tên xe <span class="text-danger">*</span></label>
                            <input type="text" class="lx-input" name="name" id="editName" required>
                        </div>
                        <div class="col-md-5">
                            <label class="lx-label">Hãng sản xuất <span class="text-danger">*</span></label>
                            <select class="lx-input" name="brandId" id="editBrandId" required>
                                <% if (listBrands != null) { for (Brand b : listBrands) { %>
                                <option value="<%= b.getId() %>"><%= b.getName() %></option>
                                <% } } %>
                            </select>
                        </div>
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-4">
                            <label class="lx-label">Phân khúc <span class="text-danger">*</span></label>
                            <select class="lx-input" name="category" id="editCategory" required>
                                <option value="Sedan">Sedan</option>
                                <option value="SUV">SUV</option>
                                <option value="Supercar">Supercar</option>
                                <option value="Coupe">Coupe</option>
                                <option value="Convertible">Convertible</option>
                            </select>
                        </div>
                        <div class="col-md-4">
                            <label class="lx-label">Giá thuê / ngày (VNĐ) <span class="text-danger">*</span></label>
                            <input type="number" class="lx-input" name="pricePerDay" id="editPrice" min="500000" step="500000" required>
                        </div>
                        <div class="col-md-4">
                            <label class="lx-label">Trạng thái xe <span class="text-danger">*</span></label>
                            <select class="lx-input" name="status" id="editStatus" required>
                                <option value="1">1. Available (Sẵn sàng)</option>
                                <option value="2">2. Renting (Đang cho thuê)</option>
                                <option value="3">3. Maintenance (Bảo dưỡng)</option>
                            </select>
                        </div>
                    </div>

                    <!-- Thông số kỹ thuật xe -->
                    <div class="p-3 rounded-3 mb-3" style="background: rgba(201,169,110,0.06); border: 1px dashed rgba(201,169,110,0.3);">
                        <div class="small text-gold fw-semibold mb-2"><i class="bi bi-sliders me-1"></i>Thông số kỹ thuật xe (Chức năng #6)</div>
                        <div class="row g-3">
                            <div class="col-md-3">
                                <label class="lx-label">Số chỗ ngồi</label>
                                <input type="number" class="lx-input" name="seats" id="editSeats" min="2" max="16" required>
                            </div>
                            <div class="col-md-3">
                                <label class="lx-label">Hộp số</label>
                                <input type="text" class="lx-input" name="transmission" id="editTransmission" required>
                            </div>
                            <div class="col-md-3">
                                <label class="lx-label">Nhiên liệu</label>
                                <input type="text" class="lx-input" name="fuelType" id="editFuel" required>
                            </div>
                            <div class="col-md-3">
                                <label class="lx-label">Động cơ</label>
                                <input type="text" class="lx-input" name="engine" id="editEngine" required>
                            </div>
                        </div>
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="lx-label">Đường dẫn hình ảnh (Image URL)</label>
                            <input type="text" class="lx-input" name="imageUrl" id="editImageUrl" required>
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Lịch bảo dưỡng & Ghi chú kỹ thuật (Chức năng #7)</label>
                            <input type="text" class="lx-input" name="maintenanceSchedule" id="editMaint" required>
                        </div>
                    </div>

                    <div class="mb-2">
                        <label class="lx-label">Mô tả tiện nghi & thông số</label>
                        <textarea class="lx-input" name="description" id="editDescription" rows="2" required></textarea>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold"><i class="bi bi-save me-1"></i> Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ================= MODAL CẬP NHẬT NHANH TRẠNG THÁI & LỊCH BẢO DƯỠNG (Chức năng #7) ================= -->
<div class="modal fade" id="maintCarModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-tools text-warning me-2"></i>Quản lý Trạng thái & Lịch bảo dưỡng</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-cars" method="post">
                <input type="hidden" name="action" value="quickMaintenance">
                <input type="hidden" name="carId" id="maintCarId">
                <div class="modal-body modal-body-lx">
                    <div class="mb-3">
                        <label class="lx-label">Mẫu xe</label>
                        <input type="text" class="lx-input" id="maintCarName" readonly style="opacity:0.7;">
                    </div>
                    <div class="mb-3">
                        <label class="lx-label">Trạng thái vận hành (Available / Renting / Maintenance)</label>
                        <select class="lx-input" name="status" id="maintStatus">
                            <option value="1">1. Available – Sẵn sàng cho khách thuê</option>
                            <option value="2">2. Renting – Đang trong hợp đồng thuê</option>
                            <option value="3">3. Maintenance – Đưa vào xưởng bảo dưỡng</option>
                        </select>
                    </div>
                    <div class="mb-2">
                        <label class="lx-label">Lịch bảo dưỡng định kỳ / Nội dung bảo trì</label>
                        <textarea class="lx-input" name="maintenanceSchedule" id="maintSchedule" rows="3" placeholder="VD: Bảo dưỡng định kỳ ngày 20/11/2026 - Thay dầu máy & kiểm tra hệ thống phanh..."></textarea>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn-lx btn-lx-gold"><i class="bi bi-check2-circle me-1"></i> Cập nhật bảo dưỡng</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- ================= MODAL XÁC NHẬN XÓA XE ================= -->
<div class="modal fade" id="deleteCarModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx border-danger">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title text-danger"><i class="bi bi-exclamation-triangle-fill me-2"></i>Xác nhận xóa xe</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body modal-body-lx">
                <p>Bạn có chắc chắn muốn xóa xe <strong id="deleteCarName" class="text-gold"></strong> khỏi đội xe không?</p>
            </div>
            <div class="modal-footer modal-footer-lx">
                <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                <a href="#" id="confirmDeleteBtn" class="btn-lx" style="background:#e74c3c; color:#fff;"><i class="bi bi-trash me-1"></i> Đồng ý xóa</a>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const editModal = new bootstrap.Modal(document.getElementById('editCarModal'));
    document.querySelectorAll('.edit-car-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('editId').value = this.dataset.id;
            document.getElementById('editName').value = this.dataset.name;
            document.getElementById('editBrandId').value = this.dataset.brandid;
            document.getElementById('editCategory').value = this.dataset.category;
            document.getElementById('editPrice').value = this.dataset.price;
            document.getElementById('editStatus').value = this.dataset.status;
            document.getElementById('editImageUrl').value = this.dataset.image;
            document.getElementById('editDescription').value = this.dataset.description;
            document.getElementById('editSeats').value = this.dataset.seats || 4;
            document.getElementById('editTransmission').value = this.dataset.transmission || 'Tự động 8 cấp';
            document.getElementById('editFuel').value = this.dataset.fuel || 'Xăng RON 95-V';
            document.getElementById('editEngine').value = this.dataset.engine || 'V8 4.0L Twin-Turbo';
            document.getElementById('editMaint').value = this.dataset.maint || 'Bảo dưỡng định kỳ tiêu chuẩn hãng';
            editModal.show();
        });
    });

    const maintModal = new bootstrap.Modal(document.getElementById('maintCarModal'));
    document.querySelectorAll('.maint-car-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('maintCarId').value = this.dataset.id;
            document.getElementById('maintCarName').value = this.dataset.name;
            document.getElementById('maintStatus').value = this.dataset.status;
            document.getElementById('maintSchedule').value = this.dataset.maint || '';
            maintModal.show();
        });
    });

    const deleteModal = new bootstrap.Modal(document.getElementById('deleteCarModal'));
    document.querySelectorAll('.delete-car-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('deleteCarName').textContent = this.dataset.name + ' (#' + this.dataset.id + ')';
            document.getElementById('confirmDeleteBtn').href = 'admin-cars?action=delete&id=' + this.dataset.id;
            deleteModal.show();
        });
    });
</script>
</body>
</html>
