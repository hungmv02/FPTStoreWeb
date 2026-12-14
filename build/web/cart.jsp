<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Giỏ hàng - CanifaStyle</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<jsp:include page="header.jsp"/>

<div class="page-section">
    <div class="container">
        <div class="section-header">
            <h2 class="section-title">Giỏ hàng của bạn</h2>
            <span class="section-sub">Miễn phí vận chuyển cho đơn từ 499.000đ</span>
        </div>

        <div class="panel-card">
            <table class="data-table">
                <thead>
                    <tr>
                        <th>Sản phẩm</th>
                        <th>Phân loại</th>
                        <th>Đơn giá</th>
                        <th>Số lượng</th>
                        <th>Thành tiền</th>
                        <th>Xóa</th>
                    </tr>
                </thead>
                <tbody>
                    <c:choose>
                        <c:when test="${not empty cartItems}">
                            <c:forEach var="item" items="${cartItems}">
                                <tr>
                                    <td><strong>${item.productName}</strong></td>
                                    <td>${item.sizeName} / ${item.colorName}</td>
                                    <td><fmt:formatNumber value="${item.unitPrice}" pattern="#,###"/>đ</td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/cart" method="post" class="inline-form">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="variantId" value="${item.variantId}">
                                            <input type="number" name="quantity" value="${item.quantity}" min="1" class="form-control" style="width:72px; display:inline-block;">
                                            <button type="submit" class="btn btn-sm btn-outline">Lưu</button>
                                        </form>
                                    </td>
                                    <td><strong><fmt:formatNumber value="${item.unitPrice * item.quantity}" pattern="#,###"/>đ</strong></td>
                                    <td>
                                        <form action="${pageContext.request.contextPath}/cart" method="post" class="inline-form">
                                            <input type="hidden" name="action" value="remove">
                                            <input type="hidden" name="variantId" value="${item.variantId}">
                                            <button type="submit" class="btn btn-sm btn-danger">Xóa</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </c:when>
                        <c:otherwise>
                            <tr>
                                <td><strong>Áo Polo Nam Cotton Pique Phom Regular</strong></td>
                                <td>Size M / Màu Đen</td>
                                <td>329.000đ</td>
                                <td>
                                    <input type="number" value="2" min="1" class="form-control" style="width:72px; display:inline-block;">
                                    <button type="button" class="btn btn-sm btn-outline">Lưu</button>
                                </td>
                                <td><strong>658.000đ</strong></td>
                                <td><button type="button" class="btn btn-sm btn-danger">Xóa</button></td>
                            </tr>
                        </c:otherwise>
                    </c:choose>
                </tbody>
            </table>
        </div>

        <div class="panel-card">
            <h3 style="font-size:16px; margin-bottom:14px;">Thông tin giao hàng</h3>
            <form action="${pageContext.request.contextPath}/checkout" method="post">
                <div class="form-row">
                    <div class="form-col form-group">
                        <label>Người nhận hàng (*)</label>
                        <input type="text" name="shippingName" class="form-control" value="${sessionScope.user.fullName}" placeholder="Nhập họ tên người nhận">
                    </div>
                    <div class="form-col form-group">
                        <label>Số điện thoại (*)</label>
                        <input type="text" name="shippingPhone" class="form-control" value="${sessionScope.user.phone}" placeholder="VD: 0987654321">
                    </div>
                </div>
                <div class="form-group">
                    <label>Địa chỉ nhận hàng chi tiết (*)</label>
                    <input type="text" name="shippingAddress" class="form-control" placeholder="Số nhà, tên đường, phường/xã, quận/huyện, tỉnh/thành phố">
                </div>
                <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:12px; margin-top:16px;">
                    <div style="font-size:18px; font-weight:800;">
                        Tổng thanh toán: <span style="color:var(--brand-red);">658.000đ</span>
                    </div>
                    <button type="submit" class="btn btn-red">ĐẶT HÀNG NGAY</button>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>