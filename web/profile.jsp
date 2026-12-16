<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.Account" %>
<%@ page import="model.Booking" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Locale" %>
<%
    Account currentUser = (Account) session.getAttribute("account");
    if (currentUser == null) {
        response.sendRedirect("login?error=RequireLogin");
        return;
    }

    Account userAcc = (Account) request.getAttribute("userAccount");
    if (userAcc == null) userAcc = currentUser;

    @SuppressWarnings("unchecked")
    List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");

    String errorMsg = (String) request.getAttribute("errorMsg");
    String successMsg = (String) request.getAttribute("successMsg");
    String pwdErrorMsg = (String) request.getAttribute("pwdErrorMsg");
    String pwdSuccessMsg = (String) request.getAttribute("pwdSuccessMsg");
    String bookingSuccessMsg = (String) request.getAttribute("bookingSuccessMsg");
    String bookingErrorMsg = (String) request.getAttribute("bookingErrorMsg");
    String activeTab = (String) request.getAttribute("activeTab");
    if (activeTab == null || activeTab.isEmpty()) {
        activeTab = request.getParameter("tab");
    }
    if (activeTab == null || activeTab.isEmpty()) activeTab = "profile";

    NumberFormat currencyVN = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy");

    String roleName = "Khách Hàng Thượng Lưu (VIP)";
    String roleBadgeClass = "badge-vip";
    if (userAcc.getRole() == 1) {
        roleName = "Quản Trị Viên (Admin)";
        roleBadgeClass = "badge-admin";
    } else if (userAcc.getRole() == 2) {
        roleName = "Nhân Viên Concierge";
        roleBadgeClass = "badge-staff";
    }

    String initialLetter = "L";
    if (userAcc.getFullname() != null && !userAcc.getFullname().trim().isEmpty()) {
        String[] parts = userAcc.getFullname().trim().split("\\s+");
        initialLetter = parts[parts.length - 1].substring(0, 1).toUpperCase();
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ Sơ Cá Nhân & GPLX — LUXE DRIVE Concierge</title>
    <meta name="description" content="Quản lý thông tin cá nhân, cập nhật Giấy phép lái xe (GPLX), bảo mật mật khẩu và theo dõi lịch sử đặt xe tại LUXE DRIVE.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500&family=Outfit:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .profile-page {
            padding-top: calc(var(--lx-nav-h) + 40px);
            padding-bottom: 90px;
            background: radial-gradient(circle at 50% 0%, rgba(201,169,110,0.06) 0%, rgba(11,11,12,0.95) 70%);
            min-height: 100vh;
        }

        /* Avatar Monogram */
        .lx-avatar-halo {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, #1f1f24 0%, #0d0d0f 100%);
            border: 2px solid var(--lx-gold);
            box-shadow: 0 0 25px rgba(201,169,110,0.25);
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: var(--lx-font-serif);
            font-size: 40px;
            font-weight: 700;
            color: var(--lx-gold);
            position: relative;
            flex-shrink: 0;
        }

        .lx-avatar-halo::after {
            content: "";
            position: absolute;
            inset: -6px;
            border-radius: 50%;
            border: 1px dashed rgba(201,169,110,0.3);
            pointer-events: none;
        }

        /* Profile Hero Card */
        .profile-hero-card {
            background: linear-gradient(180deg, rgba(24,24,27,0.85) 0%, rgba(18,18,20,0.92) 100%);
            border: 1px solid var(--lx-border);
            border-radius: 16px;
            padding: 36px 40px;
            backdrop-filter: blur(14px);
            box-shadow: var(--lx-shadow);
            margin-bottom: 32px;
            position: relative;
            overflow: hidden;
        }

        .profile-hero-card::before {
            content: "";
            position: absolute;
            top: 0; right: 0;
            width: 280px; height: 280px;
            background: radial-gradient(circle, rgba(201,169,110,0.08) 0%, transparent 70%);
            pointer-events: none;
        }

        /* Role Badges */
        .badge-role {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 5px 14px;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 600;
            letter-spacing: .08em;
            text-transform: uppercase;
        }
        .badge-vip {
            background: rgba(201,169,110,0.14);
            color: var(--lx-gold);
            border: 1px solid rgba(201,169,110,0.4);
        }
        .badge-admin {
            background: rgba(197,107,107,0.16);
            color: #ff8585;
            border: 1px solid rgba(197,107,107,0.4);
        }
        .badge-staff {
            background: rgba(111,175,139,0.16);
            color: var(--lx-success);
            border: 1px solid rgba(111,175,139,0.4);
        }

        /* Stat Pills */
        .stat-pill {
            background: rgba(11,11,12,0.6);
            border: 1px solid rgba(201,169,110,0.12);
            border-radius: 12px;
            padding: 14px 20px;
            transition: all .3s ease;
        }
        .stat-pill:hover {
            border-color: rgba(201,169,110,0.3);
            transform: translateY(-2px);
        }
        .stat-pill .stat-label {
            font-size: 11px;
            letter-spacing: .12em;
            text-transform: uppercase;
            color: var(--lx-muted);
            margin-bottom: 4px;
        }
        .stat-pill .stat-value {
            font-size: 18px;
            font-weight: 600;
            color: var(--lx-text);
        }

        /* Custom Tabs */
        .lx-profile-nav {
            display: flex;
            gap: 10px;
            border-bottom: 1px solid var(--lx-border);
            padding-bottom: 16px;
            margin-bottom: 28px;
            overflow-x: auto;
        }
        .lx-tab-btn {
            background: transparent;
            border: 1px solid transparent;
            border-radius: 8px;
            color: var(--lx-muted);
            padding: 12px 22px;
            font-size: 14px;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all .3s ease;
            white-space: nowrap;
            cursor: pointer;
        }
        .lx-tab-btn:hover {
            color: var(--lx-gold);
            background: rgba(201,169,110,0.06);
        }
        .lx-tab-btn.active {
            color: var(--lx-gold);
            background: rgba(201,169,110,0.12);
            border-color: rgba(201,169,110,0.35);
            box-shadow: 0 4px 15px rgba(201,169,110,0.12);
        }

        /* Form Card */
        .profile-form-card {
            background: var(--lx-surface-2);
            border: 1px solid var(--lx-border);
            border-radius: 16px;
            padding: 36px 40px;
            box-shadow: var(--lx-shadow);
        }

        .gplx-badge-box {
            background: linear-gradient(135deg, rgba(201,169,110,0.08) 0%, rgba(18,18,20,0.6) 100%);
            border: 1px dashed rgba(201,169,110,0.3);
            border-radius: 12px;
            padding: 16px 20px;
            display: flex;
            align-items: flex-start;
            gap: 14px;
        }

        /* Readonly Fields */
        .lx-input-readonly {
            background: rgba(11,11,12,0.4) !important;
            border-color: rgba(255,255,255,0.08) !important;
            color: var(--lx-muted) !important;
            cursor: not-allowed;
        }

        /* Table Styling */
        .table-luxe {
            width: 100%;
            border-collapse: separate;
            border-spacing: 0 10px;
        }
        .table-luxe thead th {
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: .12em;
            color: var(--lx-muted);
            border: 0;
            padding: 10px 16px;
        }
        .table-luxe tbody tr {
            background: var(--lx-surface);
            border: 1px solid rgba(255,255,255,0.05);
            transition: all .25s ease;
        }
        .table-luxe tbody tr:hover {
            background: var(--lx-surface-3);
            border-color: rgba(201,169,110,0.25);
        }
        .table-luxe tbody td {
            padding: 16px;
            border: 0;
            vertical-align: middle;
        }
        .table-luxe tbody tr td:first-child {
            border-radius: 8px 0 0 8px;
        }
        .table-luxe tbody tr td:last-child {
            border-radius: 0 8px 8px 0;
        }
    </style>
