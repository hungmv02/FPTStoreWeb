<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chi tiết sản phẩm - CanifaStyle</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<jsp:include page="header.jsp"/>

<div class="page-section">
    <div class="container">
        <div class="detail-grid">
            <div class="detail-gallery">
                <div class="product-placeholder">
                    <span>100% COTTON PIQUE</span>
                    <strong>Ảnh chi tiết sản phẩm</strong>
                </div>
            </div>

            <div class="detail-summary">
                <div class="product-cat">${not empty product.categoryName ? product.categoryName : 'Áo Thun & Polo Nam'}</div>
                <h1 style="font-size:26px; font-weight:800; margin:6px 0 14px;">
                    ${not empty product.productName ? product.productName : 'Áo Polo Nam Cotton Pique Phom Regular'}
                </h1>

                <div class="price-row" style="margin-bottom:18px;">
                    <span class="price-current on-sale" style="font-size:24px;">329.000đ</span>
                    <span class="price-original" style="font-size:15px;">390.000đ</span>
                </div>

                <p style="color:var(--ink-gray); margin-bottom:22px;">
                    ${not empty product.description ? product.description : 'Thiết kế cổ bẻ thanh lịch, chất liệu 100% Cotton Pique mềm mại, thấm hút mồ hôi vượt trội cho ngày dài năng động.'}
                </p>

                <form action="${pageContext.request.contextPath}/cart" method="post">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="productId" value="${product.productId}">

                    <div class="form-group">
                        <label>Màu sắc</label>
                        <div class="option-pills">
                            <label class="pill-choice"><input type="radio" name="colorId" value="1" checked> Đen</label>
                            <label class="pill-choice"><input type="radio" name="colorId" value="3"> Xanh Navy</label>
                            <label class="pill-choice"><input type="radio" name="colorId" value="2"> Trắng</label>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>Kích cỡ (Size)</label>
                        <div class="option-pills">
                            <label class="pill-choice"><input type="radio" name="sizeId" value="1" checked> S</label>
                            <label class="pill-choice"><input type="radio" name="sizeId" value="2"> M</label>
                            <label class="pill-choice"><input type="radio" name="sizeId" value="3"> L</label>
                            <label class="pill-choice"><input type="radio" name="sizeId" value="4"> XL</label>
                        </div>
                    </div>

                    <div class="form-group" style="max-width:130px;">
                        <label>Số lượng</label>
                        <input type="number" name="quantity" value="1" min="1" class="form-control">
                    </div>

                    <button type="submit" class="btn btn-red">THÊM VÀO GIỎ HÀNG</button>
                    <a href="${pageContext.request.contextPath}/home.jsp" class="btn btn-outline" style="margin-left:8px;">QUAY LẠI</a>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>