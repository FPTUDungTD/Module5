package dto;

import java.math.BigDecimal;

public class CategoryRevenueDTO {

    private int categoryId;
    private String categoryName;
    private int totalSold;
    private BigDecimal revenue;

    public CategoryRevenueDTO() {
    }

    public CategoryRevenueDTO(int categoryId, String categoryName, int totalSold, BigDecimal revenue) {
        this.categoryId = categoryId;
        this.categoryName = categoryName;
        this.totalSold = totalSold;
        this.revenue = revenue;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getCategoryName() {
        return categoryName;
    }

    public void setCategoryName(String categoryName) {
        this.categoryName = categoryName;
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
