package model;

public class Car {
    private int id;
    private int brandId;
    private String name;
    private double pricePerDay;
    private String category; // Sedan, SUV, Supercar, Coupe, Convertible
    private int status;      // 1: Available, 2: Renting, 3: Maintenance
    private String imageUrl;
    private String description;
    private String brandName; // Tên hãng khi join bảng Brand

    // Thông số kỹ thuật & Lịch bảo dưỡng (Chức năng Admin #6 & #7)
    private int seats = 4;
    private String transmission = "Tự động 8 cấp";
    private String fuelType = "Xăng RON 95-V";
    private String engine = "V8 4.0L Twin-Turbo";
    private String maintenanceSchedule = "Bảo dưỡng định kỳ tiêu chuẩn hãng";

    // Số liệu thống kê hiệu suất cho thuê của từng dòng xe (Chức năng Admin #10)
    private int rentalCount = 0;
    private double totalRevenueGenerated = 0;

    public Car() {
    }

    public Car(int id, int brandId, String name, double pricePerDay, String category, int status, String imageUrl, String description) {
        this.id = id;
        this.brandId = brandId;
        this.name = name;
        this.pricePerDay = pricePerDay;
        this.category = category;
        this.status = status;
        this.imageUrl = imageUrl;
        this.description = description;
    }

    public Car(int id, int brandId, String name, double pricePerDay, String category, int status, String imageUrl, String description, String brandName) {
        this.id = id;
        this.brandId = brandId;
        this.name = name;
        this.pricePerDay = pricePerDay;
        this.category = category;
        this.status = status;
        this.imageUrl = imageUrl;
        this.description = description;
        this.brandName = brandName;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getBrandId() { return brandId; }
    public void setBrandId(int brandId) { this.brandId = brandId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public double getPricePerDay() { return pricePerDay; }
    public void setPricePerDay(double pricePerDay) { this.pricePerDay = pricePerDay; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getBrandName() { return brandName; }
    public void setBrandName(String brandName) { this.brandName = brandName; }

    public int getSeats() { return seats; }
    public void setSeats(int seats) { this.seats = seats; }

    public String getTransmission() { return transmission; }
    public void setTransmission(String transmission) { this.transmission = transmission; }

    public String getFuelType() { return fuelType; }
    public void setFuelType(String fuelType) { this.fuelType = fuelType; }

    public String getEngine() { return engine; }
    public void setEngine(String engine) { this.engine = engine; }

    public String getMaintenanceSchedule() { return maintenanceSchedule; }
    public void setMaintenanceSchedule(String maintenanceSchedule) { this.maintenanceSchedule = maintenanceSchedule; }

    public int getRentalCount() { return rentalCount; }
    public void setRentalCount(int rentalCount) { this.rentalCount = rentalCount; }

    public double getTotalRevenueGenerated() { return totalRevenueGenerated; }
    public void setTotalRevenueGenerated(double totalRevenueGenerated) { this.totalRevenueGenerated = totalRevenueGenerated; }
}
