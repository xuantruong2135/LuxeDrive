<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String successMsg = (String) request.getAttribute("successMsg");
    String infoMsg = (String) request.getAttribute("infoMsg");
    String oldUsername = (String) request.getAttribute("oldUsername");
    if (oldUsername == null) oldUsername = "";
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập — LUXE DRIVE</title>
    <meta name="description" content="Đăng nhập tài khoản LUXE DRIVE để đặt xe hạng sang, quản lý đơn thuê và nhận ưu đãi thành viên.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .input-error-msg {
            color: #ff6b6b;
            font-size: 12.5px;
            margin-top: 5px;
            display: none;
        }
        .is-invalid {
            border-color: #ff6b6b !important;
            box-shadow: 0 0 0 2px rgba(255, 107, 107, 0.2) !important;
        }
        .lx-alert-success-custom {
            background: rgba(46, 204, 113, 0.12);
            border: 1px solid rgba(46, 204, 113, 0.4);
            color: #2ecc71;
            padding: 12px 16px;
            border-radius: var(--lx-radius);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .lx-alert-info-custom {
            background: rgba(52, 152, 219, 0.12);
            border: 1px solid rgba(52, 152, 219, 0.4);
            color: #3498db;
            padding: 12px 16px;
            border-radius: var(--lx-radius);
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
    </style>
</head>
<body>
<main class="lx-auth">
    <!-- Visual Brand Image -->
    <section class="lx-auth-visual" style="background-image: url('assets/images/cars/phantom.jpg');">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <div class="lx-fade-up">
            <blockquote>"Sự sang trọng không phải là điều xa xỉ — đó là cách ta trân trọng từng khoảnh khắc và nâng tầm vị thế."</blockquote>
            <span class="lx-eyebrow mb-0">LUXE DRIVE Concierge Club</span>
        </div>
    </section>

    <!-- Form Section -->
    <section class="lx-auth-form">
        <div class="lx-auth-box">
            <a href="home" class="lx-brand d-lg-none mb-4"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
            <span class="lx-eyebrow lx-fade-up">Chào mừng trở lại</span>
            <h1 class="lx-fade-up d1">Đăng nhập</h1>
            <p class="text-soft mb-4 lx-fade-up d1">Chưa có tài khoản thành viên? <a href="register" class="text-gold fw-medium">Đăng ký ngay</a></p>

            <%-- Thông báo lỗi từ Server --%>
            <% if (error != null && !error.isEmpty()) { %>
            <div class="lx-alert lx-alert-danger mb-4" id="serverError">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span><%= error %></span>
            </div>
            <% } %>

            <%-- Thông báo thành công từ Server (sau khi đăng ký) --%>
            <% if (successMsg != null && !successMsg.isEmpty()) { %>
            <div class="lx-alert-success-custom mb-4">
                <i class="bi bi-check-circle-fill fs-5"></i>
                <span><%= successMsg %></span>
            </div>
            <% } %>

            <%-- Thông báo info (sau khi đăng xuất) --%>
            <% if (infoMsg != null && !infoMsg.isEmpty()) { %>
            <div class="lx-alert-info-custom mb-4">
                <i class="bi bi-info-circle-fill fs-5"></i>
                <span><%= infoMsg %></span>
            </div>
            <% } %>

            <!-- POST -> LoginServlet (/login) -->
            <form action="${pageContext.request.contextPath}/login" method="post" class="lx-fade-up d2" id="loginForm" novalidate>
                <div class="mb-3">
                    <label class="lx-label" for="loginUsername">Tên đăng nhập hoặc Email <span class="text-danger">*</span></label>
                    <div class="lx-input-icon">
                        <i class="bi bi-person"></i>
                        <input type="text" class="lx-input" name="usernameOrEmail" id="loginUsername" 
                               value="<%= oldUsername %>" placeholder="Nhập username hoặc email..." required autocomplete="username">
                    </div>
                    <div class="input-error-msg" id="usernameError">Vui lòng nhập Tên đăng nhập hoặc Email!</div>
                </div>

                <div class="mb-3">
                    <label class="lx-label" for="loginPassword">Mật khẩu <span class="text-danger">*</span></label>
                    <div class="lx-input-icon">
                        <i class="bi bi-lock"></i>
                        <input type="password" class="lx-input" name="password" id="loginPassword" 
                               placeholder="••••••••" required autocomplete="current-password">
                        <button type="button" class="lx-eye" id="togglePasswordBtn" aria-label="Hiện mật khẩu">
                            <i class="bi bi-eye" id="eyeIcon"></i>
                        </button>
                    </div>
                    <div class="input-error-msg" id="passwordError">Vui lòng nhập Mật khẩu!</div>
                </div>

                <div class="d-flex justify-content-between align-items-center mb-4">
                    <label class="lx-check">
                        <input type="checkbox" name="remember" id="loginRemember">
                        <span class="box"></span>Ghi nhớ đăng nhập
                    </label>
                    <a href="forgot-password" class="small text-gold text-decoration-none">Quên mật khẩu?</a>
                </div>

                <button type="submit" class="btn-lx btn-lx-gold btn-lx-block" id="loginSubmit">
                    <span>Đăng nhập</span>
                    <i class="bi bi-arrow-right ms-2"></i>
                </button>
            </form>

            <div class="lx-or">hoặc</div>
            <button type="button" class="btn-lx-social w-100 border-0" id="loginGoogleBtn" data-bs-toggle="modal" data-bs-target="#googleModal">
                <i class="bi bi-google"></i>Tiếp tục với Google
            </button>

            <p class="small text-muted-lx text-center mt-5 mb-0">
                <a href="home" class="text-muted-lx text-decoration-none">
                    <i class="bi bi-arrow-left me-1"></i>Trở về trang chủ LuxeDrive
                </a>
            </p>
        </div>
    </section>
</main>

<!-- Modal Đăng nhập Google -->
<div class="modal fade" id="googleModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 440px;">
        <div class="modal-content" style="background: #18181b; border: 1px solid rgba(255,255,255,0.15); border-radius: 16px; color: #fff;">
            <div class="modal-header border-0 pb-0 justify-content-between">
                <div class="d-flex align-items-center gap-2">
                    <svg width="22" height="22" viewBox="0 0 24 24"><path fill="#4285F4" d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.8-2.4 3.68v3.05h3.88c2.27-2.09 3.665-5.17 3.665-9.17Z"/><path fill="#34A853" d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.1-6.72-4.93H1.26v3.15C3.29 21.41 7.37 24 12 24Z"/><path fill="#FBBC05" d="M5.28 14.27c-.25-.72-.38-1.49-.38-2.27s.13-1.55.38-2.27V6.58H1.26C.46 8.16 0 9.98 0 12s.46 3.84 1.26 5.42l4.02-3.15Z"/><path fill="#EA4335" d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.37 0 3.29 2.59 1.26 6.58l4.02 3.15c.95-2.83 3.6-4.98 6.72-4.98Z"/></svg>
                    <span class="fw-semibold text-white">Đăng nhập với Google</span>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body pt-3 pb-4">
                <p class="text-secondary small mb-3">Chọn tài khoản Google của bạn để truy cập hệ thống <strong class="text-gold">LUXE DRIVE</strong></p>
                
                <form action="${pageContext.request.contextPath}/google-auth" method="post" id="googleAuthForm">
                    <input type="hidden" name="googleEmail" id="hiddenGoogleEmail">
                    <input type="hidden" name="googleName" id="hiddenGoogleName">
                    
                    <div class="list-group list-group-flush mb-3 rounded border border-secondary border-opacity-25 overflow-hidden">
                        <button type="button" class="list-group-item list-group-item-action bg-transparent text-white border-secondary border-opacity-25 d-flex align-items-center gap-3 py-3 google-select-btn"
                                data-email="phamxuantruongvipprono1@gmail.com" data-name="Phạm Xuân Trường">
                            <div class="rounded-circle bg-primary text-white d-flex align-items-center justify-content-center fw-bold" style="width: 38px; height: 38px;">T</div>
                            <div class="text-start flex-fill">
                                <div class="fw-medium">Phạm Xuân Trường</div>
                                <div class="small text-secondary">phamxuantruongvipprono1@gmail.com</div>
                            </div>
                        </button>
                        <button type="button" class="list-group-item list-group-item-action bg-transparent text-white border-secondary border-opacity-25 d-flex align-items-center gap-3 py-3 google-select-btn"
                                data-email="truong213@gmail.com" data-name="Trường Phạm (truong213)">
                            <div class="rounded-circle bg-danger text-white d-flex align-items-center justify-content-center fw-bold" style="width: 38px; height: 38px;">P</div>
                            <div class="text-start flex-fill">
                                <div class="fw-medium">Trường Phạm</div>
                                <div class="small text-secondary">truong213@gmail.com</div>
                            </div>
                        </button>
                    </div>

                    <!-- Nhập email Google khác -->
                    <div class="p-3 rounded border border-secondary border-opacity-25 bg-black bg-opacity-25">
                        <label class="small text-secondary mb-1">Hoặc nhập email Google khác của bạn:</label>
                        <div class="input-group">
                            <input type="email" class="form-control bg-dark text-white border-secondary" id="customGoogleEmail" placeholder="ten_cua_ban@gmail.com">
                            <button type="button" class="btn btn-outline-warning" id="customGoogleSubmit">Đăng nhập</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Toggle Ẩn / Hiện Mật khẩu
    const toggleBtn = document.getElementById('togglePasswordBtn');
    const pwdInput = document.getElementById('loginPassword');
    const eyeIcon = document.getElementById('eyeIcon');

    if (toggleBtn && pwdInput) {
        toggleBtn.addEventListener('click', function() {
            if (pwdInput.type === 'password') {
                pwdInput.type = 'text';
                eyeIcon.classList.remove('bi-eye');
                eyeIcon.classList.add('bi-eye-slash');
            } else {
                pwdInput.type = 'password';
                eyeIcon.classList.remove('bi-eye-slash');
                eyeIcon.classList.add('bi-eye');
            }
        });
    }

    // Validate Client-side khi Submit Form
    const loginForm = document.getElementById('loginForm');
    const usernameInput = document.getElementById('loginUsername');
    const usernameError = document.getElementById('usernameError');
    const passwordError = document.getElementById('passwordError');

    // Xóa lỗi khi gõ
    usernameInput.addEventListener('input', function() {
        if (this.value.trim().length > 0) {
            this.classList.remove('is-invalid');
            usernameError.style.display = 'none';
        }
    });

    pwdInput.addEventListener('input', function() {
        if (this.value.trim().length > 0) {
            this.classList.remove('is-invalid');
            passwordError.style.display = 'none';
        }
    });

    loginForm.addEventListener('submit', function(e) {
        let isValid = true;

        const uVal = usernameInput.value.trim();
        const pVal = pwdInput.value.trim();

        if (uVal === '') {
            usernameInput.classList.add('is-invalid');
            usernameError.textContent = 'Vui lòng nhập Tên đăng nhập hoặc Email!';
            usernameError.style.display = 'block';
            isValid = false;
        } else {
            usernameInput.classList.remove('is-invalid');
            usernameError.style.display = 'none';
        }

        if (pVal === '') {
            pwdInput.classList.add('is-invalid');
            passwordError.textContent = 'Vui lòng nhập Mật khẩu!';
            passwordError.style.display = 'block';
            isValid = false;
        } else {
            pwdInput.classList.remove('is-invalid');
            passwordError.style.display = 'none';
        }

        if (!isValid) {
            e.preventDefault();
        }
    });

    // Xử lý chọn tài khoản Google trong Modal
    document.querySelectorAll('.google-select-btn').forEach(btn => {
        btn.addEventListener('click', function() {
            document.getElementById('hiddenGoogleEmail').value = this.dataset.email;
            document.getElementById('hiddenGoogleName').value = this.dataset.name;
            document.getElementById('googleAuthForm').submit();
        });
    });

    const customSubmit = document.getElementById('customGoogleSubmit');
    const customEmail = document.getElementById('customGoogleEmail');
    if (customSubmit && customEmail) {
        customSubmit.addEventListener('click', function() {
            const val = customEmail.value.trim();
            if (val === '' || !val.includes('@')) {
                alert('Vui lòng nhập địa chỉ email Google hợp lệ (ví dụ: tenban@gmail.com)!');
                customEmail.focus();
                return;
            }
            document.getElementById('hiddenGoogleEmail').value = val;
            document.getElementById('hiddenGoogleName').value = val.split('@')[0];
            document.getElementById('googleAuthForm').submit();
        });
    }
</script>
</body>
</html>
