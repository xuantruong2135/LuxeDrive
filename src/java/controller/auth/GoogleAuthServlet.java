package controller.auth;

import dal.AccountDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;

public class GoogleAuthServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String googleEmail = request.getParameter("googleEmail");
        String googleName = request.getParameter("googleName");

        if (googleEmail == null || googleEmail.trim().isEmpty()) {
            response.sendRedirect("login");
            return;
        }

        if (googleName == null || googleName.trim().isEmpty()) {
            googleName = googleEmail.split("@")[0];
        }

        AccountDAO accountDAO = new AccountDAO();
        Account account = accountDAO.registerOrLoginGoogle(googleEmail.trim(), googleName.trim());

        if (account != null) {
            HttpSession session = request.getSession();
            session.setAttribute("account", account);

            if (account.getRole() == 1) {
                response.sendRedirect("admin-cars");
            } else if (account.getRole() == 2) {
                response.sendRedirect("staff-dashboard");
            } else {
                response.sendRedirect("home");
            }
        } else {
            request.setAttribute("error", "Đăng nhập Google không thành công. Vui lòng thử lại!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    @Override
    public String getServletInfo() {
        return "GoogleAuthServlet - Dang nhap nhanh qua Google";
    }
}