</head>
<body>

<!-- ===================== NAVBAR ===================== -->
<nav class="lx-nav is-solid" id="mainNav">
    <div class="container d-flex align-items-center justify-content-between">
        <a href="home" class="lx-brand">
            <span class="lx-brand-mark">L</span>LUXE DRIVE
        </a>

        <ul class="navbar-nav flex-row d-none d-lg-flex">
            <li class="nav-item"><a href="home" class="nav-link">Trang chủ</a></li>
            <li class="nav-item"><a href="cars" class="nav-link">Bộ sưu tập</a></li>
            <li class="nav-item"><a href="compare" class="nav-link">So sánh xe</a></li>
            <li class="nav-item"><a href="home#services" class="nav-link">Dịch vụ</a></li>
            <li class="nav-item"><a href="home#contact" class="nav-link">Liên hệ</a></li>
        </ul>

        <div class="lx-nav-actions d-flex align-items-center gap-3">
            <a href="profile" class="lx-icon-link d-inline-flex align-items-center gap-2 text-gold" style="border-bottom: 2px solid var(--lx-gold); padding-bottom: 4px;">
                <i class="bi bi-person-circle fs-5"></i>
                <span class="d-none d-sm-inline fw-semibold"><%= userAcc.getFullname() %></span>
            </a>
            <% if (userAcc.getRole() == 1) { %>
                <a href="admin-dashboard" class="btn-lx btn-lx-gold btn-lx-sm d-none d-md-inline-flex" title="Quản trị hệ thống">
                    <i class="bi bi-shield-lock me-1"></i> Trang Quản Trị
                </a>
            <% } else if (userAcc.getRole() == 2) { %>
                <a href="staff-dashboard" class="btn-lx btn-lx-gold btn-lx-sm d-none d-md-inline-flex">
                    <i class="bi bi-briefcase me-1"></i> Staff Portal
                </a>
            <% } %>
            <a href="logout" class="lx-icon-link text-danger" title="Đăng xuất khỏi hệ thống">
                <i class="bi bi-box-arrow-right fs-5"></i>
                <span class="d-none d-sm-inline">Thoát</span>
            </a>
        </div>
    </div>
