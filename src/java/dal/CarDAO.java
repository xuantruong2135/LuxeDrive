package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.Car;

public class CarDAO extends DBContext {

    private String normalizeImageUrl(String imageUrl) {
        if (imageUrl == null || imageUrl.trim().isEmpty()) {
            return "assets/images/cars/phantom.jpg";
        }
        if ("assets/images/cars/gt3rs.jpg".equalsIgnoreCase(imageUrl.trim())) {
            return "assets/images/cars/porsche.jpg";
        }
        return imageUrl.trim();
    }

    private Car mapCar(ResultSet rs) throws Exception {
        Car c = new Car(
            rs.getInt("id"),
            rs.getInt("brandId"),
            rs.getString("name"),
            rs.getDouble("pricePerDay"),
            rs.getString("category"),
            rs.getInt("status"),
            normalizeImageUrl(rs.getString("imageUrl")),
            rs.getString("description"),
            rs.getString("brandName")
        );
        try { c.setSeats(rs.getInt("seats") > 0 ? rs.getInt("seats") : 4); } catch (Exception ignored) {}
        try {
            String tr = rs.getString("transmission");
            if (tr != null && !tr.trim().isEmpty()) c.setTransmission(tr);
        } catch (Exception ignored) {}
        try {
            String fl = rs.getString("fuelType");
            if (fl != null && !fl.trim().isEmpty()) c.setFuelType(fl);
        } catch (Exception ignored) {}
        try {
            String eg = rs.getString("engine");
            if (eg != null && !eg.trim().isEmpty()) c.setEngine(eg);
        } catch (Exception ignored) {}
        try {
            String ms = rs.getString("maintenanceSchedule");
            if (ms != null && !ms.trim().isEmpty()) c.setMaintenanceSchedule(ms);
        } catch (Exception ignored) {}
        try { c.setRentalCount(rs.getInt("rentalCount")); } catch (Exception ignored) {}
        try { c.setTotalRevenueGenerated(rs.getDouble("totalRevenueGenerated")); } catch (Exception ignored) {}
        return c;
    }

