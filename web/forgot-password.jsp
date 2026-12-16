<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String oldInput = (String) request.getAttribute("oldInput");
    if (oldInput == null) oldInput = "";

    Boolean resetSuccess = (Boolean) request.getAttribute("resetSuccess");
    String userEmail = (String) request.getAttribute("userEmail");
    String userFullName = (String) request.getAttribute("userFullName");
    String username = (String) request.getAttribute("username");
    Boolean emailSent = (Boolean) request.getAttribute("emailSent");
    if (emailSent == null) emailSent = true;
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Khôi phục mật khẩu qua Gmail — LUXE DRIVE</title>
    <meta name="description" content="Khôi phục mật khẩu tài khoản LUXE DRIVE qua Email xác nhận an toàn và bảo mật.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .is-invalid {
            border-color: #ff6b6b !important;
        }
        .input-error-msg {
            color: #ff6b6b;
            font-size: 12.5px;
            margin-top: 5px;
            display: none;
        }
        .lx-email-sent-box {
            background: rgba(255, 255, 255, 0.03);
            border: 1px solid var(--lx-border-strong);
            border-radius: var(--lx-radius-lg);
            padding: 24px;
            margin: 20px 0;
            text-align: left;
        }
        .lx-tip-item {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            margin-bottom: 12px;
            font-size: 14px;
            color: var(--lx-text-soft);
        }
        .lx-tip-item:last-child {
            margin-bottom: 0;
        }
        .lx-tip-item i {
            color: var(--lx-gold);
            font-size: 16px;
            margin-top: 2px;
            flex-shrink: 0;
        }
    </style>