</nav>

<!-- ===================== MAIN CONTENT ===================== -->
<main class="profile-page">
    <div class="container px-lg-5">

        <!-- Breadcrumb -->
        <nav aria-label="breadcrumb" class="mb-4">
            <ol class="breadcrumb small" style="margin-bottom: 0;">
                <li class="breadcrumb-item"><a href="home" class="text-secondary text-decoration-none"><i class="bi bi-house-door me-1"></i>Trang chủ</a></li>
                <li class="breadcrumb-item"><a href="cars" class="text-secondary text-decoration-none">Dịch vụ</a></li>
                <li class="breadcrumb-item active text-gold" aria-current="page">Hồ sơ cá nhân & GPLX</li>
            </ol>
        </nav>

        <!-- Profile Hero Card -->
        <div class="profile-hero-card">
            <div class="row align-items-center g-4">
                <div class="col-auto">
                    <div class="lx-avatar-halo">
                        <%= initialLetter %>
                    </div>
                </div>
                <div class="col-lg-5 col-md-8">
                    <div class="d-flex align-items-center gap-2 mb-2 flex-wrap">
                        <span class="badge-role <%= roleBadgeClass %>"><i class="bi bi-patch-check-fill"></i> <%= roleName %></span>
                        <span class="badge bg-black border border-secondary text-secondary font-monospace">ID: LUXE-<%= userAcc.getId() %></span>
                    </div>
                    <h2 class="mb-1" style="font-family: var(--lx-font-serif); font-size: 28px; color: var(--lx-text);"><%= userAcc.getFullname() %></h2>
                    <p class="text-secondary small mb-3">@<%= userAcc.getUsername() %> • Thành viên chính thức của hệ thống LUXE DRIVE</p>
                    
                    <div class="d-flex flex-wrap gap-3 small text-secondary">
                        <span><i class="bi bi-envelope text-gold me-1"></i> <%= userAcc.getEmail() %></span>
                        <span><i class="bi bi-telephone text-gold me-1"></i> <%= userAcc.getPhone() %></span>
                    </div>
                </div>

                <div class="col-lg-5 col-12 ms-auto">
                    <div class="row g-3">
                        <div class="col-6">
                            <div class="stat-pill">
                                <div class="stat-label"><i class="bi bi-journal-bookmark me-1"></i> Đơn thuê xe</div>
                                <div class="stat-value text-gold"><%= (bookings != null ? bookings.size() : 0) %> <span class="fs-6 text-secondary fw-normal">chuyến</span></div>
                            </div>
                        </div>
                        <div class="col-6">
                            <div class="stat-pill">
                                <div class="stat-label"><i class="bi bi-card-heading me-1"></i> Giấy phép lái xe</div>
                                <% if (userAcc.getDriverLicense() != null && !userAcc.getDriverLicense().trim().isEmpty()) { %>
                                    <div class="stat-value text-success fs-6"><i class="bi bi-check-circle-fill me-1"></i> <%= userAcc.getDriverLicense() %></div>
                                <% } else { %>
                                    <div class="stat-value text-warning fs-6"><i class="bi bi-exclamation-circle me-1"></i> Chưa cập nhật</div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Custom Tabs Navigation -->
        <div class="lx-profile-nav">
            <button type="button" class="lx-tab-btn <%= "profile".equals(activeTab) ? "active" : "" %>" onclick="switchTab('profile', this)">
                <i class="bi bi-person-gear"></i> Thông tin cá nhân & GPLX
            </button>
            <button type="button" class="lx-tab-btn <%= "password".equals(activeTab) ? "active" : "" %>" onclick="switchTab('password', this)">
                <i class="bi bi-shield-lock"></i> Đổi mật khẩu bảo mật
            </button>
            <button type="button" class="lx-tab-btn <%= "bookings".equals(activeTab) ? "active" : "" %>" onclick="switchTab('bookings', this)">
                <i class="bi bi-clock-history"></i> Lịch sử đặt xe (<%= (bookings != null ? bookings.size() : 0) %>)
            </button>
        </div>

        <!-- ==================== TAB 1: THÔNG TIN CÁ NHÂN & GPLX ==================== -->
        <div id="tab-profile" class="tab-pane-content" style="<%= "profile".equals(activeTab) ? "" : "display:none;" %>">
            <div class="profile-form-card">
                
                <!-- Notification Alerts -->
                <% if (successMsg != null) { %>
                    <div class="alert alert-success d-flex align-items-center gap-2 mb-4 border-0" style="background: rgba(111,175,139,0.18); color: #8ee2b3; border: 1px solid rgba(111,175,139,0.4) !important;">
                        <i class="bi bi-check-circle-fill fs-5"></i>
                        <div class="flex-fill"><%= successMsg %></div>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>
                <% if (errorMsg != null) { %>
                    <div class="alert alert-danger d-flex align-items-center gap-2 mb-4 border-0" style="background: rgba(197,107,107,0.18); color: #ff9b9b; border: 1px solid rgba(197,107,107,0.4) !important;">
                        <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                        <div class="flex-fill"><%= errorMsg %></div>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>

                <div class="d-flex align-items-center justify-content-between mb-4 pb-3 border-bottom border-secondary border-opacity-25">
                    <div>
                        <h4 class="mb-1" style="font-family: var(--lx-font-serif); color: var(--lx-gold);"><i class="bi bi-person-lines-fill me-2"></i>Chỉnh Sửa Thông Tin Cá Nhân</h4>
                        <p class="text-secondary small mb-0">Cập nhật họ tên, liên lạc và số Giấy phép lái xe (GPLX) để giao nhận xe nhanh chóng.</p>
                    </div>
                    <span class="badge bg-dark border border-secondary text-secondary small px-3 py-2 d-none d-md-inline-block">
                        <i class="bi bi-shield-check text-gold me-1"></i> Dữ liệu mã hóa SSL 256-bit
                    </span>
                </div>

                <form action="profile" method="post" id="profileForm" novalidate>
                    <input type="hidden" name="action" value="updateProfile">

                    <div class="row g-4">
                        <!-- Họ và tên -->
                        <div class="col-md-6">
                            <label class="lx-label" for="fullname"><i class="bi bi-person me-1"></i> Họ và tên <span class="text-danger">*</span></label>
                            <div class="lx-input-icon">
                                <i class="bi bi-person"></i>
                                <input type="text" class="lx-input" id="fullname" name="fullname" 
                                       value="<%= userAcc.getFullname() != null ? userAcc.getFullname() : "" %>" 
                                       placeholder="VD: Nguyễn Minh Anh" required>
                            </div>
                            <div class="text-danger small mt-1" id="fullnameErr" style="display:none;"></div>
                        </div>

                        <!-- Số điện thoại -->
                        <div class="col-md-6">
                            <label class="lx-label" for="phone"><i class="bi bi-telephone me-1"></i> Số điện thoại <span class="text-danger">*</span></label>
                            <div class="lx-input-icon">
                                <i class="bi bi-telephone"></i>
                                <input type="tel" class="lx-input" id="phone" name="phone" 
                                       value="<%= userAcc.getPhone() != null ? userAcc.getPhone() : "" %>" 
                                       placeholder="VD: 0912345678" required>
                            </div>
                            <div class="text-danger small mt-1" id="phoneErr" style="display:none;"></div>
                        </div>

                        <!-- Email -->
                        <div class="col-md-6">
                            <label class="lx-label" for="email"><i class="bi bi-envelope me-1"></i> Địa chỉ Email <span class="text-danger">*</span></label>
                            <div class="lx-input-icon">
                                <i class="bi bi-envelope"></i>
                                <input type="email" class="lx-input" id="email" name="email" 
                                       value="<%= userAcc.getEmail() != null ? userAcc.getEmail() : "" %>" 
                                       placeholder="VD: user@luxedrive.vn" required>
                            </div>
                            <div class="text-secondary small mt-1">Dùng để nhận xác nhận đặt xe và mã khôi phục mật khẩu.</div>
                            <div class="text-danger small mt-1" id="emailErr" style="display:none;"></div>
                        </div>

                        <!-- Giấy phép lái xe (GPLX) -->
                        <div class="col-md-6">
                            <label class="lx-label" for="driverLicense"><i class="bi bi-card-heading me-1 text-gold"></i> Số Giấy Phép Lái Xe (GPLX) <span class="text-gold">(Tự Lái)</span></label>
                            <div class="lx-input-icon">
                                <i class="bi bi-card-heading text-gold"></i>
                                <input type="text" class="lx-input border-warning" id="driverLicense" name="driverLicense" 
                                       value="<%= userAcc.getDriverLicense() != null ? userAcc.getDriverLicense() : "" %>" 
                                       placeholder="VD: 079198012345 (Hạng B1, B2, C...)">
                            </div>
                            <div class="text-secondary small mt-1">Cung cấp số GPLX để hoàn tất hợp đồng thuê xe không cần đặt cọc hồ sơ giấy.</div>
                        </div>

                        <!-- Thông báo về GPLX -->
                        <div class="col-12">
                            <div class="gplx-badge-box">
                                <i class="bi bi-info-circle-fill text-gold fs-4"></i>
                                <div class="small">
                                    <strong class="text-gold d-block mb-1">Đặc quyền khi xác thực GPLX:</strong>
                                    <span class="text-secondary">
                                        Khách hàng đã cập nhật GPLX hợp lệ sẽ được ưu tiên giao xe tận nhà, thủ tục bàn giao xe nhanh chóng trong 5 phút và hưởng quyền lợi bảo hiểm xe cao cấp tiêu chuẩn Châu Âu.
                                    </span>
                                </div>
                            </div>
                        </div>

                        <!-- Tên đăng nhập (Readonly) -->
                        <div class="col-md-6">
                            <label class="lx-label" for="username"><i class="bi bi-at me-1"></i> Tên đăng nhập</label>
                            <input type="text" class="lx-input lx-input-readonly" id="username" 
                                   value="<%= userAcc.getUsername() %>" readonly>
                            <span class="text-secondary small"><i class="bi bi-lock-fill me-1"></i> Tên đăng nhập được gắn liền tài khoản và không thể sửa đổi.</span>
                        </div>

                        <!-- Vai trò tài khoản (Readonly) -->
                        <div class="col-md-6">
                            <label class="lx-label"><i class="bi bi-shield me-1"></i> Phân quyền tài khoản</label>
                            <input type="text" class="lx-input lx-input-readonly" 
                                   value="<%= roleName %>" readonly>
                            <span class="text-secondary small"><i class="bi bi-info-circle me-1"></i> Cấp bởi quản trị viên hệ thống LUXE DRIVE.</span>
                        </div>
                    </div>

                    <!-- Submit Button -->
                    <div class="d-flex align-items-center justify-content-between gap-3 mt-5 pt-3 border-top border-secondary border-opacity-25 flex-wrap">
                        <button type="submit" class="btn-lx btn-lx-gold" id="btnSaveProfile">
                            <i class="bi bi-check2-circle me-2"></i> Lưu thay đổi thông tin
                        </button>
                        <a href="cars" class="btn-lx btn-lx-outline">
                            <i class="bi bi-car-front me-2"></i> Thuê xe ngay
                        </a>
                    </div>
                </form>
            </div>
        </div>

        <!-- ==================== TAB 2: ĐỔI MẬT KHẨU ==================== -->
        <div id="tab-password" class="tab-pane-content" style="<%= "password".equals(activeTab) ? "" : "display:none;" %>">
            <div class="profile-form-card" style="max-width: 680px; margin: 0 auto;">
                
                <% if (pwdSuccessMsg != null) { %>
                    <div class="alert alert-success d-flex align-items-center gap-2 mb-4 border-0" style="background: rgba(111,175,139,0.18); color: #8ee2b3; border: 1px solid rgba(111,175,139,0.4) !important;">
                        <i class="bi bi-check-circle-fill fs-5"></i>
                        <div class="flex-fill"><%= pwdSuccessMsg %></div>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>
                <% if (pwdErrorMsg != null) { %>
                    <div class="alert alert-danger d-flex align-items-center gap-2 mb-4 border-0" style="background: rgba(197,107,107,0.18); color: #ff9b9b; border: 1px solid rgba(197,107,107,0.4) !important;">
                        <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                        <div class="flex-fill"><%= pwdErrorMsg %></div>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>

                <div class="mb-4 pb-3 border-bottom border-secondary border-opacity-25">
                    <h4 class="mb-1" style="font-family: var(--lx-font-serif); color: var(--lx-gold);"><i class="bi bi-shield-lock me-2"></i>Đổi Mật Khẩu Đăng Nhập</h4>
                    <p class="text-secondary small mb-0">Bảo vệ tài khoản bằng mật khẩu mạnh kết hợp chữ, số và ký tự đặc biệt.</p>
                </div>

                <form action="profile" method="post" id="passwordForm" novalidate>
                    <input type="hidden" name="action" value="changePassword">

                    <div class="mb-4">
                        <label class="lx-label" for="currentPassword">Mật khẩu hiện tại <span class="text-danger">*</span></label>
                        <div class="lx-input-icon">
                            <i class="bi bi-key"></i>
                            <input type="password" class="lx-input" id="currentPassword" name="currentPassword" placeholder="Nhập mật khẩu bạn đang dùng" required>
                            <button type="button" class="lx-eye" onclick="togglePass('currentPassword', this)" aria-label="Hiện mật khẩu"><i class="bi bi-eye"></i></button>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="lx-label" for="newPassword">Mật khẩu mới <span class="text-danger">*</span></label>
                        <div class="lx-input-icon">
                            <i class="bi bi-lock"></i>
                            <input type="password" class="lx-input" id="newPassword" name="newPassword" placeholder="Tối thiểu 6 ký tự" required>
                            <button type="button" class="lx-eye" onclick="togglePass('newPassword', this)" aria-label="Hiện mật khẩu"><i class="bi bi-eye"></i></button>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="lx-label" for="confirmPassword">Xác nhận mật khẩu mới <span class="text-danger">*</span></label>
                        <div class="lx-input-icon">
                            <i class="bi bi-lock-fill"></i>
                            <input type="password" class="lx-input" id="confirmPassword" name="confirmPassword" placeholder="Nhập lại mật khẩu mới" required>
                            <button type="button" class="lx-eye" onclick="togglePass('confirmPassword', this)" aria-label="Hiện mật khẩu"><i class="bi bi-eye"></i></button>
                        </div>
                    </div>

                    <button type="submit" class="btn-lx btn-lx-gold w-100 mt-2">
                        <i class="bi bi-shield-check me-2"></i> Cập nhật mật khẩu mới
                    </button>
                </form>
            </div>
        </div>

        <!-- ==================== TAB 3: LỊCH SỬ ĐẶT XE ==================== -->
        <div id="tab-bookings" class="tab-pane-content" style="<%= "bookings".equals(activeTab) ? "" : "display:none;" %>">
            <div class="profile-form-card">
                <div class="d-flex align-items-center justify-content-between mb-4 pb-3 border-bottom border-secondary border-opacity-25 flex-wrap gap-2">
                    <div>
                        <h4 class="mb-1" style="font-family: var(--lx-font-serif); color: var(--lx-gold);"><i class="bi bi-calendar2-check me-2"></i>Hành Trình Thuê Xe Của Bạn</h4>
                        <p class="text-secondary small mb-0">Danh sách các xe sang đã đặt và trạng thái xử lý đơn hàng.</p>
                    </div>
                    <a href="cars" class="btn-lx btn-lx-gold btn-lx-sm">
                        <i class="bi bi-plus-circle me-1"></i> Đặt chuyến mới
                    </a>
                </div>

                <% if (bookingSuccessMsg != null) { %>
                    <div class="alert alert-success d-flex align-items-center gap-2 mb-4 border-0" style="background: rgba(111,175,139,0.18); color: #8ee2b3; border: 1px solid rgba(111,175,139,0.4) !important;">
                        <i class="bi bi-check-circle-fill fs-5"></i>
                        <div class="flex-fill"><%= bookingSuccessMsg %></div>
                    </div>
                <% } %>
                <% if (bookingErrorMsg != null) { %>
                    <div class="alert alert-danger d-flex align-items-center gap-2 mb-4 border-0" style="background: rgba(197,107,107,0.18); color: #ff9b9b; border: 1px solid rgba(197,107,107,0.4) !important;">
                        <i class="bi bi-exclamation-triangle-fill fs-5"></i>
                        <div class="flex-fill"><%= bookingErrorMsg %></div>
                    </div>
                <% } %>

                <% if (bookings != null && !bookings.isEmpty()) { %>
                    <div class="table-responsive">
                        <table class="table-luxe">
                            <thead>
                                <tr>
                                    <th>Mã đơn</th>
                                    <th>Dòng xe & Địa điểm nhận</th>
                                    <th>Thời gian thuê</th>
                                    <th>Tổng tiền & Thanh toán</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Booking b : bookings) { 
                                    String sttLabel = "Chờ duyệt";
                                    String sttClass = "bg-warning text-dark";
                                    if (b.getStatus() == 1) {
                                        sttLabel = "Chờ duyệt";
                                        sttClass = "bg-warning text-dark";
                                    } else if (b.getStatus() == 2) {
                                        sttLabel = "Đã duyệt / Đã cọc";
                                        sttClass = "bg-info text-dark";
                                    } else if (b.getStatus() == 3) {
                                        sttLabel = "Đã hủy";
                                        sttClass = "bg-danger text-white";
                                    } else if (b.getStatus() == 4) {
                                        sttLabel = "Hoàn thành";
                                        sttClass = "bg-success text-white";
                                    } else if (b.getStatus() == 5) {
                                        sttLabel = "Đã hủy";
                                        sttClass = "bg-danger text-white";
                                    }
                                %>
                                <tr>
                                    <td>
                                        <a href="booking-detail?id=<%= b.getId() %>" class="text-decoration-none">
                                            <strong class="font-monospace text-gold">#BK-<%= b.getId() %></strong>
                                        </a>
                                    </td>
                                    <td>
                                        <div class="fw-semibold text-white"><a href="car-detail?id=<%= b.getCarId() %>" class="text-white text-decoration-none"><%= b.getCarName() != null ? b.getCarName() : ("Xe #" + b.getCarId()) %></a></div>
                                        <div class="small text-secondary"><i class="bi bi-geo-alt text-gold me-1"></i><%= b.getPickupLocation() != null ? b.getPickupLocation() : "Showroom LuxeDrive" %></div>
                                    </td>
                                    <td>
                                        <div class="small text-white">Nhận: <strong><%= b.getStartDate() != null ? dateFormat.format(b.getStartDate()) : "" %></strong></div>
                                        <div class="small text-secondary">Trả: <strong><%= b.getEndDate() != null ? dateFormat.format(b.getEndDate()) : "" %></strong></div>
                                    </td>
                                    <td>
                                        <div class="fw-bold text-gold"><%= currencyVN.format(b.getTotalAmount()) %> VNĐ</div>
                                        <div class="small mt-1">
                                            <% if ("ONLINE".equalsIgnoreCase(b.getPaymentMethod())) { %>
                                                <span class="badge bg-dark border border-warning text-gold"><i class="bi bi-qr-code me-1"></i>Online QR</span>
                                            <% } else { %>
                                                <span class="badge bg-dark border border-secondary text-secondary"><i class="bi bi-cash me-1"></i>Tiền mặt</span>
                                            <% } %>
                                            <% if ("PAID".equalsIgnoreCase(b.getPaymentStatus())) { %>
                                                <span class="badge bg-success ms-1">Đã TT 100%</span>
                                            <% } else if ("DEPOSIT_PAID".equalsIgnoreCase(b.getPaymentStatus())) { %>
                                                <span class="badge bg-info text-dark ms-1">Đã cọc 30%</span>
                                            <% } else { %>
                                                <span class="badge bg-secondary ms-1">Chưa TT</span>
                                            <% } %>
                                        </div>
                                    </td>
                                    <td>
                                        <span class="badge <%= sttClass %> px-3 py-2 rounded-pill"><%= sttLabel %></span>
                                    </td>
                                    <td class="text-end">
                                        <div class="d-inline-flex gap-2 flex-wrap justify-content-end">
                                            <a href="booking-detail?id=<%= b.getId() %>" class="btn btn-sm btn-outline-light" title="Xem chi tiết đơn đặt xe">
                                                <i class="bi bi-eye me-1"></i>Chi tiết
                                            </a>
                                            <% if (b.getStatus() == 1 && "UNPAID".equalsIgnoreCase(b.getPaymentStatus())) { %>
                                                <a href="payment?bookingId=<%= b.getId() %>" class="btn btn-sm btn-warning text-dark fw-semibold" title="Thanh toán chuyển khoản mã QR">
                                                    <i class="bi bi-qr-code-scan me-1"></i>Mã QR
                                                </a>
                                            <% } %>
                                            <% if (b.getStatus() == 1) { %>
                                                <form action="profile" method="post" class="d-inline" onsubmit="return confirm('Bạn có chắc chắn muốn hủy đơn đặt xe #BK-<%= b.getId() %> không?');">
                                                    <input type="hidden" name="action" value="cancelBooking">
                                                    <input type="hidden" name="bookingId" value="<%= b.getId() %>">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-x-circle"></i></button>
                                                </form>
                                            <% } else if (b.getStatus() == 2 || b.getStatus() == 4) { %>
                                                <a href="car-detail?id=<%= b.getCarId() %>#reviewsSection" class="btn btn-sm btn-outline-warning" title="Đánh giá xe sau chuyến đi">
                                                    <i class="bi bi-star me-1"></i>Đánh giá
                                                </a>
                                            <% } %>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                <% } else { %>
                    <div class="text-center py-5">
                        <div class="mb-3 text-secondary" style="font-size: 54px;">
                            <i class="bi bi-car-front"></i>
                        </div>
                        <h5 class="text-white mb-2">Bạn chưa có chuyến đi nào</h5>
                        <p class="text-secondary small mb-4">Hãy khám phá bộ sưu tập Rolls-Royce, Porsche, Bentley... và tận hưởng dịch vụ đưa đón thượng hạng.</p>
                        <a href="cars" class="btn-lx btn-lx-gold">
                            <i class="bi bi-compass me-2"></i> Khám phá bộ sưu tập xe
                        </a>
                    </div>
                <% } %>
            </div>
        </div>

    </div>
</main>

<!-- ===================== FOOTER ===================== -->
<footer class="lx-footer">
    <div class="container px-lg-5">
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
                <ul><li><a href="#">Câu hỏi thường gặp</a></li><li><a href="#">Điều khoản thuê xe</a></li><li><a href="#">Chính sách hủy</a></li><li><a href="#">Bảo mật</a></li></ul>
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
            <span>Đồ Án PRJ301 / PRN212</span>
        </div>
    </div>
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function switchTab(tabId, btn) {
        document.querySelectorAll('.tab-pane-content').forEach(p => p.style.display = 'none');
        document.querySelectorAll('.lx-tab-btn').forEach(b => b.classList.remove('active'));
        
        const target = document.getElementById('tab-' + tabId);
        if (target) target.style.display = 'block';
        if (btn) btn.classList.add('active');
    }

    function togglePass(inputId, btn) {
        const inp = document.getElementById(inputId);
        const icon = btn.querySelector('i');
        if (inp.type === 'password') {
            inp.type = 'text';
            icon.classList.remove('bi-eye');
            icon.classList.add('bi-eye-slash');
        } else {
            inp.type = 'password';
            icon.classList.remove('bi-eye-slash');
            icon.classList.add('bi-eye');
        }
    }

    // Client Validation
    const profileForm = document.getElementById('profileForm');
    if (profileForm) {
        profileForm.addEventListener('submit', function(e) {
            let valid = true;
            const fn = document.getElementById('fullname');
            const ph = document.getElementById('phone');
            const em = document.getElementById('email');

            const fnErr = document.getElementById('fullnameErr');
            const phErr = document.getElementById('phoneErr');
            const emErr = document.getElementById('emailErr');

            if (fn.value.trim() === '') {
                fnErr.textContent = 'Vui lòng nhập Họ và tên!';
                fnErr.style.display = 'block';
                fn.classList.add('border-danger');
                valid = false;
            } else {
                fnErr.style.display = 'none';
                fn.classList.remove('border-danger');
            }

            const phonePattern = /^0[0-9]{9,10}$/;
            if (!phonePattern.test(ph.value.trim())) {
                phErr.textContent = 'Số điện thoại phải bắt đầu bằng 0 và gồm 10 hoặc 11 chữ số!';
                phErr.style.display = 'block';
                ph.classList.add('border-danger');
                valid = false;
            } else {
                phErr.style.display = 'none';
                ph.classList.remove('border-danger');
            }

            const emailPattern = /^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/;
            if (!emailPattern.test(em.value.trim())) {
                emErr.textContent = 'Email không hợp lệ (ví dụ: tenban@gmail.com)!';
                emErr.style.display = 'block';
                em.classList.add('border-danger');
                valid = false;
            } else {
                emErr.style.display = 'none';
                em.classList.remove('border-danger');
            }

            if (!valid) {
                e.preventDefault();
            }
        });
    }
</script>
</body>
</html>
