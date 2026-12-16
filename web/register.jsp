<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" language="java" %>
<%
    String error = (String) request.getAttribute("error");
    String oldFullName = (String) request.getAttribute("oldFullName");
    String oldUsername = (String) request.getAttribute("oldUsername");
    String oldEmail = (String) request.getAttribute("oldEmail");
    String oldPhone = (String) request.getAttribute("oldPhone");

    if (oldFullName == null) oldFullName = "";
    if (oldUsername == null) oldUsername = "";
    if (oldEmail == null) oldEmail = "";
    if (oldPhone == null) oldPhone = "";
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng ký thành viên — LUXE DRIVE</title>
    <meta name="description" content="Đăng ký thành viên LUXE DRIVE để nhận đặc quyền thuê xe sang, tích lũy điểm thưởng và dịch vụ Concierge thượng lưu.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600&family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500;1,600;1,700&family=Great+Vibes&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="css/style.css?v=5" rel="stylesheet">
    <style>
        .input-error-msg {
            color: #ff6b6b;
            font-size: 12px;
            margin-top: 4px;
            display: none;
        }
        .is-invalid {
            border-color: #ff6b6b !important;
            box-shadow: 0 0 0 2px rgba(255, 107, 107, 0.2) !important;
        }
        .lx-auth-box {
            max-width: 520px;
        }
        .pwd-strength-bar {
            height: 4px;
            border-radius: 2px;
            background: #2a2a30;
            margin-top: 6px;
            overflow: hidden;
            display: none;
        }
        .pwd-strength-fill {
            height: 100%;
            width: 0%;
            transition: all .3s;
        }
    </style>
