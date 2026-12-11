package dto;

import java.math.BigDecimal;

public class LowStockProductDTO {

    private int productId;
    private String productName;
    private String categoryName;
    private int stock;
    private BigDecimal price;

    public LowStockProductDTO() {
    }

    public LowStockProductDTO(int productId, String productName, int stock, BigDecimal price) {
        this(productId, productName, null, stock, price);
    }

    public LowStockProductDTO(int productId, String productName, String categoryName, int stock, BigDecimal price) {
        this.productId = productId;
        this.productName = productName;
        this.categoryName = categoryName;
        this.stock = stock;
        this.price = price;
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

    public int getStock() {
        return stock;
    }

    public void setStock(int stock) {
        this.stock = stock;
    }

    public BigDecimal getPrice() {
        return price;
    }

    public void setPrice(BigDecimal price) {
        this.price = price;
    }
}
