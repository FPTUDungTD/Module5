package dao;

import dto.CategoryRevenueDTO;
import dto.LowStockProductDTO;
import dto.TopProductDTO;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import utils.DBUtils;
import utils.OrderStatus;

public class DashboardDAO {

    public static final int DEFAULT_TOP_LIMIT = 5;
    public static final int DEFAULT_LOW_STOCK_THRESHOLD = 5;

    // 1. Tổng sản phẩm đang kinh doanh (status = 1)
    public int getTotalProducts() {
        String sql = "SELECT COUNT(*) FROM Products WHERE status = 1";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 2. Tổng số lượng sản phẩm đã bán (chỉ tính đơn COMPLETED)
    public int getTotalSold() {
        String sql = "SELECT ISNULL(SUM(od.quantity), 0) "
                   + "FROM OrderDetails od "
                   + "JOIN Orders o ON od.orderId = o.orderId "
                   + "WHERE o.status = ?";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, OrderStatus.COMPLETED);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // 3. Tổng doanh thu (chỉ tính đơn COMPLETED)
    public BigDecimal getTotalRevenue() {
        String sql = "SELECT ISNULL(SUM(totalAmount), 0) FROM Orders WHERE status = ?";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, OrderStatus.COMPLETED);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    BigDecimal total = rs.getBigDecimal(1);
                    return total != null ? total : BigDecimal.ZERO;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return BigDecimal.ZERO;
    }

    // 4. Top 5 sản phẩm bán chạy nhất (đơn COMPLETED)
    public List<TopProductDTO> getTopSellingProducts() {
        return getTopSellingProducts(DEFAULT_TOP_LIMIT);
    }

    public List<TopProductDTO> getTopSellingProducts(int limit) {
        List<TopProductDTO> list = new ArrayList<>();
        int safeLimit = limit > 0 ? limit : DEFAULT_TOP_LIMIT;
        String sql = "SELECT TOP (?) p.productId, p.productName, c.categoryName, p.price, "
                   + "SUM(od.quantity) AS totalSold, "
                   + "SUM(od.quantity * od.price) AS revenue "
                   + "FROM OrderDetails od "
                   + "JOIN Orders o ON od.orderId = o.orderId "
                   + "JOIN Products p ON od.productId = p.productId "
                   + "JOIN Categories c ON p.categoryId = c.categoryId "
                   + "WHERE o.status = ? "
                   + "GROUP BY p.productId, p.productName, c.categoryName, p.price "
                   + "ORDER BY totalSold DESC, revenue DESC, p.productId ASC";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, safeLimit);
            ps.setString(2, OrderStatus.COMPLETED);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new TopProductDTO(
                            rs.getInt("productId"),
                            rs.getString("productName"),
                            rs.getString("categoryName"),
                            rs.getBigDecimal("price"),
                            rs.getInt("totalSold"),
                            rs.getBigDecimal("revenue")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 5. Sản phẩm sắp hết hàng (stock <= 5 và đang kinh doanh status = 1)
    public List<LowStockProductDTO> getLowStockProducts() {
        return getLowStockProducts(DEFAULT_LOW_STOCK_THRESHOLD);
    }

    public List<LowStockProductDTO> getLowStockProducts(int threshold) {
        List<LowStockProductDTO> list = new ArrayList<>();
        int safeThreshold = Math.max(0, threshold);
        String sql = "SELECT p.productId, p.productName, c.categoryName, p.stock, p.price "
                   + "FROM Products p "
                   + "JOIN Categories c ON p.categoryId = c.categoryId "
                   + "WHERE p.status = 1 AND p.stock <= ? "
                   + "ORDER BY p.stock ASC, p.productId ASC";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, safeThreshold);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new LowStockProductDTO(
                            rs.getInt("productId"),
                            rs.getString("productName"),
                            rs.getString("categoryName"),
                            rs.getInt("stock"),
                            rs.getBigDecimal("price")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // 6. Thống kê số lượng đơn hàng theo từng trạng thái
    public Map<String, Integer> getOrderCountsByStatus() {
        Map<String, Integer> counts = new LinkedHashMap<>();
        counts.put(OrderStatus.PENDING, 0);
        counts.put(OrderStatus.CONFIRMED, 0);
        counts.put(OrderStatus.SHIPPING, 0);
        counts.put(OrderStatus.COMPLETED, 0);
        counts.put(OrderStatus.CANCELLED, 0);

        String sql = "SELECT status, COUNT(*) AS orderCount FROM Orders GROUP BY status";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                counts.put(rs.getString("status"), rs.getInt("orderCount"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return counts;
    }

    // 7. Thống kê doanh thu và số lượng bán theo danh mục (đơn COMPLETED)
    public List<CategoryRevenueDTO> getRevenueByCategory() {
        List<CategoryRevenueDTO> list = new ArrayList<>();
        String sql = "SELECT c.categoryId, c.categoryName, "
                   + "ISNULL(SUM(CASE WHEN o.status = ? THEN od.quantity ELSE 0 END), 0) AS totalSold, "
                   + "ISNULL(SUM(CASE WHEN o.status = ? THEN od.quantity * od.price ELSE 0 END), 0) AS revenue "
                   + "FROM Categories c "
                   + "LEFT JOIN Products p ON c.categoryId = p.categoryId "
                   + "LEFT JOIN OrderDetails od ON p.productId = od.productId "
                   + "LEFT JOIN Orders o ON od.orderId = o.orderId "
                   + "GROUP BY c.categoryId, c.categoryName "
                   + "ORDER BY revenue DESC, totalSold DESC, c.categoryId ASC";
        try (Connection conn = DBUtils.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, OrderStatus.COMPLETED);
            ps.setString(2, OrderStatus.COMPLETED);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new CategoryRevenueDTO(
                            rs.getInt("categoryId"),
                            rs.getString("categoryName"),
                            rs.getInt("totalSold"),
                            rs.getBigDecimal("revenue")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