</head>
<body>
<main class="lx-auth">
    <!-- Visual Image -->
    <section class="lx-auth-visual" style="background-image: url('assets/images/cars/urus.jpg');">
        <a href="home" class="lx-brand"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
        <div class="lx-fade-up">
            <blockquote>"Trở thành thành viên thượng lưu — Nhận ngay <span class="text-gold">ưu đãi 15%</span> và dịch vụ tài xế riêng cho hành trình đầu tiên."</blockquote>
            <span class="lx-eyebrow mb-0">Exclusive Luxury Membership</span>
        </div>
    </section>

    <!-- Registration Form -->
    <section class="lx-auth-form">
        <div class="lx-auth-box">
            <a href="home" class="lx-brand d-lg-none mb-4"><span class="lx-brand-mark">L</span>LUXE DRIVE</a>
            <span class="lx-eyebrow lx-fade-up">Thành viên mới</span>
            <h1 class="lx-fade-up d1">Tạo tài khoản</h1>
            <p class="text-soft mb-4 lx-fade-up d1">Đã có tài khoản thành viên? <a href="login" class="text-gold fw-medium">Đăng nhập</a></p>

            <%-- Thông báo lỗi từ Server --%>
            <% if (error != null && !error.isEmpty()) { %>
            <div class="lx-alert lx-alert-danger mb-4" id="serverError">
                <i class="bi bi-exclamation-triangle-fill"></i>
                <span><%= error %></span>
            </div>
            <% } %>

            <!-- POST -> RegisterServlet (/register) -->
            <form action="register" method="post" class="lx-fade-up d2" id="registerForm" novalidate>
                
                <!-- Họ và tên -->
                <div class="mb-3">
                    <label class="lx-label" for="regName">Họ và tên <span class="text-danger">*</span></label>
                    <div class="lx-input-icon">
                        <i class="bi bi-person"></i>
                        <input type="text" class="lx-input" name="fullName" id="regName" 
                               value="<%= oldFullName %>" placeholder="Ví dụ: Nguyễn Văn Hùng" required>
                    </div>
                    <div class="input-error-msg" id="nameError">Vui lòng nhập Họ và tên (tối thiểu 2 ký tự)!</div>
                </div>

                <!-- Tên đăng nhập -->
                <div class="mb-3">
                    <label class="lx-label" for="regUsername">Tên đăng nhập (Username) <span class="text-danger">*</span></label>
                    <div class="lx-input-icon">
                        <i class="bi bi-person-badge"></i>
                        <input type="text" class="lx-input" name="username" id="regUsername" 
                               value="<%= oldUsername %>" placeholder="Từ 4-30 ký tự, không dấu cách" required autocomplete="username">
                    </div>
                    <div class="input-error-msg" id="usernameError">Tên đăng nhập từ 4-30 ký tự, chỉ gồm chữ, số và dấu gạch dưới (_)!</div>
                </div>

                <!-- Email & SĐT trên 2 cột -->
                <div class="row g-3 mb-3">
                    <div class="col-sm-6">
                        <label class="lx-label" for="regEmail">Email <span class="text-danger">*</span></label>
                        <div class="lx-input-icon">
                            <i class="bi bi-envelope"></i>
                            <input type="email" class="lx-input" name="email" id="regEmail" 
                                   value="<%= oldEmail %>" placeholder="ban@email.com" required autocomplete="email">
                        </div>
                        <div class="input-error-msg" id="emailError">Email không hợp lệ (ví dụ: ban@gmail.com)!</div>
                    </div>
                    <div class="col-sm-6">
                        <label class="lx-label" for="regPhone">Số điện thoại <span class="text-danger">*</span></label>
                        <div class="lx-input-icon">
                            <i class="bi bi-telephone"></i>
                            <input type="tel" class="lx-input" name="phone" id="regPhone" 
                                   value="<%= oldPhone %>" placeholder="09xx xxx xxx" required autocomplete="tel">
                        </div>
                        <div class="input-error-msg" id="phoneError">Số điện thoại VN 10 số (bắt đầu 03, 05, 07, 08, 09)!</div>
                    </div>
                </div>

                <!-- Mật khẩu -->
                <div class="mb-3">
                    <label class="lx-label" for="regPassword">Mật khẩu <span class="text-danger">*</span></label>
                    <div class="lx-input-icon">
                        <i class="bi bi-lock"></i>
                        <input type="password" class="lx-input" name="password" id="regPassword" 
                               placeholder="Tối thiểu 6 ký tự" minlength="6" required autocomplete="new-password">
                        <button type="button" class="lx-eye" id="toggleRegPwdBtn" aria-label="Hiện mật khẩu">
                            <i class="bi bi-eye" id="regEyeIcon"></i>
                        </button>
                    </div>
                    <div class="pwd-strength-bar" id="pwdStrengthBar">
                        <div class="pwd-strength-fill" id="pwdStrengthFill"></div>
                    </div>
                    <div class="input-error-msg" id="pwdError">Mật khẩu phải có tối thiểu 6 ký tự!</div>
                </div>

                <!-- Xác nhận mật khẩu -->
                <div class="mb-4">
                    <label class="lx-label" for="regConfirm">Xác nhận mật khẩu <span class="text-danger">*</span></label>
                    <div class="lx-input-icon">
                        <i class="bi bi-shield-lock"></i>
                        <input type="password" class="lx-input" name="confirmPassword" id="regConfirm" 
                               placeholder="Nhập lại mật khẩu..." required autocomplete="new-password">
                        <button type="button" class="lx-eye" id="toggleRegConfirmBtn" aria-label="Hiện mật khẩu">
                            <i class="bi bi-eye" id="regConfirmEyeIcon"></i>
                        </button>
                    </div>
                    <div class="input-error-msg" id="confirmError">Mật khẩu xác nhận không trùng khớp!</div>
                </div>

                <!-- Điều khoản sử dụng -->
                <div class="mb-4">
                    <label class="lx-check">
                        <input type="checkbox" name="agree" id="regAgree" required>
                        <span class="box"></span>
                        <span>Tôi đồng ý với&nbsp;<a href="javascript:void(0)" onclick="alert('Điều khoản LuxeDrive: Cam kết cung cấp thông tin chính xác, tuân thủ luật an toàn giao thông và quy chế bàn giao xe.');" class="text-gold">Điều khoản dịch vụ & Chính sách bảo mật</a></span>
                    </label>
                    <div class="input-error-msg" id="agreeError">Bạn cần đồng ý với Điều khoản dịch vụ để tạo tài khoản!</div>
                </div>

                <!-- Submit Button -->
                <button type="submit" class="btn-lx btn-lx-gold btn-lx-block" id="registerSubmit">
                    <span>Đăng ký thành viên</span>
                    <i class="bi bi-check2-circle ms-2"></i>
                </button>
            </form>

            <div class="lx-or">hoặc</div>
            <button type="button" class="btn-lx-social w-100 border-0" id="registerGoogleBtn" data-bs-toggle="modal" data-bs-target="#googleModal">
                <i class="bi bi-google"></i>Đăng ký nhanh với Google
            </button>

            <p class="small text-muted-lx text-center mt-5 mb-0">
                <a href="home" class="text-muted-lx text-decoration-none">
                    <i class="bi bi-arrow-left me-1"></i>Trở về trang chủ LuxeDrive
                </a>
            </p>
        </div>
    </section>
