package dal;

import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import model.Category;

public class CategoryDAO extends DBContext {

    public List<Category> getAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT c.CategoryId, c.ParentCategoryId, p.CategoryName AS ParentName, "
                   + "c.CategoryName, c.Slug, c.Description, c.ImageUrl, c.DisplayOrder, c.IsActive "
                   + "FROM dbo.Categories c "
                   + "LEFT JOIN dbo.Categories p ON c.ParentCategoryId = p.CategoryId "
                   + "ORDER BY ISNULL(c.ParentCategoryId, c.CategoryId), c.ParentCategoryId, c.DisplayOrder, c.CategoryId";
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int parentId = rs.getInt("ParentCategoryId");
                Integer parentObj = rs.wasNull() ? null : parentId;
                Category c = new Category(
                    rs.getInt("CategoryId"),
                    parentObj,
                    rs.getString("CategoryName"),
                    rs.getString("Slug"),
                    rs.getString("Description"),
                    rs.getString("ImageUrl"),
                    rs.getInt("DisplayOrder"),
                    rs.getBoolean("IsActive")
                );
                c.setParentCategoryName(rs.getString("ParentName"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Category> getParentCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT CategoryId, CategoryName FROM dbo.Categories WHERE ParentCategoryId IS NULL ORDER BY DisplayOrder, CategoryId";
        try (PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Category c = new Category();
                c.setCategoryId(rs.getInt("CategoryId"));
                c.setCategoryName(rs.getString("CategoryName"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Category getById(int id) {
        String sql = "SELECT CategoryId, ParentCategoryId, CategoryName, Slug, Description, ImageUrl, DisplayOrder, IsActive "
                   + "FROM dbo.Categories WHERE CategoryId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int parentId = rs.getInt("ParentCategoryId");
                    Integer parentObj = rs.wasNull() ? null : parentId;
                    return new Category(
                        rs.getInt("CategoryId"),
                        parentObj,
                        rs.getString("CategoryName"),
                        rs.getString("Slug"),
                        rs.getString("Description"),
                        rs.getString("ImageUrl"),
                        rs.getInt("DisplayOrder"),
                        rs.getBoolean("IsActive")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean existsByName(String name, Integer excludeId) {
        String sql = (excludeId == null)
            ? "SELECT 1 FROM dbo.Categories WHERE LOWER(CategoryName) = LOWER(?)"
            : "SELECT 1 FROM dbo.Categories WHERE LOWER(CategoryName) = LOWER(?) AND CategoryId <> ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, name.trim());
            if (excludeId != null) ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private String toSlug(String input) {
        String temp = input.trim().toLowerCase()
                .replace('đ', 'd')
                .replace('Đ', 'd');
        temp = Normalizer.normalize(temp, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "");
        temp = temp.replaceAll("[^a-z0-9]+", "-").replaceAll("^-+|-+$", "");
        return temp.isEmpty() ? "danh-muc" : temp;
    }

    private String generateUniqueSlug(String name, Integer excludeId) {
        String baseSlug = toSlug(name);
        String candidate = baseSlug;
        int counter = 2;
        while (slugExists(candidate, excludeId)) {
            candidate = baseSlug + "-" + counter++;
        }
        return candidate;
    }

    private boolean slugExists(String slug, Integer excludeId) {
        String sql = (excludeId == null)
            ? "SELECT 1 FROM dbo.Categories WHERE Slug = ?"
            : "SELECT 1 FROM dbo.Categories WHERE Slug = ? AND CategoryId <> ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setString(1, slug);
            if (excludeId != null) ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean insert(Integer parentId, String name, String description, int displayOrder, boolean isActive) {
        String sql = "INSERT INTO dbo.Categories(ParentCategoryId, CategoryName, Slug, Description, DisplayOrder, IsActive) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            if (parentId == null) ps.setNull(1, Types.INTEGER);
            else ps.setInt(1, parentId);
            ps.setString(2, name.trim());
            ps.setString(3, generateUniqueSlug(name, null));
            ps.setString(4, (description == null || description.trim().isEmpty()) ? null : description.trim());
            ps.setInt(5, displayOrder);
            ps.setBoolean(6, isActive);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(int id, Integer parentId, String name, String description, int displayOrder, boolean isActive) {
        String sql = "UPDATE dbo.Categories SET ParentCategoryId = ?, CategoryName = ?, Slug = ?, "
                   + "Description = ?, DisplayOrder = ?, IsActive = ? WHERE CategoryId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            if (parentId == null) ps.setNull(1, Types.INTEGER);
            else ps.setInt(1, parentId);
            ps.setString(2, name.trim());
            ps.setString(3, generateUniqueSlug(name, id));
            ps.setString(4, (description == null || description.trim().isEmpty()) ? null : description.trim());
            ps.setInt(5, displayOrder);
            ps.setBoolean(6, isActive);
            ps.setInt(7, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean hasProducts(int categoryId) {
        String sql = "SELECT 1 FROM dbo.Products WHERE CategoryId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return true;
    }

    public boolean hasChildCategories(int categoryId) {
        String sql = "SELECT 1 FROM dbo.Categories WHERE ParentCategoryId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return true;
    }

    public boolean delete(int id) {
        String sql = "DELETE FROM dbo.Categories WHERE CategoryId = ?";
        try (PreparedStatement ps = connection.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}