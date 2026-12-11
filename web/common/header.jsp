<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Furniture Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/home">FurnitureShop</a>
        <div class="navbar-nav ms-auto align-items-center">
            <a class="nav-link" href="${pageContext.request.contextPath}/home">Trang chủ</a>
            <a class="nav-link" href="${pageContext.request.contextPath}/products">Sản phẩm</a>
            <a class="nav-link" href="${pageContext.request.contextPath}/cart">Giỏ hàng</a>
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <c:if test="${sessionScope.user.role == 'ADMIN'}">
                        <a class="nav-link text-warning" href="${pageContext.request.contextPath}/admin/dashboard">Admin Dashboard</a>
                    </c:if>
                    <span class="nav-link text-light">Xin chào, <c:out value="${sessionScope.user.fullName}"/></span>
                    <a class="nav-link" href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
                </c:when>
                <c:otherwise>
                    <a class="nav-link" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</nav>