<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Booking" %>
<%@ page import="model.Account" %>
<%
    Account currentStaff = (Account) session.getAttribute("account");
    if (currentStaff == null || (currentStaff.getRole() != 1 && currentStaff.getRole() != 2)) {
        response.sendRedirect("login");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Booking> listBookings = (List<Booking>) request.getAttribute("listBookings");
    Integer pendingCount = (Integer) request.getAttribute("pendingCount");
    if (pendingCount == null) pendingCount = 0;

    String selectedStatus = (String) request.getAttribute("selectedStatus");
    if (selectedStatus == null) selectedStatus = "all";

    NumberFormat curFmt = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat dFmt = new SimpleDateFormat("dd/MM/yyyy");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Staff Portal – LUXE DRIVE</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <link href="css/admin.css?v=5" rel="stylesheet">
</head>
<body class="lx-admin">

<!-- Sidebar -->
<aside class="lx-sidebar" id="adminSidebar">
    <div class="lx-sidebar-head">
        <a href="staff-dashboard" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <small>Staff Portal</small>
    </div>
    <nav class="lx-side-nav">
        <div class="lx-side-label">Công việc của tôi</div>
        <a href="staff-dashboard" class="lx-side-link active"><i class="bi bi-calendar-check"></i> Xử lý đơn đặt xe <span class="badge-count" style="background:var(--lx-danger);color:#fff"><%= pendingCount %></span></a>
        <% if (currentStaff.getRole() == 1) { %>
        <a href="admin-dashboard" class="lx-side-link"><i class="bi bi-grid-1x2"></i> Admin Dashboard</a>
        <a href="admin-cars" class="lx-side-link"><i class="bi bi-car-front"></i> Quản lý đội xe</a>
        <% } %>
        <div class="lx-side-label mt-2">Hệ thống</div>
        <a href="profile" class="lx-side-link"><i class="bi bi-person"></i> Hồ sơ cá nhân</a>
        <a href="logout" class="lx-side-link text-danger"><i class="bi bi-box-arrow-right text-danger"></i> Đăng xuất</a>
    </nav>
    <div class="lx-sidebar-foot">
        <a href="home" class="lx-side-link mb-0"><i class="bi bi-box-arrow-left"></i> Về trang khách</a>
    </div>
</aside>
<div class="lx-sidebar-backdrop" id="sidebarBackdrop"></div>

<main class="lx-main">
    <!-- Topbar -->
    <header class="lx-topbar">
        <button class="lx-icon-btn d-lg-none" id="sidebarToggle"><i class="bi bi-list fs-5"></i></button>
        <div class="lx-topbar-search d-none d-md-block">
            <span class="text-soft small"><i class="bi bi-briefcase text-gold me-2"></i>Hệ thống điều phối đơn đặt xe LUXE DRIVE</span>
        </div>
        <div class="lx-topbar-actions">
            <div class="dropdown">
                <a href="#" class="d-flex align-items-center gap-2 text-decoration-none" data-bs-toggle="dropdown">
                    <span class="lx-avatar" style="width:36px;height:36px;font-size:15px;background:var(--lx-surface-3)">S</span>
                    <span class="text-soft small d-none d-sm-block"><%= currentStaff.getFullname() %></span>
                </a>
                <ul class="dropdown-menu dropdown-menu-end lx-dropdown">
                    <li><a class="dropdown-item" href="profile"><i class="bi bi-person"></i> Hồ sơ</a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item text-danger" href="logout"><i class="bi bi-box-arrow-right"></i> Đăng xuất</a></li>
                </ul>
            </div>
        </div>
    </header>

    <div class="lx-content">
        <div class="lx-content-head">
            <div>
                <h1>Xử lý đơn hàng &amp; Hợp đồng thuê xe</h1>
                <p>Danh sách các đơn đặt xe cần xác nhận đặt cọc, kiểm duyệt Hợp đồng (Điện tử / Bản giấy), bàn giao xe hoặc hoàn tất hành trình.</p>
            </div>
        </div>

        <% if ("RequireContract".equals(request.getParameter("msg"))) { %>
        <div class="lx-panel mb-4" style="border-color: #e74c3c; background: rgba(231,76,60,0.16);">
            <div class="d-flex align-items-center gap-3">
                <i class="bi bi-shield-exclamation fs-2 text-danger"></i>
                <div>
                    <h5 class="mb-1 text-white">CHỐT CHẶN AN TOÀN PHÁP LÝ: Chưa thể bàn giao xe cho đơn #BK-<%= request.getParameter("id") %>!</h5>
                    <p class="small text-secondary mb-0">
                        Đơn hàng này <strong class="text-danger">chưa có Hợp đồng thuê xe (Điện tử hoặc Bản giấy)</strong> được xác nhận. Để tránh rủi ro mất mát tài sản xe hạng sang, vui lòng bấm nút <strong class="text-warning">"Duyệt HĐ"</strong> (sau khi khách ký E-Contract hoặc thu Hợp đồng giấy + đối chiếu CCCD/GPLX gốc) trước khi bấm <strong>Giao xe</strong>!
                    </p>
                </div>
            </div>
        </div>
        <% } else if ("ContractVerified".equals(request.getParameter("msg"))) { %>
        <div class="lx-panel mb-4" style="border-color: #6faf8b; background: rgba(111,175,139,0.15);">
            <div class="d-flex align-items-center gap-3">
                <i class="bi bi-file-earmark-check-fill fs-2" style="color:#6faf8b;"></i>
                <div>
                    <h5 class="mb-1 text-white">Đã xác thực Hợp đồng thuê xe cho đơn #BK-<%= request.getParameter("id") %>!</h5>
                    <p class="small text-secondary mb-0">
                        Hợp đồng pháp lý đã được cập nhật trạng thái <strong class="text-success">Hợp lệ (VERIFIED)</strong>. Hiện tại bạn đã có thể bấm <strong>Giao xe</strong> cho khách hàng.
                    </p>
                </div>
            </div>
        </div>
        <% } %>

        <div class="row g-4">
            <div class="col-12 reveal">
                <!-- Filters -->
                <div class="lx-panel mb-4">
                    <form action="staff-dashboard" method="get" class="row g-3 align-items-end">
                        <div class="col-md-4">
                            <label class="form-label text-soft small">Trạng thái đơn thuê</label>
                            <select class="lx-input" name="status">
                                <option value="all" <%= "all".equals(selectedStatus) ? "selected" : "" %>>Tất cả đơn đặt xe</option>
                                <option value="1" <%= "1".equals(selectedStatus) ? "selected" : "" %>>1. Chờ duyệt</option>
                                <option value="2" <%= "2".equals(selectedStatus) ? "selected" : "" %>>2. Đã cọc - Chờ giao xe</option>
                                <option value="3" <%= "3".equals(selectedStatus) ? "selected" : "" %>>3. Đang thuê</option>
                                <option value="4" <%= "4".equals(selectedStatus) ? "selected" : "" %>>4. Hoàn thành</option>
                                <option value="5" <%= "5".equals(selectedStatus) ? "selected" : "" %>>5. Đã hủy</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <button type="submit" class="btn-lx btn-lx-gold w-100"><i class="bi bi-funnel me-1"></i> Lọc đơn</button>
                        </div>
                        <div class="col-md-2">
                            <a href="staff-dashboard" class="btn-lx btn-lx-outline w-100 justify-content-center">Đặt lại</a>
                        </div>
                    </form>
                </div>

                <!-- Bảng -->
                <div class="lx-panel p-0 overflow-hidden">
                    <div class="lx-table-wrap">
                        <table class="lx-table mb-0">
                            <thead>
                                <tr>
                                    <th>Mã đơn &amp; Mã HĐ</th>
                                    <th>Khách hàng &amp; CCCD</th>
                                    <th>Xe thuê &amp; Tổng tiền</th>
                                    <th>Lịch trình</th>
                                    <th>Trạng thái &amp; Hợp đồng</th>
                                    <th class="text-end">Thao tác điều phối</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (listBookings != null && !listBookings.isEmpty()) {
                                    for (Booking bk : listBookings) {
                                        String badgeClass = "lx-badge-pending";
                                        String statusText = "Chờ xác nhận";
                                        if (bk.getStatus() == 2) {
                                            badgeClass = "lx-badge-paid";
                                            statusText = "Đã cọc 30%";
                                        } else if (bk.getStatus() == 3) {
                                            badgeClass = "lx-badge-renting";
                                            statusText = "Đang thuê";
                                        } else if (bk.getStatus() == 4) {
                                            badgeClass = "lx-badge-completed";
                                            statusText = "Hoàn thành";
                                        } else if (bk.getStatus() == 5) {
                                            badgeClass = "lx-badge-danger";
                                            statusText = "Đã hủy";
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
                                        <small class="text-muted-lx"><%= bk.getCustomerPhone() != null ? bk.getCustomerPhone() : "" %></small>
                                        <% if (bk.getIdCard() != null && !bk.getIdCard().isEmpty()) { %>
                                            <br><small class="text-gold font-monospace" style="font-size:11px;">CCCD: <%= bk.getIdCard() %></small>
                                        <% } %>
                                    </td>
                                    <td>
                                        <strong class="strong"><%= bk.getCarName() != null ? bk.getCarName() : ("Xe #" + bk.getCarId()) %></strong><br>
                                        <small class="text-gold fw-semibold"><%= curFmt.format(bk.getTotalAmount()) %> ₫</small>
                                        <span class="badge bg-dark border border-secondary ms-1" style="font-size:10px;"><%= "ONLINE".equalsIgnoreCase(bk.getPaymentMethod()) ? "Online QR" : "Tiền mặt" %></span>
                                    </td>
                                    <td>
                                        <%= bk.getStartDate() != null ? dFmt.format(bk.getStartDate()) : "" %> - <%= bk.getEndDate() != null ? dFmt.format(bk.getEndDate()) : "" %><br>
                                        <small class="text-muted-lx">Tạo: <%= bk.getCreatedAt() != null ? dFmt.format(bk.getCreatedAt()) : "" %></small>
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
                                        <div class="d-inline-flex gap-1 flex-wrap justify-content-end">
                                            <a href="booking-detail?id=<%= bk.getId() %>#contractSection" class="btn btn-sm btn-outline-light" title="Xem Hợp đồng & Chi tiết đơn">
                                                <i class="bi bi-file-earmark-medical"></i> HĐ
                                            </a>
                                            <% if (!"VERIFIED".equalsIgnoreCase(cStatus) && bk.getStatus() != 5) { %>
                                            <form action="staff-dashboard" method="post" class="d-inline">
                                                <input type="hidden" name="action" value="verifyContract">
                                                <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                                <button type="submit" class="btn btn-sm btn-outline-info" title="Xác nhận Hợp đồng Điện tử / Hợp đồng giấy hợp lệ">
                                                    <i class="bi bi-shield-check me-1"></i>Duyệt HĐ
                                                </button>
                                            </form>
                                            <% } %>
                                            <% if (bk.getStatus() == 1) { %>
                                            <form action="staff-dashboard" method="post" class="d-inline">
                                                <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                                <input type="hidden" name="newStatus" value="2">
                                                <button type="submit" class="btn btn-sm btn-outline-success" title="Xác nhận đã nhận cọc"><i class="bi bi-check2-circle me-1"></i>Duyệt cọc</button>
                                            </form>
                                            <form action="staff-dashboard" method="post" class="d-inline" onsubmit="return confirm('Xác nhận hủy đơn #BK-<%= bk.getId() %>?');">
                                                <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                                <input type="hidden" name="newStatus" value="5">
                                                <button type="submit" class="btn btn-sm btn-outline-danger" title="Hủy đơn"><i class="bi bi-x-lg"></i></button>
                                            </form>
                                            <% } else if (bk.getStatus() == 2) { %>
                                            <form action="staff-dashboard" method="post" class="d-inline">
                                                <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                                <input type="hidden" name="newStatus" value="3">
                                                <button type="submit" class="btn btn-sm btn-outline-warning" title="Bàn giao xe cho khách (Yêu cầu đã ký/duyệt Hợp đồng)"><i class="bi bi-car-front me-1"></i>Giao xe</button>
                                            </form>
                                            <% } else if (bk.getStatus() == 3) { %>
                                            <form action="staff-dashboard" method="post" class="d-inline">
                                                <input type="hidden" name="bookingId" value="<%= bk.getId() %>">
                                                <input type="hidden" name="newStatus" value="4">
                                                <button type="submit" class="btn btn-sm btn-outline-info" title="Nhận lại xe & Hoàn tất đơn"><i class="bi bi-box-arrow-in-right me-1"></i>Nhận trả xe</button>
                                            </form>
                                            <% } else { %>
                                            <span class="small text-muted-lx">Đã đóng</span>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <%  }
                                   } else { %>
                                <tr>
                                    <td colspan="6" class="text-center py-5 text-muted-lx">
                                        Không có đơn đặt xe nào trong danh sách.
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const toggle = document.getElementById('sidebarToggle');
    const sidebar = document.getElementById('adminSidebar');
    const backdrop = document.getElementById('sidebarBackdrop');

    const toggleSidebar = () => {
        sidebar.classList.toggle('is-open');
        backdrop.classList.toggle('is-open');
    };

    if (toggle && sidebar && backdrop) {
        toggle.addEventListener('click', toggleSidebar);
        backdrop.addEventListener('click', toggleSidebar);
    }

    document.querySelectorAll('.reveal').forEach(el => {
        setTimeout(() => el.classList.add('is-visible'), 100);
    });
</script>
</body>
</html>
