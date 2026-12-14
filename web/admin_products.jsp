<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Sản phẩm - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<jsp:include page="header.jsp"/>

<div class="page-section">
    <div class="container">
        <div class="admin-tabs">
            <a href="${pageContext.request.contextPath}/admin/categories" class="btn btn-outline">Quản lý Danh mục</a>
            <a href="${pageContext.request.contextPath}/admin_products.jsp" class="btn btn-primary">Quản lý Sản phẩm</a>
        </div>

        <div class="panel-card">
            <div class="section-header">
                <h2 class="section-title">Quản lý Sản phẩm Thời trang</h2>
                <span class="section-sub">Danh mục hàng hóa</span>
            </div>

            <form action="${pageContext.request.contextPath}/admin/products" method="get" class="form-row" style="margin-bottom:16px;">
                <div class="form-col">
                    <input type="text" name="keyword" class="form-control" placeholder="Tìm theo tên sản phẩm...">
                </div>
                <div class="form-col">
                    <select name="sort" class="form-control">
                        <option value="">Sắp xếp theo giá</option>
                        <option value="asc">Giá tăng dần</option>
                        <option value="desc">Giá giảm dần</option>
                    </select>
                </div>
                <div>
                    <button type="submit" class="btn btn-primary">TÌM KIẾM</button>
                </div>
            </form>

            <table class="data-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Tên sản phẩm</th>
                        <th>Danh mục</th>
                        <th>Giá gốc</th>
                        <th>Giá khuyến mãi</th>
                        <th>Tồn kho</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>#1</td>
                        <td><strong>Áo Polo Nam Cotton Pique</strong></td>
                        <td>Áo Thun & Polo Nam</td>
                        <td>390.000đ</td>
                        <td><strong style="color:var(--brand-red);">329.000đ</strong></td>
                        <td>73</td>
                        <td><span class="status-badge status-active">Đang bán</span></td>
                        <td>
                            <a href="#" class="btn btn-sm btn-outline">Sửa</a>
                            <a href="#" class="btn btn-sm btn-danger">Xóa</a>
                        </td>
                    </tr>
                    <tr>
                        <td>#2</td>
                        <td><strong>Quần Jeans Nam Slim-Fit</strong></td>
                        <td>Quần Jeans Nam</td>
                        <td>650.000đ</td>
                        <td><strong style="color:var(--brand-red);">590.000đ</strong></td>
                        <td>35</td>
                        <td><span class="status-badge status-active">Đang bán</span></td>
                        <td>
                            <a href="#" class="btn btn-sm btn-outline">Sửa</a>
                            <a href="#" class="btn btn-sm btn-danger">Xóa</a>
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>