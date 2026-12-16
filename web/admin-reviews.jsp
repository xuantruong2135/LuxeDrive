<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.Account" %>
<%@ page import="model.Review" %>
<%
    Account currentAdmin = (Account) session.getAttribute("account");
    if (currentAdmin == null || currentAdmin.getRole() != 1) {
        response.sendRedirect("login?error=AccessDenied");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Review> listReviews = (List<Review>) request.getAttribute("listReviews");
    SimpleDateFormat dFmt = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Duyệt Đánh Giá & Phản Hồi Bình Luận Khách Hàng – LUXE DRIVE Admin</title>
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
        <a href="admin-reviews" class="lx-side-link active"><i class="bi bi-chat-heart"></i> Duyệt & Phản hồi đánh giá</a>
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
            <span class="text-soft small"><i class="bi bi-chat-heart text-gold me-2"></i>Quản lý Đánh giá, Duyệt hiển thị & Phản hồi Bình luận của Khách hàng</span>
        </div>
        <div class="lx-topbar-actions">
            <span class="badge bg-dark border border-secondary text-soft px-3 py-2">Admin: <strong><%= currentAdmin.getFullname() %></strong></span>
            <a href="logout" class="btn-lx btn-lx-outline btn-lx-sm">Thoát</a>
        </div>
    </header>

    <div class="lx-content">
        <div class="lx-content-head">
            <div>
                <h1>Phản hồi Bình luận & Duyệt Đánh giá của Khách hàng</h1>
                <p>Kiểm duyệt nội dung nhận xét sau chuyến đi, gửi phản hồi chính thức từ LUXE DRIVE hoặc ẩn bình luận không phù hợp</p>
            </div>
        </div>

        <% if (msg != null) { %>
        <div class="alert alert-success bg-transparent border-success text-success mb-4">
            <i class="bi bi-check-circle-fill me-2"></i> Đã cập nhật trạng thái duyệt / phản hồi đánh giá khách hàng thành công!
        </div>
        <% } %>

        <div class="lx-panel p-0 overflow-hidden">
            <div class="lx-table-wrap">
                <table class="lx-table mb-0">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Khách hàng & Ngày gửi</th>
                            <th>Mẫu xe đánh giá</th>
                            <th>Điểm sao</th>
                            <th>Nội dung bình luận & Phản hồi của Admin</th>
                            <th>Trạng thái duyệt</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (listReviews != null && !listReviews.isEmpty()) {
                            for (Review r : listReviews) { %>
                        <tr>
                            <td class="code">#<%= r.getId() %></td>
                            <td>
                                <strong class="text-white"><%= r.getCustomerName() %></strong>
                                <div class="small text-muted-lx"><%= r.getCreatedAt() != null ? dFmt.format(r.getCreatedAt()) : "" %></div>
                            </td>
                            <td>
                                <a href="car-detail?id=<%= r.getCarId() %>#reviewsSection" target="_blank" class="text-gold text-decoration-none fw-semibold">
                                    <%= r.getCarName() != null ? r.getCarName() : ("Xe #" + r.getCarId()) %>
                                </a>
                            </td>
                            <td>
                                <span class="text-gold">
                                    <% for (int i = 1; i <= 5; i++) { %><%= i <= r.getRating() ? "★" : "☆" %><% } %>
                                </span>
                                <span class="small text-soft">(<%= r.getRating() %>/5)</span>
                            </td>
                            <td style="max-width: 380px;">
                                <div class="text-white"><%= r.getComment() %></div>
                                <% if (r.getAdminReply() != null && !r.getAdminReply().trim().isEmpty()) { %>
                                <div class="mt-2 p-2 rounded-2 small" style="background: rgba(201,169,110,0.12); border-left: 3px solid var(--lx-gold);">
                                    <strong class="text-gold"><i class="bi bi-reply-fill me-1"></i>Phản hồi từ LUXE DRIVE:</strong>
                                    <span class="text-soft"><%= r.getAdminReply() %></span>
                                </div>
                                <% } %>
                            </td>
                            <td>
                                <% if (r.getStatus() == 1) { %>
                                    <span class="lx-badge lx-badge-completed">Đã duyệt (Hiển thị)</span>
                                <% } else { %>
                                    <span class="lx-badge lx-badge-pending">Đang ẩn</span>
                                <% } %>
                            </td>
                            <td class="text-end">
                                <div class="d-inline-flex gap-1">
                                    <button type="button" class="btn btn-sm btn-outline-warning reply-btn"
                                            data-id="<%= r.getId() %>"
                                            data-customer="<%= r.getCustomerName() %>"
                                            data-comment="<%= r.getComment() %>"
                                            data-reply="<%= r.getAdminReply() != null ? r.getAdminReply() : "" %>"
                                            title="Phản hồi bình luận">
                                        <i class="bi bi-reply-fill me-1"></i>Phản hồi
                                    </button>
                                    <% if (r.getStatus() == 1) { %>
                                        <a href="admin-reviews?action=toggleStatus&id=<%= r.getId() %>&status=0" class="btn btn-sm btn-outline-secondary" title="Ẩn bình luận này">
                                            <i class="bi bi-eye-slash"></i>
                                        </a>
                                    <% } else { %>
                                        <a href="admin-reviews?action=toggleStatus&id=<%= r.getId() %>&status=1" class="btn btn-sm btn-outline-success" title="Duyệt hiển thị bình luận">
                                            <i class="bi bi-check2-circle"></i> Duyệt
                                        </a>
                                    <% } %>
                                    <a href="admin-reviews?action=delete&id=<%= r.getId() %>"
                                       class="btn btn-sm btn-outline-danger"
                                       onclick="return confirm('Xác nhận xóa vĩnh viễn bình luận này?');"
                                       title="Xóa bình luận">
                                        <i class="bi bi-trash"></i>
                                    </a>
                                </div>
                            </td>
                        </tr>
                        <%  }
                           } else { %>
                        <tr>
                            <td colspan="7" class="text-center py-5 text-muted-lx">Chưa có đánh giá nào từ khách hàng.</td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</main>

<!-- Modal Phản hồi bình luận -->
<div class="modal fade" id="replyModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content modal-content-lx">
            <div class="modal-header modal-header-lx">
                <h5 class="modal-title"><i class="bi bi-reply-fill text-gold me-2"></i>Phản hồi đánh giá của khách hàng</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="admin-reviews" method="post">
                <input type="hidden" name="action" value="reply">
                <input type="hidden" name="reviewId" id="replyReviewId">
                <div class="modal-body modal-body-lx">
                    <div class="mb-3 p-3 rounded-3" style="background: rgba(255,255,255,0.04);">
                        <div class="small text-gold fw-semibold mb-1" id="replyCustomerName"></div>
                        <div class="small text-soft fst-italic" id="replyCustomerComment"></div>
                    </div>
                    <div class="mb-2">
                        <label class="lx-label">Nội dung phản hồi từ Ban Quản Trị LUXE DRIVE</label>
                        <textarea name="adminReply" id="replyText" class="lx-input" rows="4" placeholder="Nhập lời cảm ơn hoặc giải đáp cho khách hàng..." required></textarea>
                    </div>
                </div>
                <div class="modal-footer modal-footer-lx">
                    <button type="button" class="btn-lx btn-lx-outline" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn-lx btn-lx-gold"><i class="bi bi-send me-1"></i> Gửi phản hồi</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const replyModal = new bootstrap.Modal(document.getElementById('replyModal'));
    document.querySelectorAll('.reply-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('replyReviewId').value = this.dataset.id;
            document.getElementById('replyCustomerName').textContent = 'Khách hàng: ' + this.dataset.customer;
            document.getElementById('replyCustomerComment').textContent = '"' + this.dataset.comment + '"';
            document.getElementById('replyText').value = this.dataset.reply;
            replyModal.show();
        });
    });
</script>
</body>
</html>
