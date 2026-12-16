<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Account" %>
<%
    Account currentAdmin = (Account) session.getAttribute("account");
    if (currentAdmin == null || currentAdmin.getRole() != 1) {
        response.sendRedirect("login?error=AccessDenied");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Account> listUsers = (List<Account>) request.getAttribute("listUsers");
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";
    Integer selectedRole = (Integer) request.getAttribute("selectedRole");

    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản Lý Tài Khoản & Phân Quyền Hệ Thống – LUXE DRIVE Admin</title>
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
        <a href="admin-brands" class="lx-side-link"><i class="bi bi-tags"></i> Hãng xe, Phân khúc & Dịch vụ</a>

        <div class="lx-side-label mt-2">Vận hành & Khách hàng</div>
        <a href="admin-dashboard#bookingManageSection" class="lx-side-link"><i class="bi bi-calendar-check"></i> Duyệt & Xử lý đơn thuê</a>
        <a href="admin-reviews" class="lx-side-link"><i class="bi bi-chat-heart"></i> Duyệt & Phản hồi đánh giá</a>
        <a href="admin-users" class="lx-side-link active"><i class="bi bi-people"></i> Tài khoản & Phân quyền</a>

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
            <span class="text-soft small"><i class="bi bi-people text-gold me-2"></i>Quản lý Tài khoản Người dùng & Phân quyền Hệ thống (Admin / Staff / Customer)</span>
        </div>
        <div class="lx-topbar-actions">
            <span class="badge bg-dark border border-secondary text-soft px-3 py-2">Admin: <strong><%= currentAdmin.getFullname() %></strong></span>
            <a href="logout" class="btn-lx btn-lx-outline btn-lx-sm">Thoát</a>
        </div>
    </header>

    <div class="lx-content">
        <div class="lx-content-head">
            <div>
                <h1>Quản lý Tài khoản & Phân quyền (Admin / Staff / Customer)</h1>
                <p>Cấp quyền truy cập hệ thống, cập nhật thông tin GPLX khách hàng hoặc khởi tạo nhân sự mới</p>
            </div>
            <button type="button" class="btn-lx btn-lx-gold" data-bs-toggle="modal" data-bs-target="#addUserModal">
                <i class="bi bi-person-plus-fill me-1"></i> Thêm tài khoản mới
            </button>
        </div>

        <% if (msg != null) { %>
        <div class="alert alert-success bg-transparent border-success text-success mb-4">
            <i class="bi bi-check-circle-fill me-2"></i> Đã cập nhật thông tin tài khoản & phân quyền thành công!
        </div>
        <% } %>
        <% if (error != null) { %>
        <div class="alert alert-danger bg-transparent border-danger text-danger mb-4">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <%= "CannotDeleteSelf".equals(error) ? "Không thể tự xóa tài khoản Quản trị viên đang đăng nhập!" : ("AccountHasBookings".equals(error) ? "Tài khoản này đã có lịch sử đơn đặt xe nên không thể xóa!" : "Tên đăng nhập đã tồn tại hoặc dữ liệu không hợp lệ!") %>
        </div>
        <% } %>

        <!-- Bộ lọc -->
        <div class="lx-panel mb-4 p-3">
            <form action="admin-users" method="get" class="row g-3 align-items-center">
                <div class="col-md-6">
                    <div class="lx-input-icon">
                        <i class="bi bi-search"></i>
                        <input type="text" name="keyword" class="lx-input" value="<%= keyword %>" placeholder="Tìm theo họ tên, username, email hoặc số điện thoại...">
                    </div>
                </div>
                <div class="col-md-4">
                    <select name="role" class="lx-input">
                        <option value="">-- Tất cả Phân quyền (Role) --</option>
                        <option value="1" <%= (selectedRole != null && selectedRole == 1) ? "selected" : "" %>>Role 1: Quản trị viên (Admin)</option>
                        <option value="2" <%= (selectedRole != null && selectedRole == 2) ? "selected" : "" %>>Role 2: Nhân viên điều phối (Staff)</option>
                        <option value="3" <%= (selectedRole != null && selectedRole == 3) ? "selected" : "" %>>Role 3: Khách hàng thuê xe (Customer)</option>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn-lx btn-lx-gold btn-lx-sm flex-fill">Lọc</button>
                    <a href="admin-users" class="btn-lx btn-lx-outline btn-lx-sm"><i class="bi bi-arrow-counterclockwise"></i></a>
                </div>
            </form>
        </div>

        <!-- Bảng tài khoản -->
        <div class="lx-panel p-0 overflow-hidden">
            <div class="lx-table-wrap">
                <table class="lx-table mb-0">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Tài khoản (Username)</th>
                            <th>Họ và tên</th>
                            <th>Liên hệ (SĐT & Email)</th>
                            <th>Giấy phép lái xe (GPLX)</th>
                            <th>Phân quyền (Role)</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (listUsers != null && !listUsers.isEmpty()) {
                            for (Account u : listUsers) { %>
                        <tr>
                            <td class="code">#<%= u.getId() %></td>
                            <td><strong class="text-gold font-monospace">@<%= u.getUsername() %></strong></td>
                            <td><strong class="text-white"><%= u.getFullname() %></strong></td>
                            <td>
                                <div><i class="bi bi-telephone text-gold me-1"></i><%= u.getPhone() %></div>
                                <div class="small text-muted-lx"><i class="bi bi-envelope me-1"></i><%= u.getEmail() %></div>
                            </td>
                            <td>
                                <% if (u.getDriverLicense() != null && !u.getDriverLicense().trim().isEmpty()) { %>
                                    <span class="badge bg-dark border border-success text-success font-monospace"><i class="bi bi-card-heading me-1"></i><%= u.getDriverLicense() %></span>
                                <% } else { %>
                                    <span class="small text-muted-lx">Chưa cập nhật</span>
                                <% } %>
                            </td>
                            <td>
                                <% if (u.getRole() == 1) { %>
                                    <span class="lx-badge lx-badge-danger"><i class="bi bi-shield-lock-fill me-1"></i>Admin (Quản trị)</span>
                                <% } else if (u.getRole() == 2) { %>
                                    <span class="lx-badge lx-badge-paid"><i class="bi bi-briefcase-fill me-1"></i>Staff (Nhân viên)</span>
                                <% } else { %>
                                    <span class="lx-badge lx-badge-completed"><i class="bi bi-person-check-fill me-1"></i>Customer (Khách hàng)</span>
                                <% } %>
                            </td>
                            <td class="text-end">
                                <button type="button" class="lx-icon-btn me-1 edit-user-btn"
                                        data-id="<%= u.getId() %>"
                                        data-username="<%= u.getUsername() %>"
                                        data-fullname="<%= u.getFullname() %>"
                                        data-phone="<%= u.getPhone() %>"
                                        data-email="<%= u.getEmail() %>"
                                        data-role="<%= u.getRole() %>"
                                        data-gplx="<%= u.getDriverLicense() != null ? u.getDriverLicense() : "" %>"
                                        title="Sửa thông tin & Phân quyền">
                                    <i class="bi bi-pencil-square"></i>
                                </button>
                                <% if (u.getId() != currentAdmin.getId()) { %>
                                <a href="admin-users?action=delete&id=<%= u.getId() %>"
                                   class="lx-icon-btn danger"
                                   onclick="return confirm('Xác nhận xóa tài khoản @<%= u.getUsername() %>?');"
                                   title="Xóa tài khoản">
                                    <i class="bi bi-trash"></i>
                                </a>
                                <% } %>
                            </td>
                        </tr>
                        <%  }
                           } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</main>

<!-- Modal Thêm Tài khoản -->
<div class="modal fade" id="addUserModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-person-plus text-gold me-2"></i>Tạo tài khoản mới & Cấp quyền</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-users" method="post">
                <input type="hidden" name="action" value="addUser">
                <div class="modal-body modal-body-lx">
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="lx-label">Tên đăng nhập (Username)</label>
                            <input type="text" name="username" class="lx-input" required>
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Mật khẩu khởi tạo</label>
                            <input type="text" name="password" class="lx-input" value="123456" required>
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="lx-label">Họ và tên đầy đủ</label>
                        <input type="text" name="fullname" class="lx-input" required>
                    </div>
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="lx-label">Số điện thoại</label>
                            <input type="text" name="phone" class="lx-input" required>
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Email</label>
                            <input type="email" name="email" class="lx-input" required>
                        </div>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="lx-label">Phân quyền hệ thống (Role)</label>
                            <select name="role" class="lx-input">
                                <option value="3" selected>3 - Customer (Khách hàng)</option>
                                <option value="2">2 - Staff (Nhân viên điều phối)</option>
                                <option value="1">1 - Admin (Quản trị viên)</option>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Số GPLX (Nếu có)</label>
                            <input type="text" name="driverLicense" class="lx-input" placeholder="VD: 079198012345">
                        </div>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold">Tạo tài khoản</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal Sửa Tài khoản & Phân quyền -->
<div class="modal fade" id="editUserModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-shield-lock text-gold me-2"></i>Cập nhật Tài khoản & Phân quyền</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-users" method="post">
                <input type="hidden" name="action" value="updateUser">
                <input type="hidden" name="id" id="editUserId">
                <div class="modal-body modal-body-lx">
                    <div class="mb-3">
                        <label class="lx-label">Tài khoản đăng nhập</label>
                        <input type="text" id="editUsername" class="lx-input" readonly style="opacity:0.7;">
                    </div>
                    <div class="mb-3">
                        <label class="lx-label">Phân quyền truy cập (Admin / Staff / Customer)</label>
                        <select name="role" id="editUserRole" class="lx-input border-warning">
                            <option value="1">Role 1: Quản trị viên (Admin)</option>
                            <option value="2">Role 2: Nhân viên điều phối (Staff)</option>
                            <option value="3">Role 3: Khách hàng thuê xe (Customer)</option>
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="lx-label">Họ và tên</label>
                        <input type="text" name="fullname" id="editFullname" class="lx-input" required>
                    </div>
                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="lx-label">Số điện thoại</label>
                            <input type="text" name="phone" id="editPhone" class="lx-input" required>
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Email</label>
                            <input type="email" name="email" id="editEmail" class="lx-input" required>
                        </div>
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="lx-label">Số Giấy phép lái xe (GPLX)</label>
                            <input type="text" name="driverLicense" id="editGplx" class="lx-input">
                        </div>
                        <div class="col-md-6">
                            <label class="lx-label">Đặt lại mật khẩu mới (Để trống nếu giữ nguyên)</label>
                            <input type="text" name="newPassword" class="lx-input" placeholder="Nhập mật khẩu mới...">
                        </div>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold">Lưu phân quyền & thông tin</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const editUserModal = new bootstrap.Modal(document.getElementById('editUserModal'));
    document.querySelectorAll('.edit-user-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('editUserId').value = this.dataset.id;
            document.getElementById('editUsername').value = '@' + this.dataset.username;
            document.getElementById('editFullname').value = this.dataset.fullname;
            document.getElementById('editPhone').value = this.dataset.phone;
            document.getElementById('editEmail').value = this.dataset.email;
            document.getElementById('editUserRole').value = this.dataset.role;
            document.getElementById('editGplx').value = this.dataset.gplx;
            editUserModal.show();
        });
    });
</script>
</body>
</html>
