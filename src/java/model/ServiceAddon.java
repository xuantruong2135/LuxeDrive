package model;

public class ServiceAddon {
    private int id;
    private String code;
    private String name;
    private double price;
    private String unit;
    private String description;
    private int status; // 1: Hoạt động, 0: Tạm ngưng

    public ServiceAddon() {
    }

    public ServiceAddon(int id, String code, String name, double price, String unit, String description, int status) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.price = price;
        this.unit = unit;
        this.description = description;
        this.status = status;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }

    public String getUnit() { return unit; }
    public void setUnit(String unit) { this.unit = unit; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }
}
