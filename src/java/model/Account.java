package model;

public class Account {
    private int id;
    private String username;
    private String password;
    private int role; // 1: Admin, 2: Staff, 3: Customer
    private String fullname;
    private String phone;
    private String email;
    private String driverLicense; // Giay phep lai xe (GPLX)

    public Account() {
    }

    public Account(int id, String username, String password, int role, String fullname, String phone, String email) {
        this(id, username, password, role, fullname, phone, email, null);
    }

    public Account(int id, String username, String password, int role, String fullname, String phone, String email, String driverLicense) {
        this.id = id;
        this.username = username;
        this.password = password;
        this.role = role;
        this.fullname = fullname;
        this.phone = phone;
        this.email = email;
        this.driverLicense = driverLicense;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
    public int getRole() { return role; }
    public void setRole(int role) { this.role = role; }
    
    public String getFullname() { return fullname; }
    public void setFullname(String fullname) { this.fullname = fullname; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getDriverLicense() { return driverLicense; }
    public void setDriverLicense(String driverLicense) { this.driverLicense = driverLicense; }
}