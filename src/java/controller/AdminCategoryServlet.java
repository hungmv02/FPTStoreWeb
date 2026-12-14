package controller;

import dal.CategoryDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.User;

@WebServlet("/admin/categories")
public class AdminCategoryServlet extends HttpServlet {

    private boolean isAdmin(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return false;
        User user = (User) session.getAttribute("user");
        return user != null && user.getRoleId() == 1;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        CategoryDAO dao = new CategoryDAO();
        String editIdStr = req.getParameter("editId");
        if (editIdStr != null && !editIdStr.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdStr);
                req.setAttribute("editCategory", dao.getById(editId));
            } catch (NumberFormatException ignored) {}
        }

        req.setAttribute("parentCategories", dao.getParentCategories());
        req.setAttribute("categories", dao.getAll());
        req.getRequestDispatcher("/admin_categories.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        CategoryDAO dao = new CategoryDAO();
        String action = req.getParameter("action");
        String error = null;
        String success = null;

        if ("add".equals(action) || "update".equals(action)) {
            String name = req.getParameter("categoryName");
            String desc = req.getParameter("description");
            String parentStr = req.getParameter("parentCategoryId");
            String orderStr = req.getParameter("displayOrder");
            boolean isActive = "1".equals(req.getParameter("isActive"));

            Integer parentId = null;
            if (parentStr != null && !parentStr.trim().isEmpty()) {
                try {
                    parentId = Integer.parseInt(parentStr);
                } catch (NumberFormatException ignored) {}
            }

            int displayOrder = 0;
            if (orderStr != null && !orderStr.trim().isEmpty()) {
                try {
                    displayOrder = Integer.parseInt(orderStr.trim());
                } catch (NumberFormatException e) {
                    error = "Thứ tự hiển thị phải là số nguyên.";
                }
            }

            if (error == null) {
                if (name == null || name.trim().isEmpty()) {
                    error = "Tên danh mục không được để trống.";
                } else if ("add".equals(action)) {
                    if (dao.existsByName(name, null)) {
                        error = "Tên danh mục đã tồn tại.";
                    } else if (dao.insert(parentId, name, desc, displayOrder, isActive)) {
                        success = "Thêm danh mục thành công.";
                    } else {
                        error = "Thêm danh mục thất bại.";
                    }
                } else {
                    try {
                        int id = Integer.parseInt(req.getParameter("categoryId"));
                        if (parentId != null && parentId == id) {
                            error = "Danh mục không thể chọn chính nó làm danh mục cha.";
                        } else if (dao.existsByName(name, id)) {
                            error = "Tên danh mục đã trùng với danh mục khác.";
                        } else if (dao.update(id, parentId, name, desc, displayOrder, isActive)) {
                            success = "Cập nhật danh mục thành công.";
                        } else {
                            error = "Cập nhật danh mục thất bại.";
                        }
                    } catch (NumberFormatException e) {
                        error = "ID danh mục không hợp lệ.";
                    }
                }
            }

        } else if ("delete".equals(action)) {
            try {
                int id = Integer.parseInt(req.getParameter("categoryId"));
                if (dao.hasChildCategories(id)) {
                    error = "Không thể xóa danh mục đang có danh mục con.";
                } else if (dao.hasProducts(id)) {
                    error = "Không thể xóa danh mục đang có sản phẩm.";
                } else if (dao.delete(id)) {
                    success = "Xóa danh mục thành công.";
                } else {
                    error = "Xóa danh mục thất bại.";
                }
            } catch (NumberFormatException e) {
                error = "ID danh mục không hợp lệ.";
            }
        }

        req.setAttribute("error", error);
        req.setAttribute("success", success);
        req.setAttribute("parentCategories", dao.getParentCategories());
        req.setAttribute("categories", dao.getAll());
        req.getRequestDispatcher("/admin_categories.jsp").forward(req, resp);
    }
}