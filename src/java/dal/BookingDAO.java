package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Booking;

public class BookingDAO extends DBContext {

    private static volatile boolean contractColsChecked = false;

    public BookingDAO() {
        super();
        ensureContractColumns();
    }

    private void ensureContractColumns() {
        if (contractColsChecked || connection == null) return;
        synchronized (BookingDAO.class) {
            if (contractColsChecked) return;
            try (Statement st = connection.createStatement()) {
                st.execute("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractStatus') "
                         + "ALTER TABLE Booking ADD contractStatus VARCHAR(30) NULL DEFAULT 'UNSIGNED'");
                st.execute("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractCode') "
                         + "ALTER TABLE Booking ADD contractCode VARCHAR(60) NULL");
                st.execute("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractSignedBy') "
                         + "ALTER TABLE Booking ADD contractSignedBy NVARCHAR(150) NULL");
                st.execute("IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Booking') AND name = 'contractSignedAt') "
                         + "ALTER TABLE Booking ADD contractSignedAt DATETIME NULL");
                contractColsChecked = true;
            } catch (Exception ignored) {
            }
        }
    }

    private Booking mapBooking(ResultSet rs) throws Exception {
        Booking bk = new Booking(
            rs.getInt("id"),
            rs.getInt("accountId"),
            rs.getInt("carId"),
            rs.getDate("startDate"),
            rs.getDate("endDate"),
            rs.getDouble("totalAmount"),
            rs.getInt("status"),
            rs.getTimestamp("createdAt") != null ? new java.util.Date(rs.getTimestamp("createdAt").getTime()) : rs.getDate("createdAt")
        );
        bk.setCustomerName(rs.getString("customerName"));
        bk.setCustomerPhone(rs.getString("customerPhone"));
        try { bk.setCustomerEmail(rs.getString("customerEmail")); } catch (Exception ignored) {}
        bk.setCarName(rs.getString("carName"));
        try {
            String img = rs.getString("carImageUrl");
            if ("assets/images/cars/gt3rs.jpg".equalsIgnoreCase(img)) img = "assets/images/cars/porsche.jpg";
            bk.setCarImageUrl(img);
        } catch (Exception ignored) {}
        try { bk.setCarPricePerDay(rs.getDouble("carPricePerDay")); } catch (Exception ignored) {}
        try { bk.setCarCategory(rs.getString("carCategory")); } catch (Exception ignored) {}
        try { bk.setCarBrandName(rs.getString("carBrandName")); } catch (Exception ignored) {}

        try { bk.setPickupLocation(rs.getString("pickupLocation")); } catch (Exception ignored) {}
        try { bk.setReturnLocation(rs.getString("returnLocation")); } catch (Exception ignored) {}
        try { bk.setExtras(rs.getString("extras")); } catch (Exception ignored) {}
        try { bk.setPaymentMethod(rs.getString("paymentMethod")); } catch (Exception ignored) {}
        try { bk.setPaymentStatus(rs.getString("paymentStatus")); } catch (Exception ignored) {}
        try { bk.setTransactionCode(rs.getString("transactionCode")); } catch (Exception ignored) {}
        try { bk.setIdCard(rs.getString("idCard")); } catch (Exception ignored) {}
        try { bk.setNote(rs.getString("note")); } catch (Exception ignored) {}
        try { bk.setContractStatus(rs.getString("contractStatus")); } catch (Exception ignored) {}
        try { bk.setContractCode(rs.getString("contractCode")); } catch (Exception ignored) {}
        try { bk.setContractSignedBy(rs.getString("contractSignedBy")); } catch (Exception ignored) {}
        try {
            if (rs.getTimestamp("contractSignedAt") != null) {
                bk.setContractSignedAt(new java.util.Date(rs.getTimestamp("contractSignedAt").getTime()));
            }
        } catch (Exception ignored) {}
        return bk;
    }

