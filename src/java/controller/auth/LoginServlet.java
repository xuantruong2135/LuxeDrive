package controller.auth;

import dal.AccountDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;

public class LoginServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Account currentAcc = (Account) session.getAttribute("account");

        // Nếu đã đăng nhập thì tự động chuyển hướng theo quyền
        if (currentAcc != null) {
            redirectByRole(currentAcc.getRole(), request, response);
            return;
        }

        // Nhận sẵn username từ trang quên mật khẩu (nếu có)
        String oldUserParam = request.getParameter("oldUsername");
        if (oldUserParam != null && !oldUserParam.trim().isEmpty()) {
            request.setAttribute("oldUsername", oldUserParam.trim());
        }

        // Nhận thông báo từ các trang khác chuyển sang (qua query params)
        String msg = request.getParameter("msg");
        if ("RegisterSuccess".equals(msg)) {
            request.setAttribute("successMsg", "Đăng ký tài khoản thành công! Vui lòng đăng nhập để trải nghiệm.");
        } else if ("LoggedOut".equals(msg)) {
            request.setAttribute("infoMsg", "Bạn đã đăng xuất thành công khỏi hệ thống.");
        }

        String err = request.getParameter("error");
        if ("AccessDenied".equals(err)) {
            request.setAttribute("error", "Khu vực giới hạn! Vui lòng đăng nhập tài khoản Quản trị viên (Admin).");
        } else if ("RequireLogin".equals(err)) {
            request.setAttribute("error", "Vui lòng đăng nhập trước khi thực hiện đặt xe!");
        }

        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String usernameOrEmail = request.getParameter("usernameOrEmail");
        String password = request.getParameter("password");

        if (usernameOrEmail == null || usernameOrEmail.trim().isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Tên đăng nhập hoặc Email!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }
        if (password == null || password.trim().isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập Mật khẩu!");
            request.setAttribute("oldUsername", usernameOrEmail.trim());
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        usernameOrEmail = usernameOrEmail.trim();

        AccountDAO accountDAO = new AccountDAO();
        Account account = accountDAO.login(usernameOrEmail, password);

        if (account == null) {
            request.setAttribute("error", "Tài khoản hoặc Mật khẩu không chính xác. Vui lòng kiểm tra lại!");
            request.setAttribute("oldUsername", usernameOrEmail);
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // Đăng nhập thành công -> Lưu session
        HttpSession session = request.getSession();
        session.setAttribute("account", account);

        // Kiểm tra xem có URL được lưu để redirect về không (từ BookingServlet)
        String redirectUrl = (String) session.getAttribute("redirectAfterLogin");
        if (redirectUrl != null && !redirectUrl.isEmpty() && account.getRole() == 3) {
            session.removeAttribute("redirectAfterLogin");
            response.sendRedirect(request.getContextPath() + "/" + redirectUrl);
            return;
        }

        // Phân quyền điều hướng theo Role
        redirectByRole(account.getRole(), request, response);
    }

    private void redirectByRole(int role, HttpServletRequest request, HttpServletResponse response) throws IOException {
        String base = request.getContextPath();
        if (role == 1) {
           
            response.sendRedirect(base + "/admin-dashboard");
        } else if (role == 2) {
       
            response.sendRedirect(base + "/staff-dashboard");
        } else {
      
            response.sendRedirect(base + "/home");
        }
    }

    @Override
    public String getServletInfo() {
        return "LoginServlet - Xu ly dang nhap he thong LuxeDrive";
    }
}
