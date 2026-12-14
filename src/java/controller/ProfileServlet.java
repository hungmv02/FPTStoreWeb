package controller;

import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import model.User;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("user") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        UserDAO dao = new UserDAO();
        User current = dao.getById(sessionUser.getUserId());
        if (current != null) {
            session.setAttribute("user", current);
        }
        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        User sessionUser = (session != null) ? (User) session.getAttribute("user") : null;
        if (sessionUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        UserDAO dao = new UserDAO();
        User current = dao.getById(sessionUser.getUserId());
        String action = req.getParameter("action");

        if ("updateProfile".equals(action)) {
            String fullName = req.getParameter("fullName");
            String phone = req.getParameter("phone");
            String gender = req.getParameter("gender");
            String dobStr = req.getParameter("dateOfBirth");

            Date dob = null;
            boolean valid = true;

            if (fullName == null || fullName.trim().isEmpty()) {
                req.setAttribute("profileError", "Họ và tên không được để trống.");
                valid = false;
            } else if (phone != null && !phone.trim().isEmpty() && !phone.trim().matches("^0\\d{9}$")) {
                req.setAttribute("profileError", "Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.");
                valid = false;
            } else if (gender != null && !gender.isEmpty()
                    && !("Nam".equals(gender) || "Nữ".equals(gender) || "Khác".equals(gender))) {
                req.setAttribute("profileError", "Giới tính không hợp lệ.");
                valid = false;
            } else if (dobStr != null && !dobStr.trim().isEmpty()) {
                try {
                    dob = Date.valueOf(dobStr.trim());
                } catch (IllegalArgumentException e) {
                    req.setAttribute("profileError", "Ngày sinh không hợp lệ.");
                    valid = false;
                }
            }

            if (valid) {
                if (dao.updateProfile(current.getUserId(), fullName, phone, gender, dob)) {
                    session.setAttribute("user", dao.getById(current.getUserId()));
                    req.setAttribute("profileSuccess", "Cập nhật thông tin cá nhân thành công.");
                } else {
                    req.setAttribute("profileError", "Cập nhật thất bại, vui lòng thử lại.");
                }
            }

        } else if ("changePassword".equals(action)) {
            String oldPass = req.getParameter("oldPassword");
            String newPass = req.getParameter("newPassword");
            String confirmPass = req.getParameter("confirmPassword");

            if (oldPass == null || newPass == null || confirmPass == null
                    || oldPass.isEmpty() || newPass.isEmpty() || confirmPass.isEmpty()) {
                req.setAttribute("passError", "Vui lòng nhập đầy đủ các trường mật khẩu.");
            } else if (!current.getPasswordHash().equals(oldPass)) {
                req.setAttribute("passError", "Mật khẩu cũ không chính xác.");
            } else if (newPass.length() < 6) {
                req.setAttribute("passError", "Mật khẩu mới phải có ít nhất 6 ký tự.");
            } else if (!newPass.equals(confirmPass)) {
                req.setAttribute("passError", "Xác nhận mật khẩu mới không khớp.");
            } else if (dao.updatePassword(current.getUserId(), newPass)) {
                session.setAttribute("user", dao.getById(current.getUserId()));
                req.setAttribute("passSuccess", "Đổi mật khẩu thành công.");
            } else {
                req.setAttribute("passError", "Đổi mật khẩu thất bại.");
            }
        }

        req.getRequestDispatcher("/profile.jsp").forward(req, resp);
    }
}