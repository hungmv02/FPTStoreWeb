<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Thời trang cho mọi nhà - CanifaStyle</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<jsp:include page="header.jsp"/>

<!-- Hero Lookbook Banner -->
<section class="hero-lookbook">
    <div class="container hero-content">
        <div class="hero-text">
            <span class="hero-eyebrow">New Collection 2026</span>
            <h1>CHẤT LIỆU TỰ NHIÊN CHO MỌI KHOẢNH KHẮC</h1>
            <p>Khám phá dòng sản phẩm Cotton Pique & Linen thoáng nhẹ, phom dáng chuẩn mực dành cho thời trang hàng ngày.</p>
            <a href="#san-pham" class="btn btn-red">MUA SẮM NGAY</a>
            <a href="#bo-loc" class="btn btn-outline" style="margin-left:8px;">XEM BỘ SƯU TẬP</a>
        </div>

        <div class="hero-showcase">
            <div class="lookbook-tile">
                <div class="lookbook-tile-art">POLO COTTON</div>
                <span>Thời trang Nam</span>
            </div>
            <div class="lookbook-tile">
                <div class="lookbook-tile-art">LINEN MIDI</div>
                <span>Thời trang Nữ</span>
            </div>
            <div class="lookbook-tile">
                <div class="lookbook-tile-art">DENIM LAB</div>
                <span>Quần Jeans</span>
            </div>
        </div>
    </div>
</section>

