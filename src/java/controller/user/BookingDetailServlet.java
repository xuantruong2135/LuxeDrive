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

public class BookingDetailServlet extends HttpServlet {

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

        String idRaw = request.getParameter("id");
        if (idRaw == null || idRaw.trim().isEmpty()) {
            idRaw = request.getParameter("bookingId");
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

        // Kiểm tra quyền xem đơn: chủ đơn hoặc Admin (role=1) hoặc Staff (role=2)
        if (booking.getAccountId() != account.getId() && account.getRole() != 1 && account.getRole() != 2) {
            response.sendRedirect(request.getContextPath() + "/profile?error=AccessDenied");
            return;
        }

        long rentalDays = booking.getRentalDays();
        double baseRent = rentalDays * booking.getCarPricePerDay();
        double extraFee = Math.max(0, booking.getTotalPrice() - baseRent);

        request.setAttribute("booking", booking);
        request.setAttribute("rentalDays", rentalDays);
        request.setAttribute("baseRent", baseRent);
        request.setAttribute("extraFee", extraFee);

        request.getRequestDispatcher("booking-detail.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        Account account = (session != null) ? (Account) session.getAttribute("account") : null;
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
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

        if (booking != null && "cancel".equalsIgnoreCase(action)) {
            if ((booking.getAccountId() == account.getId() && booking.getStatus() == 1)
                    || account.getRole() == 1 || account.getRole() == 2) {
                bookingDAO.updateBookingStatus(bookingId, 5);
                response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + bookingId + "&msg=Cancelled");
                return;
            }
        }

        // Khách hàng ký Hợp đồng Điện tử (E-Contract) hoặc khai báo đã ký Hợp đồng giấy
        if (booking != null && "signContract".equalsIgnoreCase(action)) {
            if (booking.getAccountId() == account.getId() || account.getRole() == 1 || account.getRole() == 2) {
                String contractType = request.getParameter("contractType"); // E_SIGNED hoặc PAPER_SIGNED
                String signatureName = request.getParameter("signatureName");
                String idCard = request.getParameter("idCard");
                String agreeContract = request.getParameter("agreeContract");

                signatureName = (signatureName != null) ? signatureName.trim() : "";
                idCard = (idCard != null) ? idCard.trim() : "";

                if (signatureName.length() < 2 || idCard.length() < 9 || agreeContract == null) {
                    response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + bookingId + "&msg=ContractInvalid#contractSection");
                    return;
                }

                String statusToSave = "PAPER_SIGNED".equalsIgnoreCase(contractType) ? "PAPER_SIGNED" : "E_SIGNED";
                String contractCode = String.format("HD-LUXE-2026-%04d", bookingId);
                String signedLabel = signatureName + ("PAPER_SIGNED".equals(statusToSave) ? " (Bản giấy trực tiếp)" : " (Chữ ký số E-Contract)");

                bookingDAO.updateContractInfo(bookingId, statusToSave, contractCode, signedLabel, idCard);
                response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + bookingId + "&msg=ContractSigned#contractSection");
                return;
            }
        }

        // Admin hoặc Staff xác thực Hợp đồng gốc (Điện tử / Bản giấy có chữ ký tươi + CCCD/GPLX gốc)
        if (booking != null && "verifyContract".equalsIgnoreCase(action)) {
            if (account.getRole() == 1 || account.getRole() == 2) {
                String contractNote = request.getParameter("contractNote");
                String contractCode = String.format("HD-LUXE-2026-%04d", bookingId);
                String prevSigner = (booking.getContractSignedBy() != null && !booking.getContractSignedBy().isEmpty())
                        ? booking.getContractSignedBy()
                        : booking.getCustomerName();
                String verifiedBy = prevSigner + " | Duyệt bởi: " + account.getFullname()
                        + (contractNote != null && !contractNote.trim().isEmpty() ? " (" + contractNote.trim() + ")" : "");
                bookingDAO.updateContractInfo(bookingId, "VERIFIED", contractCode, verifiedBy, booking.getIdCard());
                response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + bookingId + "&msg=ContractVerified#contractSection");
                return;
            }
        }

        response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + bookingId);
    }

    @Override
    public String getServletInfo() {
        return "BookingDetailServlet - Xem chi tiet don dat xe";
    }
}
