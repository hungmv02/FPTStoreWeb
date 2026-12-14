<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Tài khoản của tôi - CanifaStyle</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
</head>
<body>
<jsp:include page="header.jsp"/>

<div class="page-section">
    <div class="container">
        <div class="section-header">
            <h2 class="section-title">Tài khoản của tôi</h2>
            <span class="section-sub">Quản lý thông tin hồ sơ & bảo mật</span>
        </div>

        <div class="form-row">
            <!-- Thông tin cá nhân -->
            <div class="form-col">
                <div class="panel-card">
                    <h3 style="font-size:16px; margin-bottom:16px;">Thông tin cá nhân</h3>

                    <c:if test="${not empty profileError}"><div class="alert alert-error">${profileError}</div></c:if>
                    <c:if test="${not empty profileSuccess}"><div class="alert alert-success">${profileSuccess}</div></c:if>

                    <form action="${pageContext.request.contextPath}/profile" method="post">
                        <input type="hidden" name="action" value="updateProfile">

                        <div class="form-group">
                            <label>Email đăng nhập</label>
                            <input type="text" class="form-control" value="${sessionScope.user.email}" readonly>
                        </div>

                        <div class="form-group">
                            <label>Họ và tên (*)</label>
                            <input type="text" name="fullName" class="form-control"
                                   value="${sessionScope.user.fullName}" placeholder="Nhập họ và tên">
                        </div>

                        <div class="form-group">
                            <label>Số điện thoại</label>
                            <input type="text" name="phone" class="form-control"
                                   value="${sessionScope.user.phone}" placeholder="VD: 0912345678">
                        </div>

                        <div class="form-row">
                            <div class="form-col form-group">
                                <label>Giới tính</label>
                                <select name="gender" class="form-control">
                                    <option value="">-- Chọn giới tính --</option>
                                    <option value="Nam" ${sessionScope.user.gender == 'Nam' ? 'selected' : ''}>Nam</option>
                                    <option value="Nữ" ${sessionScope.user.gender == 'Nữ' ? 'selected' : ''}>Nữ</option>
                                    <option value="Khác" ${sessionScope.user.gender == 'Khác' ? 'selected' : ''}>Khác</option>
                                </select>
                            </div>
                            <div class="form-col form-group">
                                <label>Ngày sinh</label>
                                <input type="date" name="dateOfBirth" class="form-control"
                                       value="${sessionScope.user.dateOfBirth}">
                            </div>
                        </div>

                        <button type="submit" class="btn btn-primary">LƯU THÔNG TIN</button>
                    </form>
                </div>
            </div>

            <!-- Đổi mật khẩu -->
            <div class="form-col">
                <div class="panel-card">
                    <h3 style="font-size:16px; margin-bottom:16px;">Đổi mật khẩu</h3>

                    <c:if test="${not empty passError}"><div class="alert alert-error">${passError}</div></c:if>
                    <c:if test="${not empty passSuccess}"><div class="alert alert-success">${passSuccess}</div></c:if>

                    <form action="${pageContext.request.contextPath}/profile" method="post">
                        <input type="hidden" name="action" value="changePassword">

                        <div class="form-group">
                            <label>Mật khẩu hiện tại (*)</label>
                            <input type="password" name="oldPassword" class="form-control"
                                   placeholder="Nhập mật khẩu hiện tại">
                        </div>

                        <div class="form-group">
                            <label>Mật khẩu mới (*)</label>
                            <input type="password" name="newPassword" class="form-control"
                                   placeholder="Tối thiểu 6 ký tự">
                        </div>

                        <div class="form-group">
                            <label>Xác nhận mật khẩu mới (*)</label>
                            <input type="password" name="confirmPassword" class="form-control"
                                   placeholder="Nhập lại mật khẩu mới">
                        </div>

                        <button type="submit" class="btn btn-red">CẬP NHẬT MẬT KHẨU</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
</body>
</html>