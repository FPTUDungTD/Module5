package dto;

import java.math.BigDecimal;

public class TopProductDTO {

    private int productId;
    private String productName;
    private String categoryName;
    private BigDecimal price;
    private int totalSold;
    private BigDecimal revenue;

    public TopProductDTO() {
    }

    public TopProductDTO(int productId, String productName, BigDecimal price, int totalSold, BigDecimal revenue) {
        this(productId, productName, null, price, totalSold, revenue);
    }

    public TopProductDTO(int productId, String productName, String categoryName,
                         BigDecimal price, int totalSold, BigDecimal revenue) {
        this.productId = productId;
        this.productName = productName;
        this.categoryName = categoryName;
        this.price = price;
        this.totalSold = totalSold;
        this.revenue = revenue;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }

    public int getTotalSold() {
        return totalSold;
    }

    public void setTotalSold(int totalSold) {
        this.totalSold = totalSold;
    }

    public BigDecimal getRevenue() {
        return revenue;
    }

    public void setRevenue(BigDecimal revenue) {
        this.revenue = revenue;
    }
}
