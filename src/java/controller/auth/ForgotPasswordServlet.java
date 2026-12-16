package controller.auth;

import dal.AccountDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Account;
import util.EmailService;

public class ForgotPasswordServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String emailOrUser = request.getParameter("emailOrUser");
        if (emailOrUser == null || emailOrUser.trim().isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập địa chỉ Email hoặc Tên đăng nhập của bạn!");
            request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            return;
        }

        emailOrUser = emailOrUser.trim();
        request.setAttribute("oldInput", emailOrUser);

        AccountDAO accountDAO = new AccountDAO();
        Account account = accountDAO.getAccountByEmailOrUsername(emailOrUser);

        if (account == null) {
            request.setAttribute("error", "Không tìm thấy tài khoản nào khớp với thông tin \"" + emailOrUser + "\". Vui lòng kiểm tra lại hoặc Đăng ký mới!");
            request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            return;
        }

        if (account.getEmail() == null || account.getEmail().trim().isEmpty() || !account.getEmail().contains("@")) {
            request.setAttribute("error", "Tài khoản này chưa có địa chỉ Email hợp lệ để nhận mật khẩu. Vui lòng liên hệ hỗ trợ!");
            request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
            return;
        }

        // Tạo mật khẩu mới ngẫu nhiên (VD: Luxe@ + 6 chữ số)
        int randomCode = (int)(Math.random() * 900000 + 100000);
        String newPassword = "Luxe@" + randomCode;

        // Gửi email thực tế trước khi đổi mật khẩu để tránh làm hỏng mật khẩu hiện tại nếu gửi thất bại
        boolean emailSent = EmailService.sendNewPassword(account.getEmail(), account.getFullname(), account.getUsername(), newPassword);

        if (emailSent) {
            // Gửi email thành công -> Cập nhật mật khẩu mới vào cơ sở dữ liệu
            accountDAO.updatePassword(account.getId(), newPassword);

            request.setAttribute("resetSuccess", true);
            request.setAttribute("userEmail", account.getEmail());
            request.setAttribute("userFullName", account.getFullname());
            request.setAttribute("username", account.getUsername());
        } else {
            // Gửi thất bại -> Thông báo lỗi rõ ràng cho người dùng
            String errDetail = EmailService.getLastError();
            if (errDetail != null && errDetail.contains("535")) {
                request.setAttribute("error", "Không thể gửi thư: Máy chủ Google từ chối tài khoản gửi thư (" + EmailService.getSenderEmail() + ") do Mật khẩu ứng dụng (App Password) chưa chính xác hoặc đã hết hạn. Vui lòng cập nhật App Password trong EmailService.java!");
            } else {
                request.setAttribute("error", "Không thể gửi thư qua máy chủ Gmail. Chi tiết lỗi: " + (errDetail != null ? errDetail : "Lỗi kết nối mạng"));
            }
        }

        request.getRequestDispatcher("forgot-password.jsp").forward(request, response);
    }

    @Override
    public String getServletInfo() {
        return "ForgotPasswordServlet - Khoi phuc mat khau qua Gmail";
    }
}
