package controller.admin;

import dal.BookingDAO;
import dal.CarDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Booking;
import model.Car;

public class AdminDashboardServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Kiểm tra quyền Admin
        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null || account.getRole() != 1) {
            response.sendRedirect("login");
            return;
        }
        
        BookingDAO bookingDAO = new BookingDAO();
        CarDAO carDAO = new CarDAO();

        // Bộ lọc doanh thu theo ngày / tháng / năm (Chức năng Admin #11)
        String filterDate = request.getParameter("filterDate");
        String filterMonth = request.getParameter("filterMonth");
        String filterYearRaw = request.getParameter("filterYear");
        Integer filterYear = null;
        try {
            if (filterYearRaw != null && !filterYearRaw.trim().isEmpty()) {
                filterYear = Integer.parseInt(filterYearRaw.trim());
            }
        } catch (Exception ignored) {}

        // Thống kê số liệu thực tế từ CSDL
        List<Booking> listBookings = bookingDAO.getAllBookings();
        double totalRevenue = bookingDAO.getTotalRevenue();
        double revenueToday = bookingDAO.getRevenueToday();
        double revenueThisMonth = bookingDAO.getRevenueThisMonth();
        double revenueThisYear = bookingDAO.getRevenueThisYear();
        double filteredRevenue = bookingDAO.getFilteredRevenue(filterDate, filterMonth, filterYear);

        int totalBookings = bookingDAO.countTotalBookings();
        int pendingBookings = bookingDAO.countBookingsByStatus(1);

        int totalCars = carDAO.countTotalCars();
        int availableCars = carDAO.countCarsByStatus(1);
        int rentingCars = carDAO.countCarsByStatus(2);
        int maintenanceCars = carDAO.countCarsByStatus(3);

        // Thống kê hiệu suất cho thuê từng dòng xe (Chức năng Admin #10)
        List<Car> carPerformanceList = carDAO.getCarPerformanceStats();

        request.setAttribute("listBookings", listBookings);
        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("revenueToday", revenueToday);
        request.setAttribute("revenueThisMonth", revenueThisMonth);
        request.setAttribute("revenueThisYear", revenueThisYear);
        request.setAttribute("filteredRevenue", filteredRevenue);
        request.setAttribute("filterDate", filterDate != null ? filterDate : "");
        request.setAttribute("filterMonth", filterMonth != null ? filterMonth : "2026-10");
        request.setAttribute("filterYear", filterYear != null ? filterYear : 2026);

        request.setAttribute("totalBookings", totalBookings);
        request.setAttribute("pendingBookings", pendingBookings);
        request.setAttribute("totalCars", totalCars);
        request.setAttribute("availableCars", availableCars);
        request.setAttribute("rentingCars", rentingCars);
        request.setAttribute("maintenanceCars", maintenanceCars);
        request.setAttribute("carPerformanceList", carPerformanceList);

        request.getRequestDispatcher("admin-dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null || account.getRole() != 1) {
            response.sendRedirect("login");
            return;
        }

        // Xác nhận và xử lý đơn đặt xe & Cập nhật trạng thái đơn thuê (Chức năng Admin #8 & #9)
        String action = request.getParameter("action");
        String bookingIdRaw = request.getParameter("bookingId");
        String statusRaw = request.getParameter("status");
        try {
            int bookingId = Integer.parseInt(bookingIdRaw);
            BookingDAO bookingDAO = new BookingDAO();
            CarDAO carDAO = new CarDAO();
            Booking bk = bookingDAO.getBookingById(bookingId);

            if (bk != null && "verifyContract".equalsIgnoreCase(action)) {
                String contractCode = String.format("HD-LUXE-2026-%04d", bookingId);
                String signer = (bk.getContractSignedBy() != null && !bk.getContractSignedBy().isEmpty())
                        ? bk.getContractSignedBy()
                        : bk.getCustomerName() + " (HĐ Giấy tại Showroom)";
                bookingDAO.updateContractInfo(bookingId, "VERIFIED", contractCode, signer + " | Duyệt bởi Admin: " + account.getFullname(), bk.getIdCard());
                response.sendRedirect("admin-dashboard?msg=ContractVerified&id=" + bookingId + "#bookingManageSection");
                return;
            }

            int newStatus = Integer.parseInt(statusRaw);
            if (bk != null) {
                // CHỐT CHẶN AN TOÀN PHÁP LÝ: Không cho bàn giao xe (newStatus == 3) nếu chưa ký/duyệt Hợp đồng
                if (newStatus == 3 && "UNSIGNED".equalsIgnoreCase(bk.getContractStatus())) {
                    response.sendRedirect("admin-dashboard?msg=RequireContract&id=" + bookingId + "#bookingManageSection");
                    return;
                }
                bookingDAO.updateBookingStatus(bookingId, newStatus);
                if (newStatus == 3) {
                    carDAO.updateCarStatus(bk.getCarId(), 2); // Đang thuê
                } else if (newStatus == 4 || newStatus == 5) {
                    carDAO.updateCarStatus(bk.getCarId(), 1); // Sẵn sàng lại
                }
            }
        } catch (Exception ignored) {
        }
        response.sendRedirect("admin-dashboard?msg=StatusUpdated#bookingManageSection");
    }

    @Override
    public String getServletInfo() {
        return "AdminDashboardServlet - Bang dieu khien quan tri va thong ke doanh thu LuxeDrive";
    }
}
