package controller.admin;

import dal.BookingDAO;
import dal.CarDAO;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Booking;

public class StaffDashboardServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null || (account.getRole() != 1 && account.getRole() != 2)) {
            response.sendRedirect("login");
            return;
        }

        BookingDAO bookingDAO = new BookingDAO();
        List<Booking> allBookings = bookingDAO.getAllBookings();

        String statusFilter = request.getParameter("status");
        List<Booking> filteredBookings = new ArrayList<>();
        if (statusFilter != null && !statusFilter.isEmpty() && !"all".equals(statusFilter)) {
            try {
                int st = Integer.parseInt(statusFilter);
                for (Booking b : allBookings) {
                    if (b.getStatus() == st) {
                        filteredBookings.add(b);
                    }
                }
            } catch (Exception e) {
                filteredBookings = allBookings;
            }
        } else {
            filteredBookings = allBookings;
        }

        int pendingCount = bookingDAO.countBookingsByStatus(1);

        request.setAttribute("listBookings", filteredBookings);
        request.setAttribute("pendingCount", pendingCount);
        request.setAttribute("selectedStatus", statusFilter != null ? statusFilter : "all");
        request.getRequestDispatcher("staff-dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null || (account.getRole() != 1 && account.getRole() != 2)) {
            response.sendRedirect("login");
            return;
        }

        String action = request.getParameter("action");
        String bookingIdRaw = request.getParameter("bookingId");
        String statusRaw = request.getParameter("newStatus");
        try {
            int bookingId = Integer.parseInt(bookingIdRaw);
            BookingDAO bookingDAO = new BookingDAO();
            CarDAO carDAO = new CarDAO();
            Booking bk = bookingDAO.getBookingById(bookingId);

            // Duyệt / Xác nhận Hợp đồng (Điện tử hoặc Bản giấy)
            if (bk != null && "verifyContract".equalsIgnoreCase(action)) {
                String contractCode = String.format("HD-LUXE-2026-%04d", bookingId);
                String signer = (bk.getContractSignedBy() != null && !bk.getContractSignedBy().isEmpty())
                        ? bk.getContractSignedBy()
                        : bk.getCustomerName() + " (HĐ Giấy tại Showroom)";
                bookingDAO.updateContractInfo(bookingId, "VERIFIED", contractCode, signer + " | Xác nhận: " + account.getFullname(), bk.getIdCard());
                response.sendRedirect("staff-dashboard?msg=ContractVerified&id=" + bookingId);
                return;
            }

            int newStatus = Integer.parseInt(statusRaw);
            if (bk != null) {
                // CHỐT CHẶN AN TOÀN PHÁP LÝ: Không cho bàn giao xe (newStatus == 3) nếu chưa ký/duyệt Hợp đồng
                if (newStatus == 3 && "UNSIGNED".equalsIgnoreCase(bk.getContractStatus())) {
                    response.sendRedirect("staff-dashboard?msg=RequireContract&id=" + bookingId);
                    return;
                }
                bookingDAO.updateBookingStatus(bookingId, newStatus);
                if (newStatus == 3) {
                    carDAO.updateCarStatus(bk.getCarId(), 2); // Chuyển xe sang Đang thuê
                } else if (newStatus == 4 || newStatus == 5) {
                    carDAO.updateCarStatus(bk.getCarId(), 1); // Trả xe về Sẵn sàng
                }
            }
        } catch (Exception ignored) {
        }
        response.sendRedirect("staff-dashboard");
    }

    @Override
    public String getServletInfo() {
        return "StaffDashboardServlet - Quan ly va dieu phoi don dat xe cho Staff";
    }
}
