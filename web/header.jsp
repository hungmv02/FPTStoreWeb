<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<div class="top-promo-bar">
    Miễn phí vận chuyển cho đơn hàng từ 499.000đ &bull; Đổi trả linh hoạt trong 30 ngày
</div>

<header class="site-header">
    <div class="header-inner">
        <a href="${pageContext.request.contextPath}/home.jsp" class="brand-logo">
            CANIFA<span>STYLE</span>
        </a>

        <nav class="main-menu">
            <a href="${pageContext.request.contextPath}/home.jsp">Nữ</a>
            <a href="${pageContext.request.contextPath}/home.jsp">Nam</a>
            <a href="${pageContext.request.contextPath}/home.jsp">Phụ kiện</a>
            <a href="${pageContext.request.contextPath}/home.jsp" class="menu-sale">Giá tốt</a>
        </nav>

        <form action="${pageContext.request.contextPath}/home" method="get" class="header-search">
            <input type="text" name="keyword" value="${param.keyword}" placeholder="Tìm áo polo, quần jeans...">
            <button type="submit">Tìm</button>
        </form>

        <div class="header-actions">
            <a href="${pageContext.request.contextPath}/cart.jsp" class="action-link">Giỏ hàng</a>

            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <c:if test="${sessionScope.user.roleId == 1}">
                        <a href="${pageContext.request.contextPath}/admin/categories" class="action-link admin-pill">Quản trị</a>
                    </c:if>
                    <a href="${pageContext.request.contextPath}/profile" class="action-link">
                        ${sessionScope.user.fullName}
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="action-link">Thoát</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login" class="action-link">Tài khoản</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</header>