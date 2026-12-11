package controller;

import dao.DashboardDAO;
import dto.CategoryRevenueDTO;
import dto.LowStockProductDTO;
import dto.TopProductDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import utils.OrderStatus;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/admin/dashboard"})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        DashboardDAO dao = new DashboardDAO();

        int totalProducts = dao.getTotalProducts();
        int totalSold = dao.getTotalSold();
        BigDecimal totalRevenue = dao.getTotalRevenue();
        List<TopProductDTO> topProducts = dao.getTopSellingProducts();
        List<LowStockProductDTO> lowStockProducts = dao.getLowStockProducts();
        Map<String, Integer> orderStatusCounts = dao.getOrderCountsByStatus();
        List<CategoryRevenueDTO> categoryRevenues = dao.getRevenueByCategory();

        int totalOrders = 0;
        for (int count : orderStatusCounts.values()) {
            totalOrders += count;
        }
        int completedOrders = orderStatusCounts.getOrDefault(OrderStatus.COMPLETED, 0);

        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("totalSold", totalSold);
        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("topProducts", topProducts);
        request.setAttribute("lowStockProducts", lowStockProducts);
        request.setAttribute("lowStockCount", lowStockProducts.size());
        request.setAttribute("orderStatusCounts", orderStatusCounts);
        request.setAttribute("totalOrders", totalOrders);
        request.setAttribute("completedOrders", completedOrders);
        request.setAttribute("categoryRevenues", categoryRevenues);

        request.getRequestDispatcher("/admin/dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
