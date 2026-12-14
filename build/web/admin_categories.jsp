<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Danh mục - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<jsp:include page="header.jsp"/>

<div class="page-section">
    <div class="container">
        <div class="admin-tabs">
            <a href="${pageContext.request.contextPath}/admin/categories" class="btn btn-primary">Quản lý Danh mục</a>
            <a href="${pageContext.request.contextPath}/admin_products.jsp" class="btn btn-outline">Quản lý Sản phẩm</a>
        </div>

        <div class="panel-card">
            <div class="section-header">
                <h2 class="section-title">Quản lý Danh mục Thời trang</h2>
                <span class="section-sub">Hệ thống quản trị cửa hàng</span>
            </div>

            <c:if test="${not empty error}"><div class="alert alert-error">${error}</div></c:if>
            <c:if test="${not empty success}"><div class="alert alert-success">${success}</div></c:if>

            <form action="${pageContext.request.contextPath}/admin/categories" method="post">
                <c:choose>
                    <c:when test="${not empty editCategory}">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="categoryId" value="${editCategory.categoryId}">
                        <h4 style="margin-bottom:14px; color:var(--brand-red);">Đang chỉnh sửa danh mục #${editCategory.categoryId}</h4>
                    </c:when>
                    <c:otherwise>
                        <input type="hidden" name="action" value="add">
                        <h4 style="margin-bottom:14px;">Thêm danh mục mới</h4>
                    </c:otherwise>
                </c:choose>

                <div class="form-row">
                    <div class="form-col form-group">
                        <label>Tên danh mục (*)</label>
                        <input type="text" name="categoryName" class="form-control"
                               value="${editCategory.categoryName}" placeholder="VD: Áo khoác nam, Váy công sở...">
                    </div>
                    <div class="form-col form-group">
                        <label>Danh mục cha</label>
                        <select name="parentCategoryId" class="form-control">
                            <option value="">-- Danh mục gốc (Cha) --</option>
                            <c:forEach var="p" items="${parentCategories}">
                                <option value="${p.categoryId}" ${editCategory.parentCategoryId == p.categoryId ? 'selected' : ''}>
                                    ${p.categoryName}
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-col form-group">
                        <label>Thứ tự hiển thị</label>
                        <input type="number" name="displayOrder" class="form-control"
                               value="${not empty editCategory ? editCategory.displayOrder : 0}">
                    </div>
                </div>

                <div class="form-group">
                    <label>Mô tả danh mục</label>
                    <textarea name="description" rows="2" class="form-control"
                              placeholder="Mô tả ngắn về nhóm sản phẩm...">${editCategory.description}</textarea>
                </div>

                <div class="form-group">
                    <label class="checkbox-label">
                        <input type="checkbox" name="isActive" value="1"
                               ${empty editCategory || editCategory.isActive ? 'checked' : ''}>
                        <span>Hiển thị danh mục trên website</span>
                    </label>
                </div>

                <button type="submit" class="btn btn-primary">
                    ${not empty editCategory ? 'LƯU THAY ĐỔI' : 'THÊM DANH MỤC'}
                </button>
                <c:if test="${not empty editCategory}">
                    <a href="${pageContext.request.contextPath}/admin/categories" class="btn btn-secondary">HỦY</a>
                </c:if>
            </form>
        </div>

        <div class="panel-card">
            <h3 style="font-size:16px; margin-bottom:12px;">Danh sách danh mục hiện có</h3>
            <table class="data-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Tên danh mục</th>
                        <th>Danh mục cha</th>
                        <th>Slug URL</th>
                        <th>Thứ tự</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="c" items="${categories}">
                        <tr>
                            <td>#${c.categoryId}</td>
                            <td><strong>${c.categoryName}</strong></td>
                            <td>${not empty c.parentCategoryName ? c.parentCategoryName : 'Danh mục gốc'}</td>
                            <td><code>${c.slug}</code></td>
                            <td>${c.displayOrder}</td>
                            <td>
                                <c:choose>
                                    <c:when test="${c.isActive}">
                                        <span class="status-badge status-active">Hiển thị</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="status-badge status-inactive">Đang ẩn</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <a href="${pageContext.request.contextPath}/admin/categories?editId=${c.categoryId}"
                                   class="btn btn-sm btn-outline">Sửa</a>
                                <form action="${pageContext.request.contextPath}/admin/categories"
                                      method="post" class="inline-form">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="categoryId" value="${c.categoryId}">
                                    <button type="submit" class="btn btn-sm btn-danger">Xóa</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>