    // Lấy toàn bộ danh sách xe (kèm tên hãng & thống kê số lượt thuê)
    public List<Car> getAllCars() {
        List<Car> list = new ArrayList<>();
        String sql = "SELECT c.*, b.name AS brandName, "
                   + "(SELECT COUNT(*) FROM Booking bk WHERE bk.carId = c.id AND bk.status != 5) AS rentalCount, "
                   + "(SELECT ISNULL(SUM(bk.totalAmount), 0) FROM Booking bk WHERE bk.carId = c.id AND bk.status != 5) AS totalRevenueGenerated "
                   + "FROM Car c LEFT JOIN Brand b ON c.brandId = b.id ORDER BY c.id DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapCar(rs));
            }
        } catch (Exception e) {
            System.out.println("CarDAO getAllCars error: " + e.getMessage());
        }
        return list;
    }

    // Lấy chi tiết một xe theo ID
    public Car getCarById(int id) {
        String sql = "SELECT c.*, b.name AS brandName FROM Car c LEFT JOIN Brand b ON c.brandId = b.id WHERE c.id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return mapCar(rs);
            }
        } catch (Exception e) {
            System.out.println("CarDAO getCarById error: " + e.getMessage());
        }
        return null;
    }

    // Tìm kiếm và lọc xe cho Admin
    public List<Car> searchCars(String keyword, Integer brandId, Integer status) {
        List<Car> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT c.*, b.name AS brandName, "
            + "(SELECT COUNT(*) FROM Booking bk WHERE bk.carId = c.id AND bk.status != 5) AS rentalCount, "
            + "(SELECT ISNULL(SUM(bk.totalAmount), 0) FROM Booking bk WHERE bk.carId = c.id AND bk.status != 5) AS totalRevenueGenerated "
            + "FROM Car c LEFT JOIN Brand b ON c.brandId = b.id WHERE 1=1 "
        );

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (c.name LIKE ? OR c.description LIKE ? OR b.name LIKE ? OR c.category LIKE ? OR c.engine LIKE ?) ");
        }
        if (brandId != null && brandId > 0) {
            sql.append("AND c.brandId = ? ");
        }
        if (status != null && status > 0) {
            sql.append("AND c.status = ? ");
        }
        sql.append("ORDER BY c.id DESC");

        try {
            PreparedStatement st = connection.prepareStatement(sql.toString());
            int paramIndex = 1;

            if (keyword != null && !keyword.trim().isEmpty()) {
                String searchPattern = "%" + keyword.trim() + "%";
                st.setString(paramIndex++, searchPattern);
                st.setString(paramIndex++, searchPattern);
                st.setString(paramIndex++, searchPattern);
                st.setString(paramIndex++, searchPattern);
                st.setString(paramIndex++, searchPattern);
            }
            if (brandId != null && brandId > 0) {
                st.setInt(paramIndex++, brandId);
            }
            if (status != null && status > 0) {
                st.setInt(paramIndex++, status);
            }

            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapCar(rs));
            }
        } catch (Exception e) {
            System.out.println("CarDAO searchCars error: " + e.getMessage());
        }
        return list;
    }

    // Thống kê xe & hiệu suất cho thuê của từng dòng xe (Chức năng Admin #10)
    public List<Car> getCarPerformanceStats() {
        List<Car> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT c.*, b.name AS brandName, "
                   + "(SELECT COUNT(*) FROM Booking bk WHERE bk.carId = c.id AND bk.status != 5) AS rentalCount, "
                   + "(SELECT ISNULL(SUM(bk.totalAmount), 0) FROM Booking bk WHERE bk.carId = c.id AND bk.status != 5) AS totalRevenueGenerated "
                   + "FROM Car c LEFT JOIN Brand b ON c.brandId = b.id "
                   + "ORDER BY totalRevenueGenerated DESC, rentalCount DESC, c.id ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapCar(rs));
            }
        } catch (Exception e) {
            System.out.println("CarDAO getCarPerformanceStats error: " + e.getMessage());
        }
        return list;
    }

    // Bộ lọc nâng cao dành cho trang khách hàng (/cars)
    public List<Car> filterCarsForCustomer(String keyword, List<Integer> brandIds, String category, Double maxPrice, boolean onlyAvailable, String sort) {
        List<Car> list = new ArrayList<>();
        if (connection == null) return list;

        StringBuilder sql = new StringBuilder("SELECT c.*, b.name AS brandName FROM Car c LEFT JOIN Brand b ON c.brandId = b.id WHERE 1=1 ");

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (c.name LIKE ? OR c.description LIKE ? OR b.name LIKE ? OR c.category LIKE ?) ");
        }
        if (brandIds != null && !brandIds.isEmpty()) {
            sql.append("AND c.brandId IN (");
            for (int i = 0; i < brandIds.size(); i++) {
                sql.append(i == 0 ? "?" : ", ?");
            }
            sql.append(") ");
        }
        if (category != null && !category.trim().isEmpty()) {
            sql.append("AND c.category LIKE ? ");
        }
        if (maxPrice != null && maxPrice > 0) {
            sql.append("AND c.pricePerDay <= ? ");
        }
        if (onlyAvailable) {
            sql.append("AND c.status = 1 ");
        }

        if ("price_asc".equals(sort)) {
            sql.append("ORDER BY c.pricePerDay ASC");
        } else if ("price_desc".equals(sort)) {
            sql.append("ORDER BY c.pricePerDay DESC");
        } else if ("newest".equals(sort)) {
            sql.append("ORDER BY c.id DESC");
        } else {
            sql.append("ORDER BY c.status ASC, c.id DESC");
        }

        try {
            PreparedStatement st = connection.prepareStatement(sql.toString());
            int idx = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String pattern = "%" + keyword.trim() + "%";
                st.setString(idx++, pattern);
                st.setString(idx++, pattern);
                st.setString(idx++, pattern);
                st.setString(idx++, pattern);
            }
            if (brandIds != null && !brandIds.isEmpty()) {
                for (Integer bId : brandIds) {
                    st.setInt(idx++, bId);
                }
            }
            if (category != null && !category.trim().isEmpty()) {
                st.setString(idx++, "%" + category.trim() + "%");
            }
            if (maxPrice != null && maxPrice > 0) {
                st.setDouble(idx++, maxPrice);
            }

            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapCar(rs));
            }
        } catch (Exception e) {
            System.out.println("CarDAO filterCarsForCustomer error: " + e.getMessage());
        }
        return list;
    }

    // Lấy danh sách xe tương tự (khác ID hiện tại)
    public List<Car> getRelatedCars(int excludeCarId, int limit) {
        List<Car> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT TOP (?) c.*, b.name AS brandName FROM Car c LEFT JOIN Brand b ON c.brandId = b.id WHERE c.id != ? ORDER BY c.status ASC, c.id DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, limit);
            st.setInt(2, excludeCarId);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapCar(rs));
            }
        } catch (Exception e) {
            System.out.println("CarDAO getRelatedCars error: " + e.getMessage());
        }
        return list;
    }

    // Cập nhật nhanh trạng thái xe
    public boolean updateCarStatus(int carId, int status) {
        if (connection == null) return false;
        String sql = "UPDATE Car SET status = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, status);
            st.setInt(2, carId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("CarDAO updateCarStatus error: " + e.getMessage());
        }
        return false;
    }

    // Cập nhật trạng thái xe & lịch bảo dưỡng (Chức năng Admin #7)
    public boolean updateMaintenanceAndStatus(int carId, int status, String maintenanceSchedule) {
        if (connection == null) return false;
        String sql = "UPDATE Car SET status = ?, maintenanceSchedule = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, status);
            st.setString(2, maintenanceSchedule);
            st.setInt(3, carId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("CarDAO updateMaintenanceAndStatus error: " + e.getMessage());
        }
        return false;
    }

    // Thêm mới xe (Kèm thông số kỹ thuật & lịch bảo dưỡng - Chức năng Admin #4, #6, #7)
    public boolean addCar(Car car) {
        String sql = "INSERT INTO Car (brandId, name, pricePerDay, category, status, imageUrl, description, seats, transmission, fuelType, engine, maintenanceSchedule) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, car.getBrandId());
            st.setString(2, car.getName());
            st.setDouble(3, car.getPricePerDay());
            st.setString(4, car.getCategory());
            st.setInt(5, car.getStatus());
            st.setString(6, car.getImageUrl());
            st.setString(7, car.getDescription());
            st.setInt(8, car.getSeats() > 0 ? car.getSeats() : 4);
            st.setString(9, car.getTransmission() != null ? car.getTransmission() : "Tự động 8 cấp");
            st.setString(10, car.getFuelType() != null ? car.getFuelType() : "Xăng RON 95-V");
            st.setString(11, car.getEngine() != null ? car.getEngine() : "V8 4.0L Twin-Turbo");
            st.setString(12, car.getMaintenanceSchedule() != null ? car.getMaintenanceSchedule() : "Bảo dưỡng định kỳ tiêu chuẩn hãng");
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("CarDAO addCar error: " + e.getMessage());
        }
        return false;
    }

    // Cập nhật thông tin xe, thông số kỹ thuật & lịch bảo dưỡng
    public boolean updateCar(Car car) {
        String sql = "UPDATE Car SET brandId = ?, name = ?, pricePerDay = ?, category = ?, status = ?, imageUrl = ?, description = ?, "
                   + "seats = ?, transmission = ?, fuelType = ?, engine = ?, maintenanceSchedule = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, car.getBrandId());
            st.setString(2, car.getName());
            st.setDouble(3, car.getPricePerDay());
            st.setString(4, car.getCategory());
            st.setInt(5, car.getStatus());
            st.setString(6, car.getImageUrl());
            st.setString(7, car.getDescription());
            st.setInt(8, car.getSeats() > 0 ? car.getSeats() : 4);
            st.setString(9, car.getTransmission() != null ? car.getTransmission() : "Tự động 8 cấp");
            st.setString(10, car.getFuelType() != null ? car.getFuelType() : "Xăng RON 95-V");
            st.setString(11, car.getEngine() != null ? car.getEngine() : "V8 4.0L Twin-Turbo");
            st.setString(12, car.getMaintenanceSchedule() != null ? car.getMaintenanceSchedule() : "Bảo dưỡng định kỳ tiêu chuẩn hãng");
            st.setInt(13, car.getId());
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("CarDAO updateCar error: " + e.getMessage());
        }
        return false;
    }

    // Xóa xe theo ID
    public boolean deleteCar(int id) {
        String sql = "DELETE FROM Car WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("CarDAO deleteCar error: " + e.getMessage());
        }
        return false;
    }

    // Kiểm tra xe có đang nằm trong đơn đặt xe (Booking) hay không
    public boolean isCarInBooking(int carId) {
        String sql = "SELECT COUNT(*) FROM Booking WHERE carId = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, carId);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            System.out.println("CarDAO isCarInBooking error: " + e.getMessage());
        }
        return false;
    }

    // Đếm tổng số xe
    public int countTotalCars() {
        String sql = "SELECT COUNT(*) FROM Car";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
        }
        return 0;
    }

    // Đếm số lượng xe theo trạng thái (1: Available, 2: Renting, 3: Maintenance)
    public int countCarsByStatus(int status) {
        String sql = "SELECT COUNT(*) FROM Car WHERE status = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, status);
            ResultSet rs = st.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
        }
        return 0;
    }
}
