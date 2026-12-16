package controller.user;

import dal.BookingDAO;
import dal.CarDAO;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Booking;
import model.Car;

public class BookingServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ========== PHÂN QUYỀN: Phải đăng nhập mới được xem trang đặt xe ==========
        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");

        String carIdRaw = request.getParameter("id");
        if (carIdRaw == null || carIdRaw.trim().isEmpty()) {
            carIdRaw = request.getParameter("carId");
        }

        if (account == null) {
            // Lưu URL muốn đến để redirect sau khi login
            String queryStr = request.getQueryString();
            String redirectUrl = "booking" + (queryStr != null && !queryStr.trim().isEmpty() ? "?" + queryStr : "");
            session.setAttribute("redirectAfterLogin", redirectUrl);
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        // Lấy ID xe cần đặt (mặc định 1 nếu không truyền)
        int carId = 1;
        try {
            if (carIdRaw != null && !carIdRaw.trim().isEmpty()) {
                carId = Integer.parseInt(carIdRaw.trim());
            }
        } catch (Exception ignored) {
        }

        CarDAO carDAO = new CarDAO();
        Car car = carDAO.getCarById(carId);

        if (car == null) {
            List<Car> list = carDAO.getAllCars();
            if (list != null && !list.isEmpty()) {
                car = list.get(0);
            }
        }

        // Nhận các tham số truyền từ trang chi tiết xe (nếu có)
        request.setAttribute("prefillStartDate", request.getParameter("startDate"));
        request.setAttribute("prefillEndDate", request.getParameter("endDate"));
        request.setAttribute("prefillBranchId", request.getParameter("branchId"));
        request.setAttribute("prefillDriver", request.getParameter("driver"));
        request.setAttribute("prefillChauffeurId", request.getParameter("chauffeurId"));
        request.setAttribute("prefillCarColor", request.getParameter("carColor"));

        request.setAttribute("car", car);
        request.setAttribute("account", account);
        request.getRequestDispatcher("booking.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        // Kiểm tra đăng nhập
        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null) {
            response.sendRedirect(request.getContextPath() + "/login?error=RequireLogin");
            return;
        }

        try {
            String carIdRaw = request.getParameter("carId");
            if (carIdRaw == null || carIdRaw.trim().isEmpty()) {
                carIdRaw = request.getParameter("id");
            }
            int carId = 1;
            try {
                if (carIdRaw != null && !carIdRaw.trim().isEmpty()) {
                    carId = Integer.parseInt(carIdRaw.trim());
                }
            } catch (Exception ignored) {
            }

            String startStr = request.getParameter("startDate");
            String endStr = request.getParameter("endDate");
            String pickupLocation = request.getParameter("pickupLocation");
            String returnLocation = request.getParameter("returnLocation");
            String customAddress = request.getParameter("customAddress");
            String paymentMethod = request.getParameter("paymentMethod");
            String idCard = request.getParameter("idCard");
            String note = request.getParameter("note");

            request.setAttribute("prefillStartDate", startStr);
            request.setAttribute("prefillEndDate", endStr);

            CarDAO carDAO = new CarDAO();
            Car car = carDAO.getCarById(carId);
            if (car == null) {
                List<Car> list = carDAO.getAllCars();
                if (list != null && !list.isEmpty()) {
                    car = list.get(0);
                }
            }

            if (car != null && car.getStatus() != 1) {
                request.setAttribute("error", "Xe \"" + car.getName() + "\" hiện đang được thuê hoặc bảo dưỡng. Vui lòng chọn mẫu xe khác!");
                request.setAttribute("car", car);
                request.setAttribute("account", account);
                request.getRequestDispatcher("booking.jsp").forward(request, response);
                return;
            }

            if (startStr == null || endStr == null || startStr.isEmpty() || endStr.isEmpty()) {
                request.setAttribute("error", "Vui lòng chọn ngày nhận và trả xe!");
                request.setAttribute("car", car);
                request.setAttribute("account", account);
                request.getRequestDispatcher("booking.jsp").forward(request, response);
                return;
            }

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            Date startDate = sdf.parse(startStr);
            Date endDate = sdf.parse(endStr);

            if (endDate.before(startDate)) {
                request.setAttribute("error", "Ngày trả xe không được trước ngày nhận xe!");
                request.setAttribute("car", car);
                request.setAttribute("account", account);
                request.getRequestDispatcher("booking.jsp").forward(request, response);
                return;
            }

            // Tính số ngày thuê (tối thiểu 1 ngày)
            long diff = endDate.getTime() - startDate.getTime();
            long days = Math.max(1L, (long) Math.ceil((double) diff / (1000 * 60 * 60 * 24)));

            double pricePerDay = (car != null) ? car.getPricePerDay() : 25000000;
            double rentAmount = days * pricePerDay;
            double extraAmount = 0;

            // Tùy chọn Màu xe + Dịch vụ đi kèm (Chức năng #6 & #8) + Chọn Tài xế riêng
            String carColor = request.getParameter("carColor");
            String[] extras = request.getParameterValues("extras");
            String selectedChauffeur = request.getParameter("selectedChauffeur");
            List<String> extraLabels = new ArrayList<>();
            if (carColor != null && !carColor.trim().isEmpty()) {
                extraLabels.add("Màu xe: " + carColor.trim());
            } else {
                extraLabels.add("Màu xe: Màu Nguyên Bản (Tiêu chuẩn hãng)");
            }
            if (extras != null) {
                for (String extra : extras) {
                    switch (extra) {
                        case "DRIVER":
                            extraAmount += days * 2000000;
                            if (selectedChauffeur != null && !selectedChauffeur.trim().isEmpty()) {
                                extraLabels.add("Tài xế riêng (" + days + " ngày - Chauffeur: " + selectedChauffeur.trim() + ")");
                            } else {
                                extraLabels.add("Tài xế riêng (" + days + " ngày - Chauffeur: Nguyễn Minh Quân - SĐT: 0903 881 268)");
                            }
                            break;
                        case "INSURANCE":
                            extraAmount += days * 1500000;
                            extraLabels.add("Bảo hiểm thân vỏ VIP (" + days + " ngày)");
                            break;
                        case "DELIVERY":
                            extraAmount += 1000000;
                            extraLabels.add("Giao xe tận nơi");
                            break;
                        case "WEDDING":
                            extraAmount += 3000000;
                            extraLabels.add("Trang trí xe cưới / Sự kiện");
                            break;
                    }
                }
            }

            // Công thức chuẩn: Tổng tiền = Số ngày × Giá/ngày + Phụ phí dịch vụ
            double totalAmount = rentAmount + extraAmount;

            // Chuẩn hóa địa điểm nhận và trả xe (Chức năng #10)
            if (pickupLocation == null || pickupLocation.trim().isEmpty()) {
                pickupLocation = "Showroom LuxeDrive Hà Nội (88 Lý Thường Kiệt)";
            } else if (pickupLocation.contains("Giao tận nơi") && customAddress != null && !customAddress.trim().isEmpty()) {
                pickupLocation = "Giao tận nơi: " + customAddress.trim();
            }

            if (returnLocation == null || returnLocation.trim().isEmpty() || "SAME".equalsIgnoreCase(returnLocation)) {
                returnLocation = pickupLocation;
            }

            String extrasSummary = extraLabels.isEmpty() ? "Không có phụ phí dịch vụ" : String.join(", ", extraLabels);

            // Phương thức thanh toán: CASH (Tiền mặt) hoặc ONLINE (Chuyển khoản QR / Online)
            String normalizedPaymentMethod = "ONLINE".equalsIgnoreCase(paymentMethod) ? "ONLINE" : "CASH";

            Booking booking = new Booking(0, account.getId(), (car != null ? car.getId() : 1), startDate, endDate, totalAmount, 1, new Date());
            booking.setPickupLocation(pickupLocation);
            booking.setReturnLocation(returnLocation);
            booking.setExtras(extrasSummary);
            booking.setPaymentMethod(normalizedPaymentMethod);
            booking.setPaymentStatus("UNPAID");
            booking.setIdCard(idCard != null ? idCard.trim() : "");
            booking.setNote(note != null ? note.trim() : "");

            BookingDAO bookingDAO = new BookingDAO();
            int newBookingId = bookingDAO.createBookingAndReturnId(booking);

            if (newBookingId <= 0) {
                request.setAttribute("error", "Không thể khởi tạo đơn đặt xe. Vui lòng thử lại!");
                request.setAttribute("car", car);
                request.setAttribute("account", account);
                request.getRequestDispatcher("booking.jsp").forward(request, response);
                return;
            }

            // Điều hướng theo phương thức thanh toán đã chọn (Chức năng #11)
            if ("ONLINE".equalsIgnoreCase(normalizedPaymentMethod)) {
                response.sendRedirect(request.getContextPath() + "/payment?bookingId=" + newBookingId);
            } else {
                response.sendRedirect(request.getContextPath() + "/booking-detail?id=" + newBookingId + "&msg=BookingCashSuccess");
            }

        } catch (Exception e) {
            System.out.println("Booking error: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/booking");
        }
    }

    @Override
    public String getServletInfo() {
        return "BookingServlet - Dat thue xe hang sang";
    }
}