    // Tạo đơn đặt xe mới và trả về ID của đơn vừa tạo
    public int createBookingAndReturnId(Booking b) {
        if (connection == null) return -1;
        String sql = "INSERT INTO Booking (accountId, carId, startDate, endDate, totalAmount, status, createdAt, "
                   + "pickupLocation, returnLocation, extras, paymentMethod, paymentStatus, transactionCode, idCard, note) "
                   + "VALUES (?, ?, ?, ?, ?, ?, GETDATE(), ?, ?, ?, ?, ?, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            st.setInt(1, b.getAccountId());
            st.setInt(2, b.getCarId());
            st.setDate(3, new java.sql.Date(b.getStartDate().getTime()));
            st.setDate(4, new java.sql.Date(b.getEndDate().getTime()));
            st.setDouble(5, b.getTotalAmount());
            st.setInt(6, b.getStatus() > 0 ? b.getStatus() : 1);
            st.setString(7, b.getPickupLocation());
            st.setString(8, b.getReturnLocation());
            st.setString(9, b.getExtras());
            st.setString(10, b.getPaymentMethod() != null ? b.getPaymentMethod() : "CASH");
            st.setString(11, b.getPaymentStatus() != null ? b.getPaymentStatus() : "UNPAID");
            st.setString(12, b.getTransactionCode());
            st.setString(13, b.getIdCard());
            st.setString(14, b.getNote());
            int affected = st.executeUpdate();
            if (affected > 0) {
                ResultSet keys = st.getGeneratedKeys();
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        } catch (Exception e) {
            System.out.println("Error createBookingAndReturnId: " + e.getMessage());
        }
        return -1;
    }

    // Giữ lại hàm createBooking tương thích ngược
    public void createBooking(Booking b) {
        createBookingAndReturnId(b);
    }

