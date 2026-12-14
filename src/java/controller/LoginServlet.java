package controller;

import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import model.User;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("text/html;charset=UTF-8");
        resp.getWriter().println(
            "<form method='post' style='max-width:340px;margin:50px auto;font-family:Arial'>" +
            "<h3>Test Login</h3>" +
            "<p>Email:<br><input name='email' value='admin@fashionstore.vn' style='width:100%;padding:6px'></p>" +
            "<p>Pass:<br><input name='pass' value='HASH_ADMIN_DEMO' style='width:100%;padding:6px'></p>" +
            "<button type='submit' style='padding:8px 16px'>Đăng nhập</button></form>"
        );
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email = req.getParameter("email");
        String pass = req.getParameter("pass");
        User u = new UserDAO().login(email, pass);
        if (u != null) {
            req.getSession().setAttribute("user", u);
            if (u.getRoleId() == 1) {
                resp.sendRedirect(req.getContextPath() + "/admin/categories");
            } else {
                resp.sendRedirect(req.getContextPath() + "/profile");
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/login");
        }
    }
}