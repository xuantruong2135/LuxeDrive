package model;

import java.util.Date;

public class Review {
    private int id;
    private int accountId;
    private int carId;
    private int rating; // 1 to 5
    private String comment;
    private Date createdAt;
    private String customerName;
    private String carName;
    private String adminReply;
    private int status = 1; // 1: Đã duyệt hiển thị, 0: Ẩn / Chờ duyệt

    public Review() {
    }

    public Review(int id, int accountId, int carId, int rating, String comment, Date createdAt, String customerName) {
        this.id = id;
        this.accountId = accountId;
        this.carId = carId;
        this.rating = rating;
        this.comment = comment;
        this.createdAt = createdAt;
        this.customerName = customerName;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getAccountId() { return accountId; }
    public void setAccountId(int accountId) { this.accountId = accountId; }

    public int getCarId() { return carId; }
    public void setCarId(int carId) { this.carId = carId; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getComment() { return comment; }
    public void setComment(String comment) { this.comment = comment; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { this.createdAt = createdAt; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCarName() { return carName; }
    public void setCarName(String carName) { this.carName = carName; }

    public String getAdminReply() { return adminReply; }
    public void setAdminReply(String adminReply) { this.adminReply = adminReply; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }
}
