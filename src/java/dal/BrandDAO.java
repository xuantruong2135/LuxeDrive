package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.Brand;

public class BrandDAO extends DBContext {

    // Lấy tất cả hãng xe
    public List<Brand> getAllBrands() {
        List<Brand> list = new ArrayList<>();
        String sql = "SELECT * FROM Brand ORDER BY id ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new Brand(
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getString("logoUrl")
                ));
            }
        } catch (Exception e) {
            System.out.println("BrandDAO getAllBrands error: " + e.getMessage());
        }
        return list;
    }

    // Lấy thông tin 1 hãng xe theo ID
    public Brand getBrandById(int id) {
        String sql = "SELECT * FROM Brand WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return new Brand(
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getString("logoUrl")
                );
            }
        } catch (Exception e) {
            System.out.println("BrandDAO getBrandById error: " + e.getMessage());
        }
        return null;
    }

    // Thêm hãng xe mới (Chức năng Admin #3)
    public boolean addBrand(String name, String logoUrl) {
        if (connection == null) return false;
        String sql = "INSERT INTO Brand (name, logoUrl) VALUES (?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, name);
            st.setString(2, logoUrl != null && !logoUrl.isEmpty() ? logoUrl : "assets/images/brands/rolls-royce.svg");
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("BrandDAO addBrand error: " + e.getMessage());
        }
        return false;
    }

    // Cập nhật hãng xe
    public boolean updateBrand(int id, String name, String logoUrl) {
        if (connection == null) return false;
        String sql = "UPDATE Brand SET name = ?, logoUrl = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, name);
            st.setString(2, logoUrl);
            st.setInt(3, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("BrandDAO updateBrand error: " + e.getMessage());
        }
        return false;
    }

    // Kiểm tra số lượng xe thuộc hãng này trước khi xóa
    public int countCarsByBrandId(int brandId) {
        if (connection == null) return 0;
        String sql = "SELECT COUNT(*) FROM Car WHERE brandId = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, brandId);
            ResultSet rs = st.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
        }
        return 0;
    }

    // Xóa hãng xe
    public boolean deleteBrand(int id) {
        if (connection == null) return false;
        String sql = "DELETE FROM Brand WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("BrandDAO deleteBrand error: " + e.getMessage());
        }
        return false;
    }
}