<div class="container">
    <!-- Lối tắt danh mục -->
    <div class="category-strip">
        <a href="${pageContext.request.contextPath}/home?categoryId=1" class="cat-tile">Thời trang Nam</a>
        <a href="${pageContext.request.contextPath}/home?categoryId=2" class="cat-tile">Thời trang Nữ</a>
        <a href="${pageContext.request.contextPath}/home?categoryId=4" class="cat-tile">Áo Thun & Polo</a>
        <a href="${pageContext.request.contextPath}/home?categoryId=5" class="cat-tile">Quần Jeans</a>
        <a href="${pageContext.request.contextPath}/home?categoryId=3" class="cat-tile">Phụ kiện</a>
    </div>

    <!-- Thanh lọc sản phẩm -->
    <form id="bo-loc" action="${pageContext.request.contextPath}/home" method="get" class="filter-bar">
        <div class="form-col">
            <label>Từ khóa</label>
            <input type="text" name="keyword" class="form-control" value="${param.keyword}" placeholder="Nhập tên áo, quần, váy...">
        </div>
        <div class="form-col">
            <label>Danh mục</label>
            <select name="categoryId" class="form-control">
                <option value="">Tất cả danh mục</option>
                <c:forEach var="cat" items="${categories}">
                    <option value="${cat.categoryId}" ${param.categoryId == cat.categoryId ? 'selected' : ''}>
                        ${cat.categoryName}
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="form-col">
            <label>Khoảng giá</label>
            <select name="priceRange" class="form-control">
                <option value="">Tất cả mức giá</option>
                <option value="0-350000" ${param.priceRange == '0-350000' ? 'selected' : ''}>Dưới 350.000đ</option>
                <option value="350000-650000" ${param.priceRange == '350000-650000' ? 'selected' : ''}>350.000đ - 650.000đ</option>
                <option value="650000-99999999" ${param.priceRange == '650000-99999999' ? 'selected' : ''}>Trên 650.000đ</option>
            </select>
        </div>
        <div>
            <button type="submit" class="btn btn-primary">LỌC SẢN PHẨM</button>
        </div>
    </form>

    <!-- Danh sách sản phẩm nổi bật -->
    <div id="san-pham" class="section-header">
        <h2 class="section-title">Sản phẩm nổi bật</h2>
        <span class="section-sub">Thiết kế mới nhất trong tuần</span>
    </div>

    <div class="product-grid">
        <c:choose>
            <c:when test="${not empty products}">
                <c:forEach var="p" items="${products}">
                    <a href="${pageContext.request.contextPath}/product-detail?id=${p.productId}" class="product-card">
                        <div class="product-media">
                            <c:if test="${not empty p.salePrice}">
                                <span class="badge-discount">SALE</span>
                            </c:if>
                            <div class="product-placeholder">
                                <span>FASHION LOOKBOOK</span>
                                <strong>${p.productName}</strong>
                            </div>
                        </div>
                        <div class="swatch-row">
                            <span class="swatch-dot" style="background:#1A1A1A;"></span>
                            <span class="swatch-dot" style="background:#FFFFFF;"></span>
                            <span class="swatch-dot" style="background:#1B2A4A;"></span>
                        </div>
                        <div class="product-cat">${p.categoryName}</div>
                        <div class="product-name">${p.productName}</div>
                        <div class="price-row">
                            <span class="price-current ${not empty p.salePrice ? 'on-sale' : ''}">
                                <fmt:formatNumber value="${not empty p.salePrice ? p.salePrice : p.basePrice}" pattern="#,###"/>đ
                            </span>
                            <c:if test="${not empty p.salePrice}">
                                <span class="price-original"><fmt:formatNumber value="${p.basePrice}" pattern="#,###"/>đ</span>
                            </c:if>
                        </div>
                    </a>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <!-- Card mẫu 1 -->
                <a href="${pageContext.request.contextPath}/product_detail.jsp" class="product-card">
                    <div class="product-media">
                        <span class="badge-discount">-16%</span>
                        <span class="badge-new">Bán chạy</span>
                        <div class="product-placeholder">
                            <span>100% COTTON PIQUE</span>
                            <strong>Áo Polo Nam Regular</strong>
                        </div>
                    </div>
                    <div class="swatch-row">
                        <span class="swatch-dot" style="background:#1A1A1A;"></span>
                        <span class="swatch-dot" style="background:#1B2A4A;"></span>
                        <span class="swatch-dot" style="background:#FFFFFF;"></span>
                    </div>
                    <div class="product-cat">Áo Thun & Polo Nam</div>
                    <div class="product-name">Áo Polo Nam Cotton Pique Phom Regular</div>
                    <div class="price-row">
                        <span class="price-current on-sale">329.000đ</span>
                        <span class="price-original">390.000đ</span>
                    </div>
                </a>

                <!-- Card mẫu 2 -->
                <a href="${pageContext.request.contextPath}/product_detail.jsp" class="product-card">
                    <div class="product-media">
                        <span class="badge-discount">-10%</span>
                        <div class="product-placeholder">
                            <span>DENIM LAB</span>
                            <strong>Quần Jeans Nam Slim-Fit</strong>
                        </div>
                    </div>
                    <div class="swatch-row">
                        <span class="swatch-dot" style="background:#3B5998;"></span>
                        <span class="swatch-dot" style="background:#1A1A1A;"></span>
                    </div>
                    <div class="product-cat">Quần Jeans Nam</div>
                    <div class="product-name">Quần Jeans Nam Slim-Fit Co Giãn Nhẹ</div>
                    <div class="price-row">
                        <span class="price-current on-sale">590.000đ</span>
                        <span class="price-original">650.000đ</span>
                    </div>
                </a>

                <!-- Card mẫu 3 -->
                <a href="${pageContext.request.contextPath}/product_detail.jsp" class="product-card">
                    <div class="product-media">
                        <span class="badge-discount">-10%</span>
                        <span class="badge-new">Mới</span>
                        <div class="product-placeholder">
                            <span>100% LINEN TỰ NHIÊN</span>
                            <strong>Đầm Midi Linen Dáng Suông</strong>
                        </div>
                    </div>
                    <div class="swatch-row">
                        <span class="swatch-dot" style="background:#E8DCC4;"></span>
                        <span class="swatch-dot" style="background:#FFFFFF;"></span>
                    </div>
                    <div class="product-cat">Váy & Đầm Nữ</div>
                    <div class="product-name">Đầm Midi Linen Dáng Suông Thanh Lịch</div>
                    <div class="price-row">
                        <span class="price-current on-sale">649.000đ</span>
                        <span class="price-original">720.000đ</span>
                    </div>
                </a>

                <!-- Card mẫu 4 -->
                <a href="${pageContext.request.contextPath}/product_detail.jsp" class="product-card">
                    <div class="product-media">
                        <div class="product-placeholder">
                            <span>URBAN WEAR</span>
                            <strong>Áo Sơ Mi Lụa Nữ Công Sở</strong>
                        </div>
                    </div>
                    <div class="swatch-row">
                        <span class="swatch-dot" style="background:#FFFFFF;"></span>
                        <span class="swatch-dot" style="background:#E8DCC4;"></span>
                    </div>
                    <div class="product-cat">Áo Sơ Mi Nữ</div>
                    <div class="product-name">Áo Sơ Mi Nữ Cổ Đức Phom Rộng</div>
                    <div class="price-row">
                        <span class="price-current">449.000đ</span>
                    </div>
                </a>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="pagination">
        <a href="#" class="page-link active">1</a>
        <a href="#" class="page-link">2</a>
        <a href="#" class="page-link">3</a>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>