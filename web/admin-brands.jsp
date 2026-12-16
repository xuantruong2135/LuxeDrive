<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Account" %>
<%@ page import="model.Brand" %>
<%@ page import="model.Car" %>
<%@ page import="model.ServiceAddon" %>
<%
    Account currentAdmin = (Account) session.getAttribute("account");
    if (currentAdmin == null || currentAdmin.getRole() != 1) {
        response.sendRedirect("login?error=AccessDenied");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Brand> listBrands = (List<Brand>) request.getAttribute("listBrands");
    @SuppressWarnings("unchecked")
    List<ServiceAddon> listAddons = (List<ServiceAddon>) request.getAttribute("listAddons");
    @SuppressWarnings("unchecked")
    List<Car> listCars = (List<Car>) request.getAttribute("listCars");

    NumberFormat curFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Hãng Xe, Phân Khúc & Dịch Vụ Đi Kèm – LUXE DRIVE Admin</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <link href="css/admin.css?v=5" rel="stylesheet">
    <style>
        .modal-content-lx { background: #141417; border: 1px solid var(--lx-border-strong); color: var(--lx-text); border-radius: var(--lx-radius-lg); }
        .modal-header-lx { border-bottom: 1px solid var(--lx-border); padding: 18px 24px; }
        .modal-body-lx { padding: 22px 24px; }
        .modal-footer-lx { border-top: 1px solid var(--lx-border); padding: 14px 24px; }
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
        <a href="admin-cars" class="lx-side-link"><i class="bi bi-car-front"></i> Quản lý đội xe & Bảo dưỡng</a>
        <a href="admin-brands" class="lx-side-link active"><i class="bi bi-tags"></i> Hãng xe, Phân khúc & Dịch vụ</a>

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

<main class="lx-main">
    <header class="lx-topbar">
        <div class="lx-topbar-search">
            <span class="text-soft small"><i class="bi bi-tags text-gold me-2"></i>Quản lý Danh mục Hãng xe (Brand), Phân khúc & Dịch vụ đi kèm</span>
        </div>
        <div class="lx-topbar-actions">
            <span class="badge bg-dark border border-secondary text-soft px-3 py-2">Admin: <strong><%= currentAdmin.getFullname() %></strong></span>
            <a href="logout" class="btn-lx btn-lx-outline btn-lx-sm">Thoát</a>
        </div>
    </header>

    <div class="lx-content">
        <div class="lx-content-head">
            <div>
                <h1>Quản lý Hãng xe, Phân khúc & Dịch vụ đi kèm</h1>
                <p>Chức năng quản trị danh mục hãng xe (Rolls-Royce, Porsche, Bentley...) và bảng giá dịch vụ đi kèm (Tài xế riêng, Bảo hiểm VIP, Giao xe tận nơi)</p>
            </div>
            <div class="d-flex gap-2">
                <button type="button" class="btn-lx btn-lx-outline" data-bs-toggle="modal" data-bs-target="#addBrandModal">
                    <i class="bi bi-plus-circle me-1"></i> Thêm Hãng xe
                </button>
                <button type="button" class="btn-lx btn-lx-gold" data-bs-toggle="modal" data-bs-target="#addAddonModal">
                    <i class="bi bi-shield-plus me-1"></i> Thêm Dịch vụ đi kèm
                </button>
            </div>
        </div>

        <% if (msg != null) { %>
        <div class="alert alert-success bg-transparent border-success text-success mb-4">
            <i class="bi bi-check-circle-fill me-2"></i> Thao tác cập nhật danh mục Hãng xe / Dịch vụ đi kèm thành công!
        </div>
        <% } %>
        <% if ("BrandInUse".equals(error)) { %>
        <div class="alert alert-danger bg-transparent border-danger text-danger mb-4">
            <i class="bi bi-exclamation-triangle-fill me-2"></i> Không thể xóa hãng xe này vì đang có xe thuộc hãng trong hệ thống!
        </div>
        <% } %>

        <div class="row g-4">
            <!-- ================= 1. QUẢN LÝ DANH MỤC HÃNG XE (Chức năng Admin #3) ================= -->
            <div class="col-lg-5">
                <div class="lx-panel p-0 overflow-hidden h-100">
                    <div class="p-4 d-flex justify-content-between align-items-center border-bottom border-secondary border-opacity-25">
                        <h2 class="h5 mb-0"><i class="bi bi-award text-gold me-2"></i>Danh mục Hãng xe (Brand)</h2>
                        <span class="badge bg-dark border border-secondary"><%= listBrands != null ? listBrands.size() : 0 %> hãng</span>
                    </div>
                    <div class="lx-table-wrap">
                        <table class="lx-table mb-0">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Tên Hãng xe</th>
                                    <th class="text-center">Số xe</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (listBrands != null) {
                                    for (Brand b : listBrands) {
                                        int carCnt = 0;
                                        if (listCars != null) {
                                            for (Car c : listCars) {
                                                if (c.getBrandId() == b.getId()) carCnt++;
                                            }
                                        }
                                %>
                                <tr>
                                    <td class="code">#<%= b.getId() %></td>
                                    <td>
                                        <strong class="text-white"><%= b.getName() %></strong>
                                        <div class="small text-muted-lx"><%= b.getLogoUrl() != null ? b.getLogoUrl() : "" %></div>
                                    </td>
                                    <td class="text-center"><span class="badge bg-dark border border-secondary text-gold"><%= carCnt %> xe</span></td>
                                    <td class="text-end">
                                        <button type="button" class="lx-icon-btn me-1 edit-brand-btn"
                                                data-id="<%= b.getId() %>"
                                                data-name="<%= b.getName() %>"
                                                data-logo="<%= b.getLogoUrl() != null ? b.getLogoUrl() : "" %>"
                                                title="Sửa hãng xe">
                                            <i class="bi bi-pencil"></i>
                                        </button>
                                        <a href="admin-brands?action=deleteBrand&id=<%= b.getId() %>"
                                           class="lx-icon-btn danger"
                                           onclick="return confirm('Xác nhận xóa hãng xe <%= b.getName() %>?');"
                                           title="Xóa hãng xe">
                                            <i class="bi bi-trash"></i>
                                        </a>
                                    </td>
                                </tr>
                                <%  }
                                   } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- ================= 2. QUẢN LÝ PHÂN KHÚC XE & DỊCH VỤ ĐI KÈM (Chức năng Admin #5) ================= -->
            <div class="col-lg-7">
                <!-- Thống kê Phân khúc xe -->
                <div class="lx-panel mb-4">
                    <h2 class="h5 mb-3"><i class="bi bi-diagram-3 text-gold me-2"></i>Quản lý Phân khúc xe trong hệ thống</h2>
                    <%
                        int sedanCnt = 0, suvCnt = 0, supercarCnt = 0, coupeCnt = 0;
                        if (listCars != null) {
                            for (Car c : listCars) {
                                String cat = c.getCategory() != null ? c.getCategory() : "";
                                if ("Sedan".equalsIgnoreCase(cat)) sedanCnt++;
                                else if ("SUV".equalsIgnoreCase(cat)) suvCnt++;
                                else if ("Supercar".equalsIgnoreCase(cat)) supercarCnt++;
                                else coupeCnt++;
                            }
                        }
                    %>
                    <div class="row g-3">
                        <div class="col-6 col-sm-3">
                            <div class="p-3 rounded-3 text-center" style="background:rgba(255,255,255,0.04);border:1px solid rgba(201,169,110,0.25);">
                                <div class="text-gold fw-bold fs-4"><%= sedanCnt %> xe</div>
                                <div class="small text-soft">Sedan hạng sang</div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="p-3 rounded-3 text-center" style="background:rgba(255,255,255,0.04);border:1px solid rgba(201,169,110,0.25);">
                                <div class="text-gold fw-bold fs-4"><%= suvCnt %> xe</div>
                                <div class="small text-soft">SUV siêu sang</div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="p-3 rounded-3 text-center" style="background:rgba(255,255,255,0.04);border:1px solid rgba(201,169,110,0.25);">
                                <div class="text-gold fw-bold fs-4"><%= supercarCnt %> xe</div>
                                <div class="small text-soft">Siêu xe (Supercar)</div>
                            </div>
                        </div>
                        <div class="col-6 col-sm-3">
                            <div class="p-3 rounded-3 text-center" style="background:rgba(255,255,255,0.04);border:1px solid rgba(201,169,110,0.25);">
                                <div class="text-gold fw-bold fs-4"><%= coupeCnt %> xe</div>
                                <div class="small text-soft">Coupe / Mui trần</div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Bảng Dịch vụ đi kèm (Tài xế riêng, Bảo hiểm thân vỏ, Giao xe tận nơi, Xe cưới) -->
                <div class="lx-panel p-0 overflow-hidden">
                    <div class="p-4 d-flex justify-content-between align-items-center border-bottom border-secondary border-opacity-25">
                        <h2 class="h5 mb-0"><i class="bi bi-shield-check text-gold me-2"></i>Danh mục Dịch vụ đi kèm (Tài xế, Bảo hiểm...)</h2>
                        <span class="badge bg-dark border border-secondary"><%= listAddons != null ? listAddons.size() : 0 %> gói dịch vụ</span>
                    </div>
                    <div class="lx-table-wrap">
                        <table class="lx-table mb-0">
                            <thead>
                                <tr>
                                    <th>Mã</th>
                                    <th>Tên dịch vụ đi kèm</th>
                                    <th>Đơn giá phụ phí</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (listAddons != null) {
                                    for (ServiceAddon s : listAddons) { %>
                                <tr>
                                    <td class="code"><%= s.getCode() %></td>
                                    <td>
                                        <strong class="text-white"><%= s.getName() %></strong>
                                        <div class="small text-muted-lx"><%= s.getDescription() %></div>
                                    </td>
                                    <td>
                                        <strong class="text-gold"><%= curFmt.format(s.getPrice()) %> ₫</strong>
                                        <span class="small text-secondary">/ <%= s.getUnit() %></span>
                                    </td>
                                    <td>
                                        <% if (s.getStatus() == 1) { %>
                                            <span class="lx-badge lx-badge-completed">Đang cung cấp</span>
                                        <% } else { %>
                                            <span class="lx-badge lx-badge-danger">Tạm ngưng</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end">
                                        <button type="button" class="lx-icon-btn me-1 edit-addon-btn"
                                                data-id="<%= s.getId() %>"
                                                data-code="<%= s.getCode() %>"
                                                data-name="<%= s.getName() %>"
                                                data-price="<%= (long)s.getPrice() %>"
                                                data-unit="<%= s.getUnit() %>"
                                                data-desc="<%= s.getDescription() %>"
                                                data-status="<%= s.getStatus() %>"
                                                title="Chỉnh sửa gói dịch vụ">
                                            <i class="bi bi-pencil"></i>
                                        </button>
                                        <a href="admin-brands?action=deleteAddon&id=<%= s.getId() %>"
                                           class="lx-icon-btn danger"
                                           onclick="return confirm('Xác nhận xóa gói dịch vụ <%= s.getName() %>?');"
                                           title="Xóa dịch vụ">
                                            <i class="bi bi-trash"></i>
                                        </a>
                                    </td>
                                </tr>
                                <%  }
                                   } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<!-- Modal Thêm Hãng xe -->
<div class="modal fade" id="addBrandModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-plus-circle text-gold me-2"></i>Thêm Hãng xe mới</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-brands" method="post">
                <input type="hidden" name="action" value="addBrand">
                <div class="modal-body modal-body-lx">
                    <div class="mb-3">
                        <label class="lx-label">Tên hãng xe <span class="text-danger">*</span></label>
                        <input type="text" name="name" class="lx-input" placeholder="VD: Ferrari, Aston Martin, Maserati..." required>
                    </div>
                    <div class="mb-2">
                        <label class="lx-label">Đường dẫn Logo (Tùy chọn)</label>
                        <input type="text" name="logoUrl" class="lx-input" value="assets/images/brands/rolls-royce.svg">
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold">Lưu hãng xe</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Sửa Hãng xe -->
<div class="modal fade" id="editBrandModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-pencil-square text-gold me-2"></i>Cập nhật Hãng xe</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-brands" method="post">
                <input type="hidden" name="action" value="updateBrand">
                <input type="hidden" name="id" id="editBrandId">
                <div class="modal-body modal-body-lx">
                    <div class="mb-3">
                        <label class="lx-label">Tên hãng xe <span class="text-danger">*</span></label>
                        <input type="text" name="name" id="editBrandName" class="lx-input" required>
                    </div>
                    <div class="mb-2">
                        <label class="lx-label">Đường dẫn Logo</label>
                        <input type="text" name="logoUrl" id="editBrandLogo" class="lx-input">
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Thêm Dịch vụ đi kèm -->
<div class="modal fade" id="addAddonModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-shield-plus text-gold me-2"></i>Thêm Dịch vụ đi kèm mới</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-brands" method="post">
                <input type="hidden" name="action" value="addAddon">
                <div class="modal-body modal-body-lx">
                    <div class="row g-3 mb-3">
                        <div class="col-md-5">
                            <label class="lx-label">Mã dịch vụ (Code)</label>
                            <input type="text" name="code" class="lx-input" placeholder="VD: BODYGUARD" required>
                        </div>
                        <div class="col-md-7">
                            <label class="lx-label">Tên gói dịch vụ</label>
                            <input type="text" name="name" class="lx-input" placeholder="VD: Vệ sĩ hộ tống VIP" required>
                        </div>
                    </div>
                    <div class="row g-3 mb-3">
                        <div class="col-md-5">
                            <label class="lx-label">Đơn giá (VNĐ)</label>
                            <input type="number" name="price" class="lx-input" value="2000000" min="100000" step="100000" required>
                        </div>
                        <div class="col-md-4">
                            <label class="lx-label">Đơn vị tính</label>
                            <select name="unit" class="lx-input">
                                <option value="Theo ngày">Theo ngày</option>
                                <option value="Theo lượt">Theo lượt</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label class="lx-label">Trạng thái</label>
                            <select name="status" class="lx-input">
                                <option value="1">Hoạt động</option>
                                <option value="0">Tạm ngưng</option>
                            </select>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="lx-label">Mô tả quyền lợi</label>
                        <textarea name="description" class="lx-input" rows="2" required></textarea>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold">Lưu dịch vụ</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Sửa Dịch vụ đi kèm -->
<div class="modal fade" id="editAddonModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-pencil-square text-gold me-2"></i>Cập nhật Dịch vụ đi kèm</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-brands" method="post">
                <input type="hidden" name="action" value="updateAddon">
                <input type="hidden" name="id" id="editAddonId">
                <div class="modal-body modal-body-lx">
                    <div class="row g-3 mb-3">
                        <div class="col-md-5">
                            <label class="lx-label">Mã dịch vụ</label>
                            <input type="text" name="code" id="editAddonCode" class="lx-input" required>
                        </div>
                        <div class="col-md-7">
                            <label class="lx-label">Tên gói dịch vụ</label>
                            <input type="text" name="name" id="editAddonName" class="lx-input" required>
                        </div>
                    </div>
                    <div class="row g-3 mb-3">
                        <div class="col-md-5">
                            <label class="lx-label">Đơn giá (VNĐ)</label>
                            <input type="number" name="price" id="editAddonPrice" class="lx-input" required>
                        </div>
                        <div class="col-md-4">
                            <label class="lx-label">Đơn vị tính</label>
                            <select name="unit" id="editAddonUnit" class="lx-input">
                                <option value="Theo ngày">Theo ngày</option>
                                <option value="Theo lượt">Theo lượt</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label class="lx-label">Trạng thái</label>
                            <select name="status" id="editAddonStatus" class="lx-input">
                                <option value="1">Hoạt động</option>
                                <option value="0">Tạm ngưng</option>
                            </select>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="lx-label">Mô tả quyền lợi</label>
                        <textarea name="description" id="editAddonDesc" class="lx-input" rows="2" required></textarea>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold">Lưu thay đổi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const editBrandModal = new bootstrap.Modal(document.getElementById('editBrandModal'));
    document.querySelectorAll('.edit-brand-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('editBrandId').value = this.dataset.id;
            document.getElementById('editBrandName').value = this.dataset.name;
            document.getElementById('editBrandLogo').value = this.dataset.logo;
            editBrandModal.show();
        });
    });

    const editAddonModal = new bootstrap.Modal(document.getElementById('editAddonModal'));
    document.querySelectorAll('.edit-addon-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('editAddonId').value = this.dataset.id;
            document.getElementById('editAddonCode').value = this.dataset.code;
            document.getElementById('editAddonName').value = this.dataset.name;
            document.getElementById('editAddonPrice').value = this.dataset.price;
            document.getElementById('editAddonUnit').value = this.dataset.unit;
            document.getElementById('editAddonDesc').value = this.dataset.desc;
            document.getElementById('editAddonStatus').value = this.dataset.status;
            editAddonModal.show();
        });
    });
</script>
</body>
</html>