</main>

<!-- Modal Đăng ký Google -->
<div class="modal fade" id="googleModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" style="max-width: 440px;">
        <div class="modal-content" style="background: #18181b; border: 1px solid rgba(255,255,255,0.15); border-radius: 16px; color: #fff;">
            <div class="modal-header border-0 pb-0 justify-content-between">
                <div class="d-flex align-items-center gap-2">
                    <svg width="22" height="22" viewBox="0 0 24 24"><path fill="#4285F4" d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.8-2.4 3.68v3.05h3.88c2.27-2.09 3.665-5.17 3.665-9.17Z"/><path fill="#34A853" d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.1-6.72-4.93H1.26v3.15C3.29 21.41 7.37 24 12 24Z"/><path fill="#FBBC05" d="M5.28 14.27c-.25-.72-.38-1.49-.38-2.27s.13-1.55.38-2.27V6.58H1.26C.46 8.16 0 9.98 0 12s.46 3.84 1.26 5.42l4.02-3.15Z"/><path fill="#EA4335" d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.37 0 3.29 2.59 1.26 6.58l4.02 3.15c.95-2.83 3.6-4.98 6.72-4.98Z"/></svg>
                    <span class="fw-semibold text-white">Đăng ký bằng tài khoản Google</span>
                </div>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body pt-3 pb-4">
                <p class="text-secondary small mb-3">Chọn tài khoản Google của bạn để tự động tạo tài khoản <strong class="text-gold">LUXE DRIVE</strong></p>
                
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
                            <button type="button" class="btn btn-outline-warning" id="customGoogleSubmit">Tạo tài khoản</button>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // 1. Toggle ẩn/hiện mật khẩu
    const toggleRegPwd = document.getElementById('toggleRegPwdBtn');
    const pwdInput = document.getElementById('regPassword');
    const regEyeIcon = document.getElementById('regEyeIcon');

    if (toggleRegPwd && pwdInput) {
        toggleRegPwd.addEventListener('click', function() {
            if (pwdInput.type === 'password') {
                pwdInput.type = 'text';
                regEyeIcon.classList.replace('bi-eye', 'bi-eye-slash');
            } else {
                pwdInput.type = 'password';
                regEyeIcon.classList.replace('bi-eye-slash', 'bi-eye');
            }
        });
    }

    const toggleRegConfirm = document.getElementById('toggleRegConfirmBtn');
    const confirmInput = document.getElementById('regConfirm');
    const regConfirmEyeIcon = document.getElementById('regConfirmEyeIcon');

    if (toggleRegConfirm && confirmInput) {
        toggleRegConfirm.addEventListener('click', function() {
            if (confirmInput.type === 'password') {
                confirmInput.type = 'text';
                regConfirmEyeIcon.classList.replace('bi-eye', 'bi-eye-slash');
            } else {
                confirmInput.type = 'password';
                regConfirmEyeIcon.classList.replace('bi-eye-slash', 'bi-eye');
            }
        });
    }

    // 2. Độ mạnh mật khẩu (Password Strength Indicator)
    const strengthBar = document.getElementById('pwdStrengthBar');
    const strengthFill = document.getElementById('pwdStrengthFill');
    pwdInput.addEventListener('input', function() {
        const val = this.value;
        if (val.length > 0) {
            strengthBar.style.display = 'block';
            let score = 0;
            if (val.length >= 6) score++;
            if (val.length >= 8) score++;
            if (/[0-9]/.test(val)) score++;
            if (/[A-Z]/.test(val) || /[^A-Za-z0-9]/.test(val)) score++;

            if (score <= 1) {
                strengthFill.style.width = '25%';
                strengthFill.style.background = '#e74c3c';
            } else if (score === 2) {
                strengthFill.style.width = '50%';
                strengthFill.style.background = '#f39c12';
            } else if (score === 3) {
                strengthFill.style.width = '75%';
                strengthFill.style.background = '#f1c40f';
            } else {
                strengthFill.style.width = '100%';
                strengthFill.style.background = '#2ecc71';
            }
        } else {
            strengthBar.style.display = 'none';
        }
    });

    // 3. Client-side Realtime Validation
    const nameInput = document.getElementById('regName');
    const usernameInput = document.getElementById('regUsername');
    const emailInput = document.getElementById('regEmail');
    const phoneInput = document.getElementById('regPhone');
    const agreeCheck = document.getElementById('regAgree');

    const nameError = document.getElementById('nameError');
    const usernameError = document.getElementById('usernameError');
    const emailError = document.getElementById('emailError');
    const phoneError = document.getElementById('phoneError');
    const pwdError = document.getElementById('pwdError');
    const confirmError = document.getElementById('confirmError');
    const agreeError = document.getElementById('agreeError');

    const usernameRegex = /^[a-zA-Z0-9_]{4,30}$/;
    const emailRegex = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    const phoneRegex = /^(0[35789])[0-9]{8}$/;

    // Clear error khi người dùng gõ
    [nameInput, usernameInput, emailInput, phoneInput, pwdInput, confirmInput].forEach(inp => {
        inp.addEventListener('input', function() {
            this.classList.remove('is-invalid');
        });
    });

    nameInput.addEventListener('input', () => nameError.style.display = 'none');
    usernameInput.addEventListener('input', () => usernameError.style.display = 'none');
    emailInput.addEventListener('input', () => emailError.style.display = 'none');
    phoneInput.addEventListener('input', () => phoneError.style.display = 'none');
    pwdInput.addEventListener('input', () => pwdError.style.display = 'none');
    confirmInput.addEventListener('input', () => confirmError.style.display = 'none');
    agreeCheck.addEventListener('change', () => agreeError.style.display = 'none');

    // Submit Validation
    const registerForm = document.getElementById('registerForm');
    registerForm.addEventListener('submit', function(e) {
        let isValid = true;

        // 1. Họ và tên
        const nameVal = nameInput.value.trim();
        if (nameVal.length < 2 || nameVal.length > 50) {
            nameInput.classList.add('is-invalid');
            nameError.style.display = 'block';
            isValid = false;
        } else {
            nameInput.classList.remove('is-invalid');
            nameError.style.display = 'none';
        }

        // 2. Tên đăng nhập
        const uVal = usernameInput.value.trim();
        if (!usernameRegex.test(uVal)) {
            usernameInput.classList.add('is-invalid');
            usernameError.style.display = 'block';
            isValid = false;
        } else {
            usernameInput.classList.remove('is-invalid');
            usernameError.style.display = 'none';
        }

        // 3. Email
        const emailVal = emailInput.value.trim();
        if (!emailRegex.test(emailVal)) {
            emailInput.classList.add('is-invalid');
            emailError.style.display = 'block';
            isValid = false;
        } else {
            emailInput.classList.remove('is-invalid');
            emailError.style.display = 'none';
        }

        // 4. Phone
        const phoneVal = phoneInput.value.trim();
        if (!phoneRegex.test(phoneVal)) {
            phoneInput.classList.add('is-invalid');
            phoneError.style.display = 'block';
            isValid = false;
        } else {
            phoneInput.classList.remove('is-invalid');
            phoneError.style.display = 'none';
        }

        // 5. Password
        const pwdVal = pwdInput.value;
        if (pwdVal.length < 6) {
            pwdInput.classList.add('is-invalid');
            pwdError.style.display = 'block';
            isValid = false;
        } else {
            pwdInput.classList.remove('is-invalid');
            pwdError.style.display = 'none';
        }

        // 6. Confirm Password
        const confirmVal = confirmInput.value;
        if (confirmVal !== pwdVal || confirmVal === '') {
            confirmInput.classList.add('is-invalid');
            confirmError.style.display = 'block';
            isValid = false;
        } else {
            confirmInput.classList.remove('is-invalid');
            confirmError.style.display = 'none';
        }

        // 7. Agree Terms
        if (!agreeCheck.checked) {
            agreeError.style.display = 'block';
            isValid = false;
        } else {
            agreeError.style.display = 'none';
        }

        if (!isValid) {
            e.preventDefault();
        }
    });

    // Xử lý chọn tài khoản Google trong Modal Đăng ký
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