</head>
<body>
<main class="lx-auth">
    <!-- Visual Brand Image -->
    <section class="lx-auth-visual" style="background-image: url('assets/images/cars/bentley.jpg');">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <div class="lx-fade-up">
            <blockquote>"Hệ thống bảo mật đa tầng, bảo vệ quyền riêng tư và tài khoản thành viên LUXE DRIVE tuyệt đối."</blockquote>
            <span class="lx-eyebrow mb-0">Concierge Security</span>
        </div>
    </section>

    <!-- Form Section -->
    <section class="lx-auth-form">
        <div class="lx-auth-box">
            <a href="home" class="lx-brand d-lg-none mb-4"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>

            <% if (resetSuccess == null || !resetSuccess) { %>
                <!-- GIAI ĐOẠN 1: NHẬP EMAIL ĐỂ KHÔI PHỤC -->
                <span class="lx-eyebrow lx-fade-up">Bảo mật tài khoản</span>
                <h1 class="lx-fade-up d1">Khôi phục mật khẩu</h1>
                <p class="text-soft mb-4 lx-fade-up d1">Nhập Email hoặc Tên đăng nhập của bạn. Hệ thống sẽ cấp mật khẩu mới và gửi trực tiếp về hộp thư Gmail của bạn.</p>

                <% if (error != null && !error.isEmpty()) { %>
                <div class="lx-alert lx-alert-danger mb-4">
                    <i class="bi bi-exclamation-triangle-fill"></i>
                    <span><%= error %></span>
                </div>
                <% } %>

                <form action="forgot-password" method="post" class="lx-fade-up d2" id="forgotForm" novalidate>
                    <div class="mb-4">
                        <label class="lx-label" for="emailOrUser">Email hoặc Tên đăng nhập <span class="text-danger">*</span></label>
                        <div class="lx-input-icon">
                            <i class="bi bi-envelope-at"></i>
                            <input type="text" class="lx-input" name="emailOrUser" id="emailOrUser" 
                                   value="<%= oldInput %>" placeholder="Ví dụ: ban@gmail.com hoặc username" required>
                        </div>
                        <div class="input-error-msg" id="inputError">Vui lòng nhập Email hoặc Tên đăng nhập!</div>
                    </div>

                    <button type="submit" class="btn-lx btn-lx-gold btn-lx-block" id="btnSubmit">
                        <i class="bi bi-send-check me-2"></i>
                        <span>Gửi mật khẩu mới về Gmail</span>
                    </button>
                </form>

                <div class="text-center mt-4">
                    <a href="login" class="text-muted-lx text-decoration-none small">
                        <i class="bi bi-arrow-left me-1"></i> Quay lại Đăng nhập
                    </a>
                </div>

            <% } else { %>
                <!-- GIAI ĐOẠN 2: THÔNG BÁO ĐÃ GỬI VỀ GMAIL THÀNH CÔNG -->
                <div class="text-center mb-3 lx-fade-up">
                    <div class="d-inline-flex align-items-center justify-content-center rounded-circle mb-3" 
                         style="width: 76px; height: 76px; background: rgba(46, 204, 113, 0.12); border: 2px solid #2ecc71; color: #2ecc71;">
                        <i class="bi bi-envelope-check-fill fs-1"></i>
                    </div>
                    <span class="lx-eyebrow text-success d-block mb-1">Cấp lại mật khẩu thành công!</span>
                    <h2 class="mb-2">Kiểm tra Gmail của bạn</h2>
                    <p class="text-soft small mb-0">Mật khẩu mới đã được chuyển phát an toàn đến hòm thư:</p>
                    <div class="badge bg-dark border border-secondary text-gold px-3 py-2 mt-2 fs-6">
                        <i class="bi bi-envelope me-1"></i> <%= userEmail %>
                    </div>
                </div>

                <!-- Hướng dẫn nhận thư -->
                <div class="lx-email-sent-box lx-fade-up d1">
                    <div class="lx-tip-item">
                        <i class="bi bi-inbox-fill"></i>
                        <div>
                            <strong class="text-white d-block">1. Mở Hộp thư đến (Inbox)</strong>
                            <span>Tìm email có tiêu đề <em>"[LUXE DRIVE] Mật khẩu đăng nhập mới của bạn"</em>.</span>
                        </div>
                    </div>
                    <div class="lx-tip-item mt-3">
                        <i class="bi bi-shield-exclamation"></i>
                        <div>
                            <strong class="text-white d-block">2. Kiểm tra thư rác (Spam / Junk)</strong>
                            <span>Nếu chưa nhận được sau 1-2 phút, vui lòng kiểm tra thư mục Spam hoặc mục Quảng cáo.</span>
                        </div>
                    </div>
                    <div class="lx-tip-item mt-3">
                        <i class="bi bi-key-fill"></i>
                        <div>
                            <strong class="text-white d-block">3. Đăng nhập và đổi mật khẩu</strong>
                            <span>Dùng mật khẩu trong Gmail để đăng nhập tài khoản <strong><%= username %></strong> và đổi lại mật khẩu cá nhân.</span>
                        </div>
                    </div>
                </div>

                <div class="d-grid gap-2 mt-4 lx-fade-up d2">
                    <a href="https://mail.google.com" target="_blank" class="btn-lx btn-lx-gold btn-lx-block text-center">
                        <i class="bi bi-google me-2"></i> Mở ứng dụng Gmail ngay <i class="bi bi-box-arrow-up-right small ms-1"></i>
                    </a>
                    <a href="login?oldUsername=<%= username %>" class="btn-lx btn-lx-outline btn-lx-block text-center">
                        <i class="bi bi-box-arrow-in-right me-2"></i> Đăng nhập tài khoản
                    </a>
                </div>

                <div class="text-center mt-3 lx-fade-up d3">
                    <a href="home" class="text-muted-lx text-decoration-none small">
                        <i class="bi bi-house me-1"></i> Về trang chủ
                    </a>
                </div>
            <% } %>

        </div>
    </section>
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    const forgotForm = document.getElementById('forgotForm');
    if (forgotForm) {
        const inp = document.getElementById('emailOrUser');
        const err = document.getElementById('inputError');

        inp.addEventListener('input', function() {
            this.classList.remove('is-invalid');
            err.style.display = 'none';
        });

        forgotForm.addEventListener('submit', function(e) {
            if (inp.value.trim() === '') {
                inp.classList.add('is-invalid');
                err.style.display = 'block';
                e.preventDefault();
            }
        });
    }
</script>
</body>
</html>