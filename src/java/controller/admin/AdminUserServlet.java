package controller.admin;

import dal.AccountDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;

public class AdminUserServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Account currentAdmin = (session != null) ? (Account) session.getAttribute("account") : null;
        if (currentAdmin == null || currentAdmin.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        AccountDAO accountDAO = new AccountDAO();
        String action = request.getParameter("action");

        if ("delete".equalsIgnoreCase(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                if (id == currentAdmin.getId()) {
                    response.sendRedirect("admin-users?error=CannotDeleteSelf");
                    return;
                }
                if (accountDAO.deleteAccount(id)) {
                    response.sendRedirect("admin-users?msg=Deleted");
                } else {
                    response.sendRedirect("admin-users?error=AccountHasBookings");
                }
                return;
            } catch (Exception ignored) {
            }
        }

        String keyword = request.getParameter("keyword");
        String roleRaw = request.getParameter("role");
        Integer roleFilter = null;
        try {
            if (roleRaw != null && !roleRaw.trim().isEmpty()) {
                roleFilter = Integer.parseInt(roleRaw.trim());
            }
        } catch (Exception ignored) {
        }

        List<Account> listUsers = accountDAO.getAllAccounts(keyword, roleFilter);
        request.setAttribute("listUsers", listUsers);
        request.setAttribute("keyword", keyword != null ? keyword : "");
        request.setAttribute("selectedRole", roleFilter);
        request.getRequestDispatcher("admin-users.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Account currentAdmin = (session != null) ? (Account) session.getAttribute("account") : null;
        if (currentAdmin == null || currentAdmin.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        String action = request.getParameter("action");
        AccountDAO accountDAO = new AccountDAO();

        if ("addUser".equalsIgnoreCase(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String fullname = request.getParameter("fullname");
            String phone = request.getParameter("phone");
            String email = request.getParameter("email");
            String driverLicense = request.getParameter("driverLicense");
            int role = 3;
            try { role = Integer.parseInt(request.getParameter("role")); } catch (Exception ignored) {}

            if (accountDAO.checkUserExist(username)) {
                response.sendRedirect("admin-users?error=UsernameExists");
                return;
            }
            boolean ok = accountDAO.addAccountByAdmin(username.trim(), password.trim(), role, fullname.trim(), phone.trim(), email.trim(), driverLicense != null ? driverLicense.trim() : "");
            response.sendRedirect("admin-users?" + (ok ? "msg=UserAdded" : "error=AddFailed"));
            return;
        } else if ("updateUser".equalsIgnoreCase(action)) {
            try {
                int id = Integer.parseInt(request.getParameter("id"));
                int role = Integer.parseInt(request.getParameter("role"));
                String fullname = request.getParameter("fullname");
                String phone = request.getParameter("phone");
                String email = request.getParameter("email");
                String driverLicense = request.getParameter("driverLicense");
                String newPassword = request.getParameter("newPassword");

                accountDAO.updateAccountByAdmin(id, role, fullname.trim(), phone.trim(), email.trim(), driverLicense != null ? driverLicense.trim() : "");
                if (newPassword != null && !newPassword.trim().isEmpty()) {
                    accountDAO.updatePassword(id, newPassword.trim());
                }
                response.sendRedirect("admin-users?msg=UserUpdated");
                return;
            } catch (Exception ignored) {
            }
        }

        response.sendRedirect("admin-users");
    }

    @Override
    public String getServletInfo() {
        return "AdminUserServlet - Quan ly tai khoan nguoi dung va phan quyen Admin / Staff / Customer";
    }
}
