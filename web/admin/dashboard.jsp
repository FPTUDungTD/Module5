<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html" pageEncoding="UTF-8" %>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Thống Kê - FurnitureShop Admin</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f4f6f9;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .kpi-card {
            border: none;
            border-radius: 12px;
            transition: transform 0.2s ease;
        }
        .kpi-card:hover {
            transform: translateY(-3px);
        }
        .kpi-icon {
            width: 52px;
            height: 52px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            flex-shrink: 0;
        }
        .table-card {
            border: none;
            border-radius: 12px;
            overflow: hidden;
        }
        .status-pill {
            border-radius: 10px;
            padding: 10px 14px;
            background: #fff;
            border: 1px solid #e9ecef;
        }
    </style>
</head>
<body>

    <!-- Thanh điều hướng Admin -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark shadow-sm mb-4">
        <div class="container">
            <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/admin/dashboard">
                <i class="bi bi-speedometer2 me-2 text-warning"></i>FurnitureShop Admin
            </a>
            <div class="d-flex align-items-center gap-2">
                <c:if test="${not empty sessionScope.user}">
                    <span class="text-light small me-2 d-none d-md-inline">
                        <i class="bi bi-person-circle me-1 text-warning"></i>
                        <c:out value="${sessionScope.user.fullName}"/>
                    </span>
                </c:if>
                <a href="${pageContext.request.contextPath}/home" class="btn btn-outline-light btn-sm">
                    <i class="bi bi-house-door me-1"></i>Trang chủ Shop
                </a>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-warning btn-sm">
                    <i class="bi bi-box-arrow-right me-1"></i>Đăng xuất
                </a>
            </div>
        </div>
    </nav>

    <div class="container pb-5">
        <!-- Tiêu đề trang -->
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
            <div>
                <h3 class="fw-bold mb-1">Dashboard Thống Kê Kinh Doanh</h3>
                <p class="text-muted mb-0">
                    Tổng hợp số liệu sản phẩm, tồn kho và doanh thu từ các đơn hàng đã hoàn thành (<strong>COMPLETED</strong>)
                </p>
            </div>
            <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-primary btn-sm">
                <i class="bi bi-arrow-clockwise me-1"></i>Làm mới số liệu
            </a>
        </div>

        <!-- Hàng 1: 4 Thẻ KPI Cards -->
        <div class="row g-4 mb-4">
            <!-- KPI 1: Tổng sản phẩm đang kinh doanh -->
            <div class="col-md-6 col-xl-3">
                <div class="card kpi-card shadow-sm h-100">
                    <div class="card-body d-flex align-items-center justify-content-between p-4">
                        <div>
                            <p class="text-muted text-uppercase fw-semibold small mb-1">Sản phẩm đang bán</p>
                            <h2 class="fw-bold mb-0 text-primary">${totalProducts}</h2>
                            <small class="text-muted">Mặt hàng đang hoạt động</small>
                        </div>
                        <div class="kpi-icon bg-primary bg-opacity-10 text-primary">
                            <i class="bi bi-box-seam"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- KPI 2: Tổng số lượng đã bán -->
            <div class="col-md-6 col-xl-3">
                <div class="card kpi-card shadow-sm h-100">
                    <div class="card-body d-flex align-items-center justify-content-between p-4">
                        <div>
                            <p class="text-muted text-uppercase fw-semibold small mb-1">Tổng SP đã bán</p>
                            <h2 class="fw-bold mb-0 text-success">${totalSold}</h2>
                            <small class="text-muted">Tính trên ${completedOrders} đơn COMPLETED</small>
                        </div>
                        <div class="kpi-icon bg-success bg-opacity-10 text-success">
                            <i class="bi bi-cart-check"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- KPI 3: Tổng doanh thu -->
            <div class="col-md-6 col-xl-3">
                <div class="card kpi-card shadow-sm h-100">
                    <div class="card-body d-flex align-items-center justify-content-between p-4">
                        <div>
                            <p class="text-muted text-uppercase fw-semibold small mb-1">Doanh thu hoàn thành</p>
                            <h3 class="fw-bold mb-0 text-warning">
                                <fmt:formatNumber value="${totalRevenue}" pattern="#,##0"/> ₫
                            </h3>
                            <small class="text-muted">Chỉ tính đơn COMPLETED</small>
                        </div>
                        <div class="kpi-icon bg-warning bg-opacity-10 text-warning">
                            <i class="bi bi-currency-dollar"></i>
                        </div>
                    </div>
                </div>
            </div>

            <!-- KPI 4: Cảnh báo tồn kho & Đơn hàng -->
            <div class="col-md-6 col-xl-3">
                <div class="card kpi-card shadow-sm h-100">
                    <div class="card-body d-flex align-items-center justify-content-between p-4">
                        <div>
                            <p class="text-muted text-uppercase fw-semibold small mb-1">Sắp hết hàng</p>
                            <h2 class="fw-bold mb-0 text-danger">${lowStockCount}</h2>
                            <small class="text-muted">SP tồn kho &le; 5 / Tổng ${totalOrders} đơn</small>
                        </div>
                        <div class="kpi-icon bg-danger bg-opacity-10 text-danger">
                            <i class="bi bi-exclamation-octagon"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Hàng 2: Phân bổ đơn hàng theo trạng thái -->
        <div class="card table-card shadow-sm mb-4">
            <div class="card-body py-3">
                <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-2">
                    <span class="fw-semibold text-secondary small text-uppercase">
                        <i class="bi bi-clipboard-data me-1"></i>Phân bổ ${totalOrders} đơn hàng theo trạng thái
                    </span>
                    <small class="text-muted">Chỉ trạng thái <strong>COMPLETED</strong> được ghi nhận vào doanh thu</small>
                </div>
                <div class="row g-2 text-center">
                    <div class="col-6 col-md">
                        <div class="status-pill">
                            <span class="badge bg-secondary mb-1">PENDING</span>
                            <div class="fw-bold fs-5">${orderStatusCounts['PENDING']}</div>
                            <small class="text-muted">Chờ xác nhận</small>
                        </div>
                    </div>
                    <div class="col-6 col-md">
                        <div class="status-pill">
                            <span class="badge bg-info text-dark mb-1">CONFIRMED</span>
                            <div class="fw-bold fs-5">${orderStatusCounts['CONFIRMED']}</div>
                            <small class="text-muted">Đã xác nhận</small>
                        </div>
                    </div>
                    <div class="col-6 col-md">
                        <div class="status-pill">
                            <span class="badge bg-primary mb-1">SHIPPING</span>
                            <div class="fw-bold fs-5">${orderStatusCounts['SHIPPING']}</div>
                            <small class="text-muted">Đang giao hàng</small>
                        </div>
                    </div>
                    <div class="col-6 col-md">
                        <div class="status-pill border-success">
                            <span class="badge bg-success mb-1">COMPLETED</span>
                            <div class="fw-bold fs-5 text-success">${orderStatusCounts['COMPLETED']}</div>
                            <small class="text-muted">Hoàn thành</small>
                        </div>
                    </div>
                    <div class="col-12 col-md">
                        <div class="status-pill">
                            <span class="badge bg-danger mb-1">CANCELLED</span>
                            <div class="fw-bold fs-5 text-danger">${orderStatusCounts['CANCELLED']}</div>
                            <small class="text-muted">Đã hủy</small>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Hàng 3: Bảng Top bán chạy & Cảnh báo sắp hết hàng -->
        <div class="row g-4 mb-4">
            <!-- Bảng trái: Top 5 sản phẩm bán chạy -->
            <div class="col-lg-7">
                <div class="card table-card shadow-sm h-100">
                    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold mb-0">
                            <i class="bi bi-trophy-fill text-warning me-2"></i>Top 5 sản phẩm bán chạy nhất
                        </h5>
                        <span class="badge bg-success-subtle text-success">Đơn COMPLETED</span>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-3">Top</th>
                                        <th>Sản phẩm</th>
                                        <th class="text-end">Đơn giá</th>
                                        <th class="text-center">Đã bán</th>
                                        <th class="text-end pe-3">Doanh thu</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:choose>
                                        <c:when test="${empty topProducts}">
                                            <tr>
                                                <td colspan="5" class="text-center text-muted py-4">
                                                    Chưa có dữ liệu bán hàng hoàn thành.
                                                </td>
                                            </tr>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach var="p" items="${topProducts}" varStatus="loop">
                                                <tr>
                                                    <td class="ps-3">
                                                        <span class="badge ${loop.count == 1 ? 'bg-warning text-dark' : (loop.count == 2 ? 'bg-secondary' : (loop.count == 3 ? 'bg-danger' : 'bg-light text-dark border'))}">
                                                            #${loop.count}
                                                        </span>
                                                    </td>
                                                    <td>
                                                        <div class="fw-medium"><c:out value="${p.productName}"/></div>
                                                        <c:if test="${not empty p.categoryName}">
                                                            <small class="text-muted"><c:out value="${p.categoryName}"/></small>
                                                        </c:if>
                                                    </td>
                                                    <td class="text-end text-muted">
                                                        <fmt:formatNumber value="${p.price}" pattern="#,##0"/> ₫
                                                    </td>
                                                    <td class="text-center">
                                                        <span class="badge bg-primary rounded-pill px-3">${p.totalSold}</span>
                                                    </td>
                                                    <td class="text-end fw-semibold text-success pe-3">
                                                        <fmt:formatNumber value="${p.revenue}" pattern="#,##0"/> ₫
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </c:otherwise>
                                    </c:choose>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Bảng phải: Sản phẩm sắp hết hàng (stock <= 5) -->
            <div class="col-lg-5">
                <div class="card table-card shadow-sm h-100">
                    <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold mb-0">
                            <i class="bi bi-exclamation-triangle-fill text-danger me-2"></i>Cảnh báo sắp hết hàng
                        </h5>
                        <span class="badge bg-danger-subtle text-danger">Tồn kho &le; 5</span>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-3">ID</th>
                                        <th>Sản phẩm</th>
                                        <th class="text-end">Giá bán</th>
                                        <th class="text-center pe-3">Tồn kho</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:choose>
                                        <c:when test="${empty lowStockProducts}">
                                            <tr>
                                                <td colspan="4" class="text-center text-muted py-4">
                                                    Tất cả sản phẩm đều còn đủ hàng trong kho.
                                                </td>
                                            </tr>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach var="item" items="${lowStockProducts}">
                                                <tr>
                                                    <td class="ps-3 text-muted">#${item.productId}</td>
                                                    <td>
                                                        <div class="fw-medium"><c:out value="${item.productName}"/></div>
                                                        <c:if test="${not empty item.categoryName}">
                                                            <small class="text-muted"><c:out value="${item.categoryName}"/></small>
                                                        </c:if>
                                                    </td>
                                                    <td class="text-end text-muted">
                                                        <fmt:formatNumber value="${item.price}" pattern="#,##0"/> ₫
                                                    </td>
                                                    <td class="text-center pe-3">
                                                        <c:choose>
                                                            <c:when test="${item.stock == 0}">
                                                                <span class="badge bg-danger px-3">Hết hàng (0)</span>
                                                            </c:when>
                                                            <c:when test="${item.stock <= 2}">
                                                                <span class="badge bg-danger px-3">Còn ${item.stock}</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-warning text-dark px-3">Còn ${item.stock}</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </c:otherwise>
                                    </c:choose>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Hàng 4: Thống kê doanh thu theo danh mục -->
        <div class="card table-card shadow-sm">
            <div class="card-header bg-white py-3 border-bottom d-flex justify-content-between align-items-center">
                <h5 class="fw-bold mb-0">
                    <i class="bi bi-bar-chart-fill text-primary me-2"></i>Doanh thu theo danh mục sản phẩm
                </h5>
                <span class="badge bg-primary-subtle text-primary">Đơn COMPLETED</span>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-3">#</th>
                                <th>Danh mục</th>
                                <th class="text-center">Số lượng đã bán</th>
                                <th class="text-end">Doanh thu</th>
                                <th style="width: 30%;" class="pe-3">Tỷ trọng doanh thu</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty categoryRevenues}">
                                    <tr>
                                        <td colspan="5" class="text-center text-muted py-4">
                                            Chưa có dữ liệu danh mục.
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="cat" items="${categoryRevenues}" varStatus="loop">
                                        <c:set var="percent" value="${totalRevenue > 0 ? (cat.revenue * 100 / totalRevenue) : 0}"/>
                                        <tr>
                                            <td class="ps-3 text-muted">${loop.count}</td>
                                            <td class="fw-medium"><c:out value="${cat.categoryName}"/></td>
                                            <td class="text-center">
                                                <span class="badge ${cat.totalSold > 0 ? 'bg-info text-dark' : 'bg-light text-muted border'} rounded-pill px-3">
                                                    ${cat.totalSold}
                                                </span>
                                            </td>
                                            <td class="text-end fw-semibold">
                                                <fmt:formatNumber value="${cat.revenue}" pattern="#,##0"/> ₫
                                            </td>
                                            <td class="pe-3">
                                                <div class="d-flex align-items-center gap-2">
                                                    <div class="progress flex-grow-1" style="height: 8px;">
                                                        <div class="progress-bar bg-primary" role="progressbar"
                                                             style="width: <fmt:formatNumber value='${percent}' maxFractionDigits='0' groupingUsed='false'/>%">
                                                        </div>
                                                    </div>
                                                    <small class="text-muted" style="min-width: 48px; text-align: right;">
                                                        <fmt:formatNumber value="${percent}" maxFractionDigits="1"/>%
                                                    </small>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
