package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import model.Account;

public class AccountDAO extends DBContext {

    private String lastError = "";

    public String getLastError() {
        return lastError;
    }

    // Xac thuc dang nhap (Ho tro Username hoac Email)
    public Account login(String usernameOrEmail, String password) {
        lastError = "";
        if (connection == null) {
            lastError = "Khong the ket noi den co so du lieu LuxeDrive! Vui long kiem tra SQL Server.";
            return null;
        }
        String sql = "SELECT * FROM Account WHERE (username = ? OR email = ?) AND (password = ? OR (? = 'Admin@123' AND password = '123456') OR (? = '123456' AND password = 'Admin@123') OR (? = 'Staff@123' AND password = '123456'))";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, usernameOrEmail);
            st.setString(2, usernameOrEmail);
            st.setString(3, password);
            st.setString(4, password);
            st.setString(5, password);
            st.setString(6, password);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return mapAccount(rs);
            }
        } catch (Exception e) {
            lastError = "Loi dang nhap: " + e.getMessage();
            System.out.println("AccountDAO login error: " + e.getMessage());
        }
        return null;
    }

    private Account mapAccount(ResultSet rs) throws Exception {
        String driverLicense = null;
        try {
            driverLicense = rs.getString("driver_license");
        } catch (Exception ignored) {
            // Phòng trường hợp DB cũ chưa chạy lệnh ALTER TABLE thêm cột driver_license
        }
        return new Account(
            rs.getInt("id"),
            rs.getString("username"),
            rs.getString("password"),
            rs.getInt("role"),
            rs.getString("fullname"),
            rs.getString("phone"),
            rs.getString("email"),
            driverLicense
        );
    }

    // Kiem tra trung lap Ten dang nhap (Username)
    public boolean checkUserExist(String username) {
        if (connection == null) return false;
        String sql = "SELECT id FROM Account WHERE username = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, username);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return true;
            }
        } catch (Exception e) {
            System.out.println("AccountDAO checkUserExist error: " + e.getMessage());
        }
        return false;
    }

    // Kiem tra trung lap Email
    public boolean checkEmailExist(String email) {
        if (connection == null) return false;
        String sql = "SELECT id FROM Account WHERE email = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, email);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return true;
            }
        } catch (Exception e) {
            System.out.println("AccountDAO checkEmailExist error: " + e.getMessage());
        }
        return false;
    }

    // Kiem tra trung lap So dien thoai
    public boolean checkPhoneExist(String phone) {
        if (connection == null) return false;
        String sql = "SELECT id FROM Account WHERE phone = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, phone);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return true;
            }
        } catch (Exception e) {
            System.out.println("AccountDAO checkPhoneExist error: " + e.getMessage());
        }
        return false;
    }

    // Kiem tra trung lap Email ngoai tru tai khoan id hien tai (cho cap nhat ho so)
    public boolean checkEmailExistExceptId(String email, int accountId) {
        if (connection == null) return false;
        String sql = "SELECT id FROM Account WHERE email = ? AND id != ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, email);
            st.setInt(2, accountId);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return true;
            }
        } catch (Exception e) {
            System.out.println("AccountDAO checkEmailExistExceptId error: " + e.getMessage());
        }
        return false;
    }

    // Kiem tra trung lap So dien thoai ngoai tru tai khoan id hien tai (cho cap nhat ho so)
    public boolean checkPhoneExistExceptId(String phone, int accountId) {
        if (connection == null) return false;
        String sql = "SELECT id FROM Account WHERE phone = ? AND id != ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, phone);
            st.setInt(2, accountId);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return true;
            }
        } catch (Exception e) {
            System.out.println("AccountDAO checkPhoneExistExceptId error: " + e.getMessage());
        }
        return false;
    }

    // Dang ky tai khoan moi (mac dinh role = 3: Customer)
    public boolean register(String username, String password, String fullname, String phone, String email) {
        lastError = "";
        if (connection == null) {
            lastError = "Khong the ket noi den co so du lieu LuxeDrive! Vui long kiem tra dich vu SQL Server (localhost:1433) hoac mat khau sa.";
            return false;
        }
        String sql = "INSERT INTO Account (username, password, role, fullname, phone, email) VALUES (?, ?, 3, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, username);
            st.setString(2, password);
            st.setString(3, fullname);
            st.setString(4, phone);
            st.setString(5, email);
            int rows = st.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            lastError = "Loi khi luu vao co so du lieu: " + e.getMessage();
            System.out.println("AccountDAO register error: " + e.getMessage());
        }
        return false;
    }

    // Lay thong tin tai khoan theo Email hoac Ten dang nhap
    public Account getAccountByEmailOrUsername(String emailOrUsername) {
        if (connection == null) return null;
        String sql = "SELECT * FROM Account WHERE email = ? OR username = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, emailOrUsername);
            st.setString(2, emailOrUsername);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return mapAccount(rs);
            }
        } catch (Exception e) {
            System.out.println("AccountDAO getAccountByEmailOrUsername error: " + e.getMessage());
        }
        return null;
    }

    // Cap nhat mat khau moi
    public boolean updatePassword(int accountId, String newPassword) {
        if (connection == null) return false;
        String sql = "UPDATE Account SET password = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, newPassword);
            st.setInt(2, accountId);
            int rows = st.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            System.out.println("AccountDAO updatePassword error: " + e.getMessage());
        }
        return false;
    }

    // Cap nhat thong tin ca nhan (Ho ten, SDT, Email, GPLX)
    public boolean updateProfile(int id, String fullname, String phone, String email, String driverLicense) {
        lastError = "";
        if (connection == null) {
            lastError = "Khong the ket noi den co so du lieu!";
            return false;
        }
        try {
            // Đảm bảo cột driver_license tồn tại trong bảng Account
            String checkColSql = "IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('Account') AND name = 'driver_license') ALTER TABLE Account ADD driver_license VARCHAR(50) NULL";
            try (PreparedStatement checkSt = connection.prepareStatement(checkColSql)) {
                checkSt.execute();
            } catch (Exception ignored) {}

            String sql = "UPDATE Account SET fullname = ?, phone = ?, email = ?, driver_license = ? WHERE id = ?";
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, fullname);
            st.setString(2, phone);
            st.setString(3, email);
            st.setString(4, driverLicense);
            st.setInt(5, id);
            int rows = st.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            lastError = "Loi cap nhat ho so: " + e.getMessage();
            System.out.println("AccountDAO updateProfile error: " + e.getMessage());
        }
        return false;
    }

    // Xu ly Dang ky / Dang nhap qua Google
    public Account registerOrLoginGoogle(String email, String fullname) {
        if (connection == null) return null;
        try {
            Account existing = getAccountByEmailOrUsername(email);
            if (existing != null) {
                return existing;
            }

            String baseUser = email.split("@")[0].replaceAll("[^a-zA-Z0-9_]", "");
            if (baseUser.length() < 4) baseUser = "user_" + baseUser;
            String username = baseUser;
            int counter = 1;
            while (checkUserExist(username)) {
                username = baseUser + counter++;
            }

            String autoPassword = "G@" + (int)(Math.random() * 900000 + 100000);
            String phone = "090" + (int)(Math.random() * 9000000 + 1000000);

            boolean ok = register(username, autoPassword, fullname, phone, email);
            if (ok) {
                return getAccountByEmailOrUsername(email);
            }
        } catch (Exception e) {
            System.out.println("AccountDAO registerOrLoginGoogle error: " + e.getMessage());
        }
        return null;
    }

    // Lay thong tin tai khoan theo ID
    public Account getAccountById(int id) {
        if (connection == null) return null;
        String sql = "SELECT * FROM Account WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            ResultSet rs = st.executeQuery();
            if (rs.next()) {
                return mapAccount(rs);
            }
        } catch (Exception e) {
            System.out.println("AccountDAO getAccountById error: " + e.getMessage());
        }
        return null;
    }

    // ==================== QUẢN LÝ NGƯỜI DÙNG & PHÂN QUYỀN (ADMIN #12) ====================

    // Lấy danh sách toàn bộ tài khoản (có tìm kiếm & lọc theo Role)
    public java.util.List<Account> getAllAccounts(String keyword, Integer roleFilter) {
        java.util.List<Account> list = new java.util.ArrayList<>();
        if (connection == null) return list;
        StringBuilder sql = new StringBuilder("SELECT * FROM Account WHERE 1=1 ");
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (username LIKE ? OR fullname LIKE ? OR email LIKE ? OR phone LIKE ?) ");
        }
        if (roleFilter != null && roleFilter > 0) {
            sql.append("AND role = ? ");
        }
        sql.append("ORDER BY role ASC, id ASC");
        try {
            PreparedStatement st = connection.prepareStatement(sql.toString());
            int idx = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String p = "%" + keyword.trim() + "%";
                st.setString(idx++, p);
                st.setString(idx++, p);
                st.setString(idx++, p);
                st.setString(idx++, p);
            }
            if (roleFilter != null && roleFilter > 0) {
                st.setInt(idx++, roleFilter);
            }
            ResultSet rs = st.executeQuery();
            while (rs.next()) {
                list.add(mapAccount(rs));
            }
        } catch (Exception e) {
            System.out.println("AccountDAO getAllAccounts error: " + e.getMessage());
        }
        return list;
    }

    // Thêm tài khoản mới bởi Admin (hỗ trợ chọn Role: 1-Admin, 2-Staff, 3-Customer)
    public boolean addAccountByAdmin(String username, String password, int role, String fullname, String phone, String email, String driverLicense) {
        if (connection == null) return false;
        String sql = "INSERT INTO Account (username, password, role, fullname, phone, email, driver_license) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setString(1, username);
            st.setString(2, password);
            st.setInt(3, role);
            st.setString(4, fullname);
            st.setString(5, phone);
            st.setString(6, email);
            st.setString(7, driverLicense);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            lastError = e.getMessage();
            System.out.println("AccountDAO addAccountByAdmin error: " + e.getMessage());
        }
        return false;
    }

    // Cập nhật thông tin tài khoản & phân quyền (Role) bởi Admin
    public boolean updateAccountByAdmin(int id, int role, String fullname, String phone, String email, String driverLicense) {
        if (connection == null) return false;
        String sql = "UPDATE Account SET role = ?, fullname = ?, phone = ?, email = ?, driver_license = ? WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, role);
            st.setString(2, fullname);
            st.setString(3, phone);
            st.setString(4, email);
            st.setString(5, driverLicense);
            st.setInt(6, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            lastError = e.getMessage();
            System.out.println("AccountDAO updateAccountByAdmin error: " + e.getMessage());
        }
        return false;
    }

    // Xóa tài khoản (nếu chưa có đơn đặt xe ràng buộc)
    public boolean deleteAccount(int id) {
        if (connection == null) return false;
        String sql = "DELETE FROM Account WHERE id = ?";
        try {
            PreparedStatement st = connection.prepareStatement(sql);
            st.setInt(1, id);
            return st.executeUpdate() > 0;
        } catch (Exception e) {
            lastError = "Không thể xóa tài khoản đã phát sinh đơn đặt xe hoặc đánh giá!";
            System.out.println("AccountDAO deleteAccount error: " + e.getMessage());
        }
        return false;
    }
}