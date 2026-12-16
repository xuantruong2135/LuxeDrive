package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.Review;

public class ReviewDAO extends DBContext {

    private Review mapReview(ResultSet rs) throws Exception {
        Review r = new Review(
            rs.getInt("id"),
            rs.getInt("accountId"),
            rs.getInt("carId"),
            rs.getInt("rating"),
            rs.getString("comment"),
            rs.getTimestamp("createdAt") != null ? new java.util.Date(rs.getTimestamp("createdAt").getTime()) : rs.getDate("createdAt"),
            rs.getString("customerName")
        );
        try { r.setCarName(rs.getString("carName")); } catch (Exception ignored) {}
        try { r.setAdminReply(rs.getString("adminReply")); } catch (Exception ignored) {}
        try { r.setStatus(rs.getInt("status")); } catch (Exception ignored) { r.setStatus(1); }
        return r;
    }

    // Lấy danh sách đánh giá đã được duyệt (status = 1) theo mã xe cho trang khách hàng
    public List<Review> getReviewsByCarId(int carId) {
        List<Review> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT r.*, a.fullname AS customerName "
                   + "FROM Review r "
                   + "JOIN Account a ON r.accountId = a.id "
                   + "WHERE r.carId = ? AND ISNULL(r.status, 1) = 1 "
                   + "ORDER BY r.createdAt DESC, r.id DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, carId);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapReview(rs));
            }
        } catch (Exception e) {
            System.out.println("ReviewDAO getReviewsByCarId error: " + e.getMessage());
        }
        return list;
    }

    // Lấy toàn bộ đánh giá cho trang Quản trị Admin (Chức năng Admin #13)
    public List<Review> getAllReviewsForAdmin() {
        List<Review> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT r.*, a.fullname AS customerName, c.name AS carName "
                   + "FROM Review r "
                   + "JOIN Account a ON r.accountId = a.id "
                   + "JOIN Car c ON r.carId = c.id "
                   + "ORDER BY r.createdAt DESC, r.id DESC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapReview(rs));
            }
        } catch (Exception e) {
            System.out.println("ReviewDAO getAllReviewsForAdmin error: " + e.getMessage());
        }
        return list;
    }

    // Tính điểm sao trung bình của 1 xe
    public double getAverageRating(int carId) {
        if (connection == null) return 5.0;
        String sql = "SELECT AVG(CAST(rating AS FLOAT)) FROM Review WHERE carId = ? AND ISNULL(status, 1) = 1";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, carId);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                double avg = rs.getDouble(1);
                if (!rs.wasNull() && avg > 0) {
                    return Math.round(avg * 10.0) / 10.0;
                }
            }
        } catch (Exception e) {
            System.out.println("ReviewDAO getAverageRating error: " + e.getMessage());
        }
        return 5.0;
    }

    // Đếm tổng số lượt đánh giá đã duyệt của 1 xe
    public int countReviewsByCarId(int carId) {
        if (connection == null) return 0;
        String sql = "SELECT COUNT(*) FROM Review WHERE carId = ? AND ISNULL(status, 1) = 1";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, carId);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
        }
        return 0;
    }

    // Thêm đánh giá & bình luận mới sau chuyến đi
    public boolean addReview(int accountId, int carId, int rating, String comment) {
        if (connection == null) return false;
        String sql = "INSERT INTO Review (accountId, carId, rating, comment, createdAt, status) VALUES (?, ?, ?, ?, GETDATE(), 1)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, accountId);
            st.setInt(2, carId);
            st.setInt(3, Math.max(1, Math.min(5, rating)));
            st.setString(4, comment);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ReviewDAO addReview error: " + e.getMessage());
        }
        return false;
    }

    // Phản hồi bình luận của khách hàng bởi Admin (Chức năng Admin #13)
    public boolean replyToReview(int reviewId, String adminReply) {
        if (connection == null) return false;
        String sql = "UPDATE Review SET adminReply = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, adminReply);
            st.setInt(2, reviewId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ReviewDAO replyToReview error: " + e.getMessage());
        }
        return false;
    }

    // Duyệt hiển thị (status = 1) hoặc Ẩn (status = 0) đánh giá của khách hàng
    public boolean updateReviewStatus(int reviewId, int status) {
        if (connection == null) return false;
        String sql = "UPDATE Review SET status = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, status);
            st.setInt(2, reviewId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ReviewDAO updateReviewStatus error: " + e.getMessage());
        }
        return false;
    }

    // Xóa đánh giá vi phạm
    public boolean deleteReview(int reviewId) {
        if (connection == null) return false;
        String sql = "DELETE FROM Review WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, reviewId);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ReviewDAO deleteReview error: " + e.getMessage());
        }
        return false;
    }
}