    // Lấy danh sách đơn hàng cho Admin/Staff
    public List<Booking> getAllBookings() {
        List<Booking> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT b.*, a.fullname as customerName, a.phone as customerPhone, a.email as customerEmail, "
                   + "c.name as carName, c.imageUrl as carImageUrl, c.pricePerDay as carPricePerDay, c.category as carCategory, "
                   + "br.name as carBrandName "
                   + "FROM Booking b "
                   + "JOIN Account a ON b.accountId = a.id "
                   + "JOIN Car c ON b.carId = c.id "
                   + "LEFT JOIN Brand br ON c.brandId = br.id "
                   + "ORDER BY b.createdAt DESC, b.id DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapBooking(rs));
            }
        } catch (Exception e) {
            System.out.println("Error getAllBookings: " + e.getMessage());
        }
        return list;
    }

    // Lấy danh sách đơn đặt xe của riêng một khách hàng
    public List<Booking> getBookingsByAccountId(int accountId) {
        List<Booking> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT b.*, a.fullname as customerName, a.phone as customerPhone, a.email as customerEmail, "
                   + "c.name as carName, c.imageUrl as carImageUrl, c.pricePerDay as carPricePerDay, c.category as carCategory, "
                   + "br.name as carBrandName "
                   + "FROM Booking b "
                   + "JOIN Account a ON b.accountId = a.id "
                   + "JOIN Car c ON b.carId = c.id "
                   + "LEFT JOIN Brand br ON c.brandId = br.id "
                   + "WHERE b.accountId = ? "
                   + "ORDER BY b.createdAt DESC, b.id DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, accountId);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapBooking(rs));
            }
        } catch (Exception e) {
            System.out.println("Error getBookingsByAccountId: " + e.getMessage());
        }
        return list;
    }

    // Lấy chi tiết 1 đơn đặt xe theo ID
    public Booking getBookingById(int id) {
        if (connection == null) return null;
        String sql = "SELECT b.*, a.fullname as customerName, a.phone as customerPhone, a.email as customerEmail, "
                   + "c.name as carName, c.imageUrl as carImageUrl, c.pricePerDay as carPricePerDay, c.category as carCategory, "
                   + "br.name as carBrandName "
                   + "FROM Booking b "
                   + "JOIN Account a ON b.accountId = a.id "
                   + "JOIN Car c ON b.carId = c.id "
                   + "LEFT JOIN Brand br ON c.brandId = br.id "
                   + "WHERE b.id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return mapBooking(rs);
            }
        } catch (Exception e) {
            System.out.println("Error getBookingById: " + e.getMessage());
        }
        return null;
    }

    // Cập nhật trạng thái đơn đặt xe
    public boolean updateBookingStatus(int bookingId, int newStatus) {
        if (connection == null) return false;
        String sql = "UPDATE Booking SET status = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, newStatus);
            st.setInt(2, bookingId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("Error updateBookingStatus: " + e.getMessage());
        }
        return false;
    }

    // Ký Hợp đồng Điện tử (E-Sign) hoặc Cập nhật / Duyệt Hợp đồng giấy bởi Staff/Admin
    public boolean updateContractInfo(int bookingId, String contractStatus, String contractCode, String signedBy, String idCard) {
        if (connection == null) return false;
        String sql = "UPDATE Booking SET contractStatus = ?, contractCode = ?, contractSignedBy = ?, contractSignedAt = GETDATE(), "
                   + "idCard = CASE WHEN ? IS NOT NULL AND LEN(?) > 0 THEN ? ELSE idCard END WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, contractStatus);
            st.setString(2, contractCode);
            st.setString(3, signedBy);
            st.setString(4, idCard);
            st.setString(5, idCard != null ? idCard.trim() : "");
            st.setString(6, idCard != null ? idCard.trim() : "");
            st.setInt(7, bookingId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("Error updateContractInfo: " + e.getMessage());
        }
        return false;
    }

    // Cập nhật thông tin khi khách hàng hoàn tất Thanh toán Online (Chuyển khoản QR / Sandbox)
    public boolean confirmOnlinePayment(int bookingId, String paymentStatus, String transactionCode) {
        if (connection == null) return false;
        String sql = "UPDATE Booking SET paymentMethod = 'ONLINE', paymentStatus = ?, transactionCode = ?, status = CASE WHEN status = 1 THEN 2 ELSE status END WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, paymentStatus);
            st.setString(2, transactionCode);
            st.setInt(3, bookingId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("Error confirmOnlinePayment: " + e.getMessage());
        }
        return false;
    }

    // Tính tổng doanh thu (không tính đơn đã hủy status = 5 và status = 3 nếu hủy)
    public double getTotalRevenue() {
        if (connection == null) return 0;
        String sql = "SELECT ISNULL(SUM(totalAmount), 0) FROM Booking WHERE status != 5";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getDouble(1);
            }
        } catch (Exception e) {
            System.out.println("Error getTotalRevenue: " + e.getMessage());
        }
        return 0;
    }

    // Doanh thu hôm nay (Theo ngày)
    public double getRevenueToday() {
        if (connection == null) return 0;
        String sql = "SELECT ISNULL(SUM(totalAmount), 0) FROM Booking WHERE status != 5 AND CAST(createdAt AS DATE) = CAST(GETDATE() AS DATE)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {}
        return 0;
    }

    // Doanh thu tháng này (Theo tháng)
    public double getRevenueThisMonth() {
        if (connection == null) return 0;
        String sql = "SELECT ISNULL(SUM(totalAmount), 0) FROM Booking WHERE status != 5 AND MONTH(createdAt) = MONTH(GETDATE()) AND YEAR(createdAt) = YEAR(GETDATE())";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {}
        return 0;
    }

    // Doanh thu năm nay (Theo năm)
    public double getRevenueThisYear() {
        if (connection == null) return 0;
        String sql = "SELECT ISNULL(SUM(totalAmount), 0) FROM Booking WHERE status != 5 AND YEAR(createdAt) = YEAR(GETDATE())";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {}
        return 0;
    }

    // Thống kê doanh thu lọc theo Ngày / Tháng / Năm bất kỳ (Chức năng Admin #11)
    public double getFilteredRevenue(String specificDate, String specificMonth, Integer specificYear) {
        if (connection == null) return 0;
        StringBuilder sql = new StringBuilder("SELECT ISNULL(SUM(totalAmount), 0) FROM Booking WHERE status != 5 ");
        try {
            if (specificDate != null && !specificDate.trim().isEmpty()) {
                sql.append("AND CAST(createdAt AS DATE) = ? ");
                PreparedStatement st = connection.prepareStatement(sql.toString());
                st.setString(1, specificDate.trim());
                ResultSet rs = st.executeQuery();
                if (rs.next()) return rs.getDouble(1);
            } else if (specificMonth != null && specificMonth.contains("-")) {
                String[] parts = specificMonth.split("-");
                int y = Integer.parseInt(parts[0]);
                int m = Integer.parseInt(parts[1]);
                sql.append("AND YEAR(createdAt) = ? AND MONTH(createdAt) = ? ");
                PreparedStatement st = connection.prepareStatement(sql.toString());
                st.setInt(1, y);
                st.setInt(2, m);
                ResultSet rs = st.executeQuery();
                if (rs.next()) return rs.getDouble(1);
            } else if (specificYear != null && specificYear > 2000) {
                sql.append("AND YEAR(createdAt) = ? ");
                PreparedStatement st = connection.prepareStatement(sql.toString());
                st.setInt(1, specificYear);
                ResultSet rs = st.executeQuery();
                if (rs.next()) return rs.getDouble(1);
            }
        } catch (Exception e) {
            System.out.println("Error getFilteredRevenue: " + e.getMessage());
        }
        return getTotalRevenue();
    }

    // Đếm tổng số đơn đặt xe
    public int countTotalBookings() {
        if (connection == null) return 0;
        String sql = "SELECT COUNT(*) FROM Booking";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
        }
        return 0;
    }

    // Đếm số đơn đặt xe theo trạng thái
    public int countBookingsByStatus(int status) {
        if (connection == null) return 0;
        String sql = "SELECT COUNT(*) FROM Booking WHERE status = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, status);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
        }
        return 0;
    }
}
