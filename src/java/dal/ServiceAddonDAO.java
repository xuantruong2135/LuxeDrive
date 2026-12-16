package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.ServiceAddon;

public class ServiceAddonDAO extends DBContext {

    public List<ServiceAddon> getAllAddons() {
        List<ServiceAddon> list = new ArrayList<>();
        if (connection == null) return list;
        String sql = "SELECT * FROM ServiceAddon ORDER BY id ASC";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(new ServiceAddon(
                    rs.getInt("id"),
                    rs.getString("code"),
                    rs.getString("name"),
                    rs.getDouble("price"),
                    rs.getString("unit"),
                    rs.getString("description"),
                    rs.getInt("status")
                ));
            }
        } catch (Exception e) {
            System.out.println("ServiceAddonDAO getAllAddons error: " + e.getMessage());
        }
        return list;
    }

    public boolean addAddon(String code, String name, double price, String unit, String description, int status) {
        if (connection == null) return false;
        String sql = "INSERT INTO ServiceAddon (code, name, price, unit, description, status) VALUES (?, ?, ?, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, code.toUpperCase());
            st.setString(2, name);
            st.setDouble(3, price);
            st.setString(4, unit);
            st.setString(5, description);
            st.setInt(6, status);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ServiceAddonDAO addAddon error: " + e.getMessage());
        }
        return false;
    }

    public boolean updateAddon(int id, String code, String name, double price, String unit, String description, int status) {
        if (connection == null) return false;
        String sql = "UPDATE ServiceAddon SET code = ?, name = ?, price = ?, unit = ?, description = ?, status = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, code.toUpperCase());
            st.setString(2, name);
            st.setDouble(3, price);
            st.setString(4, unit);
            st.setString(5, description);
            st.setInt(6, status);
            st.setInt(7, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ServiceAddonDAO updateAddon error: " + e.getMessage());
        }
        return false;
    }

    public boolean deleteAddon(int id) {
        if (connection == null) return false;
        String sql = "DELETE FROM ServiceAddon WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ServiceAddonDAO deleteAddon error: " + e.getMessage());
        }
        return false;
    }
}
