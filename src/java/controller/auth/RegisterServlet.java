package controller.auth;

import dal.AccountDAO;
import java.io.IOException;
import java.util.regex.Pattern;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class RegisterServlet extends HttpServlet {

    // Regex kiểm tra định dạng
    private static final Pattern USERNAME_PATTERN = Pattern.compile("^[a-zA-Z0-9_]{4,30}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$");
    private static final Pattern PHONE_PATTERN = Pattern.compile("^(0[35789])[0-9]{8}$");

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String fullName = request.getParameter("fullName");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String agree = request.getParameter("agree");

        // Trim các trường chuỗi
        fullName = (fullName != null) ? fullName.trim() : "";
        username = (username != null) ? username.trim() : "";
        email = (email != null) ? email.trim() : "";
        phone = (phone != null) ? phone.trim() : "";
        password = (password != null) ? password : "";
        confirmPassword = (confirmPassword != null) ? confirmPassword : "";

        // Hàm tiện ích gửi lại form cùng dữ liệu cũ
        request.setAttribute("oldFullName", fullName);
        request.setAttribute("oldUsername", username);
        request.setAttribute("oldEmail", email);
        request.setAttribute("oldPhone", phone);

        // 1. Validate Họ và tên
        if (fullName.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Họ và tên!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        if (fullName.length() < 2 || fullName.length() > 50) {
            request.setAttribute("error", "Họ và tên phải từ 2 đến 50 ký tự!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 2. Validate Tên đăng nhập (Username)
        if (username.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Tên đăng nhập!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        if (!USERNAME_PATTERN.matcher(username).matches()) {
            request.setAttribute("error", "Tên đăng nhập phải từ 4-30 ký tự, chỉ gồm chữ cái, chữ số và dấu gạch dưới (_), không dấu cách!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 3. Validate Email
        if (email.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Email!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        if (!EMAIL_PATTERN.matcher(email).matches()) {
            request.setAttribute("error", "Định dạng Email không hợp lệ (Ví dụ: ban@gmail.com)!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 4. Validate Số điện thoại
        if (phone.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Số điện thoại!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        if (!PHONE_PATTERN.matcher(phone).matches()) {
            request.setAttribute("error", "Số điện thoại không hợp lệ! Phải gồm 10 số và bắt đầu bằng 03, 05, 07, 08 hoặc 09.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 5. Validate Mật khẩu
        if (password.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Mật khẩu!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }
        if (password.length() < 6) {
            request.setAttribute("error", "Mật khẩu phải có độ dài tối thiểu từ 6 ký tự trở lên!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 6. Validate Xác nhận Mật khẩu
        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Mật khẩu xác nhận không trùng khớp với mật khẩu đã nhập!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 7. Validate Điều khoản
        if (agree == null) {
            request.setAttribute("error", "Vui lòng đọc và tích chọn đồng ý với Điều khoản sử dụng!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // 8. Validate nghiệp vụ CSDL (Kiểm tra trùng lặp)
        AccountDAO accountDAO = new AccountDAO();
        if (accountDAO.checkUserExist(username)) {
            request.setAttribute("error", "Tên đăng nhập \"" + username + "\" đã có người sử dụng. Vui lòng chọn tên khác!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        if (accountDAO.checkEmailExist(email)) {
            request.setAttribute("error", "Email \"" + email + "\" đã được đăng ký tài khoản. Vui lòng dùng email khác hoặc Đăng nhập!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        if (accountDAO.checkPhoneExist(phone)) {
            request.setAttribute("error", "Số điện thoại \"" + phone + "\" đã được đăng ký tài khoản!");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // Đăng ký thành công vào DB
        boolean registered = accountDAO.register(username, password, fullName, phone, email);
        if (registered) {
            response.sendRedirect("login?msg=RegisterSuccess");
        } else {
            String detailErr = accountDAO.getLastError();
            if (detailErr == null || detailErr.isEmpty()) {
                detailErr = "Lỗi khi lưu dữ liệu người dùng. Vui lòng kiểm tra lại kết nối CSDL!";
            }
            request.setAttribute("error", detailErr);
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }

    @Override
    public String getServletInfo() {
        return "RegisterServlet - Dang ky tai khoan thanh vien LuxeDrive";
    }
}
