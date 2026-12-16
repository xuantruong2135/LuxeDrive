package controller.user;

import dal.AccountDAO;
import dal.BookingDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Booking;

public class ProfileServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        Account sessionAcc = (session != null) ? (Account) session.getAttribute("account") : null;

        if (sessionAcc == null) {
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        AccountDAO accountDAO = new AccountDAO();
        BookingDAO bookingDAO = new BookingDAO();

        // Lay thong tin moi nhat tu Database
        Account freshAcc = accountDAO.getAccountById(sessionAcc.getId());
        if (freshAcc == null) {
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        session.setAttribute("account", freshAcc);

        String tab = request.getParameter("tab");
        if (tab != null && !tab.trim().isEmpty()) {
            request.setAttribute("activeTab", tab.trim());
        }

        // Lay lich su dat xe cua nguoi dung
        List<Booking> bookings = bookingDAO.getBookingsByAccountId(freshAcc.getId());

        request.setAttribute("userAccount", freshAcc);
        request.setAttribute("bookings", bookings);
        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Account sessionAcc = (session != null) ? (Account) session.getAttribute("account") : null;

        if (sessionAcc == null) {
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        AccountDAO accountDAO = new AccountDAO();
        BookingDAO bookingDAO = new BookingDAO();

        String action = request.getParameter("action");
        if (action == null || action.trim().isEmpty()) {
            action = "updateProfile";
        }

        Account currentAcc = accountDAO.getAccountById(sessionAcc.getId());
        if (currentAcc == null) {
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        if ("updateProfile".equals(action)) {
            handleUpdateProfile(request, currentAcc, session, accountDAO);
        } else if ("changePassword".equals(action)) {
            handleChangePassword(request, currentAcc, session, accountDAO);
        } else if ("cancelBooking".equals(action)) {
            handleCancelBooking(request, currentAcc, bookingDAO);
        }

        // Lay lai thong tin va danh sach booking de hien thi
        Account updatedAcc = accountDAO.getAccountById(currentAcc.getId());
        List<Booking> bookings = bookingDAO.getBookingsByAccountId(currentAcc.getId());
        request.setAttribute("userAccount", updatedAcc);
        request.setAttribute("bookings", bookings);

        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }

    private void handleUpdateProfile(HttpServletRequest request, Account currentAcc, HttpSession session, AccountDAO accountDAO) {
        String fullname = request.getParameter("fullname");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String driverLicense = request.getParameter("driverLicense");

        fullname = (fullname != null) ? fullname.trim() : "";
        phone = (phone != null) ? phone.trim() : "";
        email = (email != null) ? email.trim() : "";
        driverLicense = (driverLicense != null) ? driverLicense.trim() : "";

        // Validation
        if (fullname.isEmpty()) {
            request.setAttribute("errorMsg", "Họ và tên không được để trống!");
            request.setAttribute("activeTab", "profile");
            return;
        }

        if (phone.isEmpty()) {
            request.setAttribute("errorMsg", "Số điện thoại không được để trống!");
            request.setAttribute("activeTab", "profile");
            return;
        }

        if (!phone.matches("^0[0-9]{9,10}$")) {
            request.setAttribute("errorMsg", "Số điện thoại không đúng định dạng (bắt đầu bằng 0, gồm 10 hoặc 11 chữ số)!");
            request.setAttribute("activeTab", "profile");
            return;
        }

        if (email.isEmpty() || !email.matches("^[\\w-\\.]+@([\\w-]+\\.)+[\\w-]{2,4}$")) {
            request.setAttribute("errorMsg", "Địa chỉ Email không hợp lệ!");
            request.setAttribute("activeTab", "profile");
            return;
        }

        if (accountDAO.checkEmailExistExceptId(email, currentAcc.getId())) {
            request.setAttribute("errorMsg", "Địa chỉ Email \"" + email + "\" đã được sử dụng bởi một tài khoản khác!");
            request.setAttribute("activeTab", "profile");
            return;
        }

        if (accountDAO.checkPhoneExistExceptId(phone, currentAcc.getId())) {
            request.setAttribute("errorMsg", "Số điện thoại \"" + phone + "\" đã được sử dụng bởi một tài khoản khác!");
            request.setAttribute("activeTab", "profile");
            return;
        }

        boolean success = accountDAO.updateProfile(currentAcc.getId(), fullname, phone, email, driverLicense);
        if (success) {
            Account fresh = accountDAO.getAccountById(currentAcc.getId());
            session.setAttribute("account", fresh);
            request.setAttribute("successMsg", "Cập nhật thông tin cá nhân thành công!");
        } else {
            request.setAttribute("errorMsg", "Không thể cập nhật hồ sơ: " + accountDAO.getLastError());
        }
        request.setAttribute("activeTab", "profile");
    }

    private void handleChangePassword(HttpServletRequest request, Account currentAcc, HttpSession session, AccountDAO accountDAO) {
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        currentPassword = (currentPassword != null) ? currentPassword.trim() : "";
        newPassword = (newPassword != null) ? newPassword.trim() : "";
        confirmPassword = (confirmPassword != null) ? confirmPassword.trim() : "";

        if (currentPassword.isEmpty() || newPassword.isEmpty() || confirmPassword.isEmpty()) {
            request.setAttribute("pwdErrorMsg", "Vui lòng nhập đầy đủ tất cả các trường mật khẩu!");
            request.setAttribute("activeTab", "password");
            return;
        }

        if (!currentPassword.equals(currentAcc.getPassword())) {
            request.setAttribute("pwdErrorMsg", "Mật khẩu hiện tại không chính xác!");
            request.setAttribute("activeTab", "password");
            return;
        }

        if (newPassword.length() < 6) {
            request.setAttribute("pwdErrorMsg", "Mật khẩu mới phải có ít nhất 6 ký tự!");
            request.setAttribute("activeTab", "password");
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            request.setAttribute("pwdErrorMsg", "Xác nhận mật khẩu mới không trùng khớp!");
            request.setAttribute("activeTab", "password");
            return;
        }

        boolean success = accountDAO.updatePassword(currentAcc.getId(), newPassword);
        if (success) {
            currentAcc.setPassword(newPassword);
            session.setAttribute("account", currentAcc);
            request.setAttribute("pwdSuccessMsg", "Đổi mật khẩu thành công!");
        } else {
            request.setAttribute("pwdErrorMsg", "Không thể cập nhật mật khẩu, vui lòng thử lại sau!");
        }
        request.setAttribute("activeTab", "password");
    }

    private void handleCancelBooking(HttpServletRequest request, Account currentAcc, BookingDAO bookingDAO) {
        String bookingIdRaw = request.getParameter("bookingId");
        try {
            int bookingId = Integer.parseInt(bookingIdRaw);
            Booking bk = bookingDAO.getBookingById(bookingId);
            if (bk != null && bk.getAccountId() == currentAcc.getId() && bk.getStatus() == 1) {
                bookingDAO.updateBookingStatus(bookingId, 5);
                request.setAttribute("bookingSuccessMsg", "Đã hủy đơn đặt xe #BK-" + bookingId + " thành công!");
            } else {
                request.setAttribute("bookingErrorMsg", "Chỉ có thể hủy đơn đặt xe đang ở trạng thái Chờ duyệt!");
            }
        } catch (Exception e) {
            request.setAttribute("bookingErrorMsg", "Mã đơn đặt xe không hợp lệ!");
        }
        request.setAttribute("activeTab", "bookings");
    }

    @Override
    public String getServletInfo() {
        return "ProfileServlet - Quan ly ho so ca nhan, GPLX va lich su dat xe";
    }
}
