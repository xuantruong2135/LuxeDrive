package controller.user;

import dal.BookingDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Booking;

public class PaymentServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        String idRaw = request.getParameter("bookingId");
        if (idRaw == null || idRaw.trim().isEmpty()) {
            idRaw = request.getParameter("id");
        }

        int bookingId = 0;
        try {
            if (idRaw != null) {
                bookingId = Integer.parseInt(idRaw.trim());
            }
        } catch (NumberFormatException ignored) {
        }

        BookingDAO bookingDAO = new BookingDAO();
        Booking booking = bookingDAO.getBookingById(bookingId);

        if (booking == null) {
            response.sendRedirect(request.getContextPath() + "/profile?error=BookingNotFound");
            return;
        }

        // Chỉ chủ đơn hoặc Admin/Staff mới được xem trang thanh toán của đơn này
        if (booking.getAccountId() != account.getId() && account.getRole() != 1 && account.getRole() != 2) {
            response.sendRedirect(request.getContextPath() + "/profile?error=AccessDenied");
            return;
        }

        long depositAmount = Math.round(booking.getDepositAmount());
        long fullAmount = Math.round(booking.getTotalAmount());
        String transferCode = "LUXEDRIVE BK" + booking.getId();

        request.setAttribute("booking", booking);
        request.setAttribute("depositAmount", depositAmount);
        request.setAttribute("fullAmount", fullAmount);
        request.setAttribute("transferCode", transferCode);
        request.setAttribute("bankId", "MB");
        request.setAttribute("bankName", "Ngân hàng TMCP Quân Đội (MB Bank)");
        request.setAttribute("accountNo", "0912345678");
        request.setAttribute("accountName", "CONG TY CP LUXE DRIVE VIET NAM");

        request.getRequestDispatcher("payment.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        String idRaw = request.getParameter("bookingId");
        int bookingId = 0;
        try {
            if (idRaw != null) {
                bookingId = Integer.parseInt(idRaw.trim());
            }
        } catch (NumberFormatException ignored) {
        }

        BookingDAO bookingDAO = new BookingDAO();
        Booking booking = bookingDAO.getBookingById(bookingId);

        if (booking == null) {
            response.sendRedirect(request.getContextPath() + "/profile?error=BookingNotFound");
            return;
        }

        if (booking.getAccountId() != account.getId() && account.getRole() != 1 && account.getRole() != 2) {
            response.sendRedirect(request.getContextPath() + "/profile?error=AccessDenied");
            return;
        }

        // Loại thanh toán: DEPOSIT (Đặt cọc 30%) hoặc FULL (Thanh toán 100%)
        String paymentOption = request.getParameter("paymentOption");
        String paymentChannel = request.getParameter("paymentChannel"); // VIETQR hoặc SANDBOX_CARD

        String paymentStatus = "FULL".equalsIgnoreCase(paymentOption) ? "PAID" : "DEPOSIT_PAID";
        String channelPrefix = "SANDBOX_CARD".equalsIgnoreCase(paymentChannel) ? "VNPAY" : "VIETQR";
        long suffix = System.currentTimeMillis() % 1000000L;
        String transactionCode = String.format("LD-%s-BK%d-%06d", channelPrefix, bookingId, suffix);

        bookingDAO.confirmOnlinePayment(bookingId, paymentStatus, transactionCode);

        response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + bookingId + "&msg=PaymentSuccess");
    }

    @Override
    public String getServletInfo() {
        return "PaymentServlet - Xu ly thanh toan Online QR va Sandbox";
    }
}
