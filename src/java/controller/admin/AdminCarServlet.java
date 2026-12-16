package controller.admin;

import dal.BrandDAO;
import dal.CarDAO;
import java.io.IOException;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Account;
import model.Brand;
import model.Car;

public class AdminCarServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        doGet(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Kiểm tra xác thực và phân quyền (Chỉ Admin role = 1 mới được truy cập)
        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null || account.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        CarDAO carDAO = new CarDAO();
        BrandDAO brandDAO = new BrandDAO();

        String action = request.getParameter("action");
        if (action == null) action = "list";

        // Xử lý Xóa xe qua GET (khi người dùng xác nhận xóa)
        if ("delete".equals(action)) {
            String idRaw = request.getParameter("id");
            try {
                int carId = Integer.parseInt(idRaw);
                if (carDAO.isCarInBooking(carId)) {
                    response.sendRedirect("admin-cars?error=CarInBooking");
                    return;
                }
                boolean deleted = carDAO.deleteCar(carId);
                if (deleted) {
                    response.sendRedirect("admin-cars?msg=DeleteSuccess");
                } else {
                    response.sendRedirect("admin-cars?error=DeleteFailed");
                }
                return;
            } catch (Exception e) {
                response.sendRedirect("admin-cars?error=InvalidId");
                return;
            }
        }

        // Lấy bộ lọc tìm kiếm
        String keyword = request.getParameter("keyword");
        String brandIdRaw = request.getParameter("brandId");
        String statusRaw = request.getParameter("status");

        Integer brandId = null;
        Integer status = null;

        try {
            if (brandIdRaw != null && !brandIdRaw.trim().isEmpty()) {
                brandId = Integer.parseInt(brandIdRaw);
            }
        } catch (Exception e) {}

        try {
            if (statusRaw != null && !statusRaw.trim().isEmpty()) {
                status = Integer.parseInt(statusRaw);
            }
        } catch (Exception e) {}

        // Tìm kiếm và lấy danh sách xe
        List<Car> listCars = carDAO.searchCars(keyword, brandId, status);
        List<Brand> listBrands = brandDAO.getAllBrands();

        // Thống kê nhanh đội xe
        int totalCars = carDAO.countTotalCars();
        int availableCars = carDAO.countCarsByStatus(1);
        int rentingCars = carDAO.countCarsByStatus(2);
        int maintenanceCars = carDAO.countCarsByStatus(3);

        // Thông báo phản hồi
        String msg = request.getParameter("msg");
        if ("AddSuccess".equals(msg)) {
            request.setAttribute("successMsg", "Thêm mới xe, thông số kỹ thuật và lịch bảo dưỡng thành công!");
        } else if ("UpdateSuccess".equals(msg)) {
            request.setAttribute("successMsg", "Cập nhật thông tin xe, thông số kỹ thuật và lịch bảo dưỡng thành công!");
        } else if ("DeleteSuccess".equals(msg)) {
            request.setAttribute("successMsg", "Đã xóa xe khỏi hệ thống an toàn!");
        } else if ("MaintenanceUpdated".equals(msg)) {
            request.setAttribute("successMsg", "Đã cập nhật trạng thái xe và lịch bảo dưỡng định kỳ!");
        }

        String err = request.getParameter("error");
        if ("CarInBooking".equals(err)) {
            request.setAttribute("errorMsg", "Không thể xóa xe này! Xe đang có lịch sử đặt xe (Booking). Bạn nên chuyển trạng thái sang \"Đang bảo dưỡng\" thay vì xóa.");
        } else if ("DeleteFailed".equals(err)) {
            request.setAttribute("errorMsg", "Không thể xóa xe. Vui lòng thử lại!");
        } else if ("InvalidId".equals(err)) {
            request.setAttribute("errorMsg", "Mã xe không hợp lệ!");
        }

        // Đẩy dữ liệu sang View
        request.setAttribute("listCars", listCars);
        request.setAttribute("listBrands", listBrands);
        request.setAttribute("keyword", keyword);
        request.setAttribute("selectedBrandId", brandId);
        request.setAttribute("selectedStatus", status);

        request.setAttribute("totalCars", totalCars);
        request.setAttribute("availableCars", availableCars);
        request.setAttribute("rentingCars", rentingCars);
        request.setAttribute("maintenanceCars", maintenanceCars);

        request.getRequestDispatcher("admin-cars.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        Account account = (Account) session.getAttribute("account");
        if (account == null || account.getRole() != 1) {
            response.sendRedirect("login?error=AccessDenied");
            return;
        }

        String action = request.getParameter("action");
        CarDAO carDAO = new CarDAO();

        // Cập nhật nhanh Trạng thái xe & Lịch bảo dưỡng (Chức năng Admin #7)
        if ("quickMaintenance".equals(action)) {
            try {
                int carId = Integer.parseInt(request.getParameter("carId"));
                int status = Integer.parseInt(request.getParameter("status"));
                String maintenanceSchedule = request.getParameter("maintenanceSchedule");
                carDAO.updateMaintenanceAndStatus(carId, status, maintenanceSchedule != null ? maintenanceSchedule.trim() : "");
                response.sendRedirect("admin-cars?msg=MaintenanceUpdated");
                return;
            } catch (Exception e) {
                response.sendRedirect("admin-cars");
                return;
            }
        }

        if ("add".equals(action) || "update".equals(action)) {
            String idRaw = request.getParameter("id");
            String name = request.getParameter("name");
            String brandIdRaw = request.getParameter("brandId");
            String category = request.getParameter("category");
            String priceRaw = request.getParameter("pricePerDay");
            String statusRaw = request.getParameter("status");
            String imageUrl = request.getParameter("imageUrl");
            String description = request.getParameter("description");

            // Thông số kỹ thuật & Lịch bảo dưỡng (Chức năng Admin #6 & #7)
            String seatsRaw = request.getParameter("seats");
            String transmission = request.getParameter("transmission");
            String fuelType = request.getParameter("fuelType");
            String engine = request.getParameter("engine");
            String maintenanceSchedule = request.getParameter("maintenanceSchedule");

            name = (name != null) ? name.trim() : "";
            category = (category != null) ? category.trim() : "";
            imageUrl = (imageUrl != null) ? imageUrl.trim() : "";
            description = (description != null) ? description.trim() : "";
            transmission = (transmission != null && !transmission.trim().isEmpty()) ? transmission.trim() : "Tự động 8 cấp";
            fuelType = (fuelType != null && !fuelType.trim().isEmpty()) ? fuelType.trim() : "Xăng RON 95-V";
            engine = (engine != null && !engine.trim().isEmpty()) ? engine.trim() : "V8 4.0L Twin-Turbo";
            maintenanceSchedule = (maintenanceSchedule != null && !maintenanceSchedule.trim().isEmpty()) ? maintenanceSchedule.trim() : "Bảo dưỡng định kỳ tiêu chuẩn hãng";

            int seats = 4;
            try {
                if (seatsRaw != null) seats = Integer.parseInt(seatsRaw.trim());
            } catch (Exception ignored) {}

            if (name.isEmpty() || name.length() < 3 || name.length() > 100) {
                session.setAttribute("flashError", "Tên xe không được để trống và phải từ 3 đến 100 ký tự!");
                response.sendRedirect("admin-cars");
                return;
            }

            int brandId = 0;
            try {
                brandId = Integer.parseInt(brandIdRaw);
                if (brandId <= 0) throw new Exception();
            } catch (Exception e) {
                session.setAttribute("flashError", "Vui lòng chọn Hãng xe hợp lệ!");
                response.sendRedirect("admin-cars");
                return;
            }

            if (category.isEmpty()) {
                session.setAttribute("flashError", "Vui lòng chọn Phân khúc xe (Sedan, SUV, Siêu xe,...)!");
                response.sendRedirect("admin-cars");
                return;
            }

            double pricePerDay = 0;
            try {
                String cleanPrice = (priceRaw != null) ? priceRaw.trim().replace(",", "") : "";
                pricePerDay = Double.parseDouble(cleanPrice);
                if (pricePerDay <= 0 || pricePerDay > 500000000) {
                    session.setAttribute("flashError", "Giá thuê theo ngày phải từ 500,000 đến 500,000,000 VNĐ!");
                    response.sendRedirect("admin-cars");
                    return;
                }
            } catch (Exception e) {
                session.setAttribute("flashError", "Giá thuê phải là một số hợp lệ!");
                response.sendRedirect("admin-cars");
                return;
            }

            int status = 1;
            try {
                status = Integer.parseInt(statusRaw);
                if (status < 1 || status > 3) throw new Exception();
            } catch (Exception e) {
                session.setAttribute("flashError", "Trạng thái xe không hợp lệ!");
                response.sendRedirect("admin-cars");
                return;
            }

            if (imageUrl.isEmpty()) {
                session.setAttribute("flashError", "Vui lòng cung cấp đường dẫn hình ảnh của xe!");
                response.sendRedirect("admin-cars");
                return;
            }

            if (description.isEmpty() || description.length() < 10) {
                session.setAttribute("flashError", "Mô tả của xe phải có tối thiểu 10 ký tự!");
                response.sendRedirect("admin-cars");
                return;
            }

            Car car = new Car(0, brandId, name, pricePerDay, category, status, imageUrl, description);
            car.setSeats(seats);
            car.setTransmission(transmission);
            car.setFuelType(fuelType);
            car.setEngine(engine);
            car.setMaintenanceSchedule(maintenanceSchedule);

            if ("add".equals(action)) {
                boolean success = carDAO.addCar(car);
                if (success) {
                    response.sendRedirect("admin-cars?msg=AddSuccess");
                } else {
                    session.setAttribute("flashError", "Lỗi khi thêm xe vào cơ sở dữ liệu!");
                    response.sendRedirect("admin-cars");
                }
            } else {
                try {
                    int carId = Integer.parseInt(idRaw);
                    car.setId(carId);
                    boolean success = carDAO.updateCar(car);
                    if (success) {
                        response.sendRedirect("admin-cars?msg=UpdateSuccess");
                    } else {
                        session.setAttribute("flashError", "Lỗi khi cập nhật thông tin xe!");
                        response.sendRedirect("admin-cars");
                    }
                } catch (Exception e) {
                    session.setAttribute("flashError", "Mã xe cần cập nhật không hợp lệ!");
                    response.sendRedirect("admin-cars");
                }
            }
        }
    }

    @Override
    public String getServletInfo() {
        return "AdminCarServlet - Quan ly doi xe, thong so ky thuat va lich bao duong";
    }
}
