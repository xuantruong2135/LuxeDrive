package model;

import java.util.Date;

public class Booking {
    private int id;
    private int accountId;
    private int carId;
    private Date startDate;
    private Date endDate;
    private double totalAmount;
    private int status; // 1: Pending, 2: Paid Deposit, 3: Renting, 4: Completed, 5: Cancelled
    private Date createdAt;

    // Thông tin địa điểm, dịch vụ, thanh toán mở rộng
    private String pickupLocation;
    private String returnLocation;
    private String extras;
    private String paymentMethod;  // CASH hoặc ONLINE
    private String paymentStatus;  // UNPAID, DEPOSIT_PAID, PAID
    private String transactionCode;
    private String idCard;
    private String note;

    // Thông tin Hợp đồng thuê xe (Điện tử / Bản giấy)
    private String contractStatus;   // UNSIGNED, E_SIGNED, PAPER_SIGNED, VERIFIED
    private String contractCode;     // Mã hợp đồng: HD-LUXE-2026-000X
    private String contractSignedBy; // Chữ ký số của khách hoặc người xác nhận hồ sơ giấy
    private Date contractSignedAt;

    // Thuộc tính bổ sung khi join bảng Car, Brand, Account
    private String carName;
    private String carImageUrl;
    private double carPricePerDay;
    private String carCategory;
    private String carBrandName;
    private String customerName;
    private String customerPhone;
    private String customerEmail;

    public Booking() {
    }

    public Booking(int id, int accountId, int carId, Date startDate, Date endDate, double totalAmount, int status, Date createdAt) {
        this.id = id;
        this.accountId = accountId;
        this.carId = carId;
        this.startDate = startDate;
        this.endDate = endDate;
        this.totalAmount = totalAmount;
        this.status = status;
        this.createdAt = createdAt;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getAccountId() { return accountId; }
    public void setAccountId(int accountId) { this.accountId = accountId; }

    public int getCarId() { return carId; }
    public void setCarId(int carId) { this.carId = carId; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    public double getTotalPrice() { return totalAmount; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    public String getPickupLocation() { return pickupLocation; }
    public void setPickupLocation(String pickupLocation) { this.pickupLocation = pickupLocation; }

    public String getReturnLocation() { return returnLocation; }
    public void setReturnLocation(String returnLocation) { this.returnLocation = returnLocation; }

    public String getExtras() { return extras; }
    public void setExtras(String extras) { this.extras = extras; }

    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public String getTransactionCode() { return transactionCode; }
    public void setTransactionCode(String transactionCode) { this.transactionCode = transactionCode; }

    public String getIdCard() { return idCard; }
    public void setIdCard(String idCard) { this.idCard = idCard; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getCarImageUrl() { return carImageUrl; }
    public void setCarImageUrl(String carImageUrl) { this.carImageUrl = carImageUrl; }

    public double getCarPricePerDay() { return carPricePerDay; }
    public void setCarPricePerDay(double carPricePerDay) { this.carPricePerDay = carPricePerDay; }

    public String getCarCategory() { return carCategory; }
    public void setCarCategory(String carCategory) { this.carCategory = carCategory; }

    public String getCarBrandName() { return carBrandName; }
    public void setCarBrandName(String carBrandName) { this.carBrandName = carBrandName; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }

    public long getRentalDays() {
        if (startDate == null || endDate == null) return 1;
        long diff = endDate.getTime() - startDate.getTime();
        return Math.max(1L, (long) Math.ceil((double) diff / (1000 * 60 * 60 * 24)));
    }

    public double getDepositAmount() {
        return Math.round(totalAmount * 0.3);
    }

    public String getContractStatus() {
        if (contractStatus != null && !contractStatus.trim().isEmpty()) {
            return contractStatus;
        }
        // Tự động suy luận cho các đơn đang thuê / đã hoàn thành trước đây
        if (status == 3 || status == 4) {
            return "VERIFIED";
        }
        return "UNSIGNED";
    }

    public void setContractStatus(String contractStatus) {
        this.contractStatus = contractStatus;
    }

    public String getContractCode() {
        if (contractCode != null && !contractCode.trim().isEmpty()) {
            return contractCode;
        }
        return String.format("HD-LUXE-2026-%04d", id);
    }

    public void setContractCode(String contractCode) {
        this.contractCode = contractCode;
    }

    public String getContractSignedBy() {
        return contractSignedBy;
    }

    public void setContractSignedBy(String contractSignedBy) {
        this.contractSignedBy = contractSignedBy;
    }

    public Date getContractSignedAt() {
        return contractSignedAt;
    }

    public void setContractSignedAt(Date contractSignedAt) {
        this.contractSignedAt = contractSignedAt;
    }
}
